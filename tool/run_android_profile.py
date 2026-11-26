"""Build FitAI for production and update the installed Android app in place."""
import argparse
import os
from pathlib import Path
import re
import subprocess
import tempfile

PACKAGE = 'com.fitai.fitai'
APK = Path('build/app/outputs/flutter-apk/app-profile.apk')


def output(*command):
    return subprocess.check_output(command, text=True).strip()


def build_tools():
    sdk = os.environ.get('ANDROID_HOME') or os.environ.get('ANDROID_SDK_ROOT')
    if not sdk:
        props = Path('android/local.properties').read_text().splitlines()
        sdk = next(row.removeprefix('sdk.dir=') for row in props if row.startswith('sdk.dir='))
    versions = [p for p in (Path(sdk) / 'build-tools').iterdir() if re.fullmatch(r'\d+(\.\d+)*', p.name)]
    return max(versions, key=lambda path: tuple(map(int, path.name.split('.'))))


def signatures(signer, apk):
    info = output(signer, 'verify', '--print-certs', apk)
    return set(re.findall(r'^(?:Signer #\d+|V\d+ Signer:) certificate SHA-256 digest: ([a-fA-F0-9]{64})$', info, re.MULTILINE))


def main(serial):
    subprocess.run(['fvm', 'flutter', 'build', 'apk', '--profile', '--no-pub'], check=True)
    sdk = build_tools()
    info = output(sdk / 'aapt', 'dump', 'badging', APK)
    if not info.startswith(f"package: name='{PACKAGE}'"):
        raise SystemExit('Unexpected profile APK package')
    adb = ['adb', '-s', serial]
    paths = output(*adb, 'shell', 'pm', 'path', PACKAGE).splitlines()
    if paths:
        base = next(path.removeprefix('package:') for path in paths if path.endswith('/base.apk'))
        with tempfile.TemporaryDirectory() as directory:
            installed = Path(directory) / 'installed.apk'
            subprocess.run([*adb, 'pull', base, installed], check=True, stdout=subprocess.DEVNULL)
            expected = signatures(sdk / 'apksigner', installed)
            if not expected or expected != signatures(sdk / 'apksigner', APK):
                raise SystemExit('Signing certificates differ. In-place update stopped.')
    subprocess.run([*adb, 'install', '-r', APK], check=True)
    subprocess.run([*adb, 'shell', 'am', 'start', '-W', '-n', f'{PACKAGE}/.MainActivity'], check=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('serial')
    main(parser.parse_args().serial)
