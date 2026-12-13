"""Run one Android Gherkin scenario with isolated HTTP responses by default."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import time
import uuid

from run_android_profile import PACKAGE, build_tools, output, signatures

FEATURES = Path('integration_test/smoke/features')
APK = Path('build/app/outputs/flutter-apk/app-debug.apk')


def parse(source):
    lines = [s.strip() for s in source.splitlines() if s.strip() and not s.strip().startswith('#')]
    if len(lines) < 5 or not lines[0].startswith('Функция: ') or not lines[1].startswith('Сценарий: '):
        raise ValueError('Expected one Функция and one Сценарий')
    phase = -1
    steps = []
    for line in lines[2:]:
        word, _, step = line.partition(' ')
        if word != 'И' and phase < 2 and word == ('Допустим', 'Когда', 'Тогда')[phase + 1]:
            phase += 1
        elif word != 'И' or phase < 0:
            raise ValueError(line)
        if not step.strip():
            raise ValueError(line)
        steps.append(step.strip())
    if phase != 2:
        raise ValueError('Missing Тогда')
    return steps


def version(sdk, path, package):
    info = output(sdk / 'aapt', 'dump', 'badging', path)
    match = re.match(r"package: name='([^']+)' versionCode='([^']+)'", info)
    if not match or match[1] != package:
        raise SystemExit(f'Expected APK package {package}, stopped before install')
    return match[2]


def execute(serial, flow, steps, production):
    package = PACKAGE if production else PACKAGE + '.visualtest'
    target = 'smoke/production.dart' if production else 'uikit/workout_smoke.dart'
    profile = flow == 'replacement_production'
    apk = APK.with_name('app-profile.apk') if profile else APK
    subprocess.run(['fvm', 'flutter', 'build', 'apk', '--profile' if profile else '--debug', '--no-pub',
                    f'--target=integration_test/{target}',
                    '--dart-define=SHOW_PERFORMANCE_OVERLAY=false'], check=True)
    sdk = build_tools()
    adb = ['adb', '-s', serial]
    shell = [*adb, 'shell']
    run = uuid.uuid4().hex
    folder = Path('build/smoke') / flow / run
    folder.mkdir(parents=True)
    metadata = dict(flow=flow, run=run, serial=serial, package=package,
                    mode='production' if production else 'fixture', steps=steps)
    (folder / 'run.json').write_text(json.dumps(metadata, ensure_ascii=False, indent=2))
    print(folder, metadata['mode'], package, flush=True)
    original = folder / 'original.apk'
    code = version(sdk, apk, package)
    if production:
        paths = output(*shell, 'pm', 'path', package).splitlines()
        if len(paths) != 1 or not paths[0].endswith('/base.apk'):
            raise SystemExit('Expected installed single APK')
        subprocess.run([*adb, 'pull', paths[0].removeprefix('package:'), original], check=True)
        signer = sdk / 'apksigner'
        expected = signatures(signer, original)
        if not expected or signatures(signer, apk) != expected:
            raise SystemExit('Signing certificates differ')
        if version(sdk, original, package) != code:
            raise SystemExit('Different version codes, cannot guarantee restore')
    private = [*shell, 'run-as', package]
    subprocess.run([*adb, 'install', '-r', apk], check=True)
    try:
        request = json.dumps(dict(run=run, flow=flow, steps=steps))
        subprocess.run([*shell, '-T', 'run-as', package, 'tee', 'cache/fitai-smoke.json'],
                       input=request, text=True, stdout=subprocess.DEVNULL, check=True)
        if output(*private, 'cat', 'cache/fitai-smoke.json') != request:
            raise SystemExit('Scenario transfer failed')
        subprocess.run([*shell, 'am', 'start', '-W', '-n', f'{package}/{PACKAGE}.MainActivity'], check=True, timeout=45)
        deadline = time.monotonic() + 240
        seen = 0
        while time.monotonic() < deadline:
            time.sleep(1)
            raw = subprocess.run([*private, 'cat', 'cache/fitai-smoke.jsonl'],
                                 capture_output=True, text=True, timeout=10).stdout
            events = [json.loads(line) for line in raw.splitlines(keepends=True) if line.endswith('\n')]
            events = [e for e in events if e['run'] == run]
            for event in events[seen:]:
                seen += 1
                line = json.dumps(event, ensure_ascii=False)
                print(line, flush=True)
                with (folder / 'steps.jsonl').open('a') as log:
                    print(line, file=log)
                if event['event'] == 'passed':
                    return
                if event['event'] == 'failed':
                    raise SystemExit('Scenario failed')
        raise SystemExit('Device timeout')
    finally:
        subprocess.run([*shell, 'am', 'force-stop', package], check=False)
        if production:
            subprocess.run([*adb, 'install', '-r', original], check=True)
            print('Restored original APK')
            original.unlink()


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('flow', choices=sorted(p.stem for p in FEATURES.glob('*.feature')))
    parser.add_argument('serial')
    parser.add_argument('--write-production', action='store_true',
                        help='Modify workout history on the signed-in production account')
    args = parser.parse_args()
    scenario = parse((FEATURES / (args.flow + '.feature')).read_text())
    if args.write_production and args.flow not in ('workout_progress', 'save_active', 'replacement_production'):
        parser.error('Replacement scenarios require the isolated visualtest package')
    if not args.write_production and args.flow in ('save_active', 'replacement_production'):
        parser.error(f'{args.flow} requires --write-production')
    execute(args.serial, args.flow, scenario, args.write_production)
