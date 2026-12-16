import unittest

from pathlib import Path
from unittest.mock import patch

from run_smoke import FEATURES, PACKAGE, parse, version


class ScenarioTest(unittest.TestCase):
    @patch('run_smoke.output')
    def test_fixture_must_never_use_production_package(self, output):
        visual = PACKAGE + '.visualtest'
        output.return_value = f"package: name='{PACKAGE}' versionCode='1'"
        with self.assertRaises(SystemExit):
            version(Path('sdk'), 'app.apk', visual)
        output.return_value = f"package: name='{visual}' versionCode='1'"
        self.assertEqual(version(Path('sdk'), 'app.apk', visual), '1')
        with self.assertRaises(SystemExit):
            version(Path('sdk'), 'app.apk', PACKAGE)

    def test_save_active_is_separate(self):
        steps = parse((FEATURES / 'save_active.feature').read_text())
        self.assertEqual(len(steps), 3)
        self.assertFalse(any('начинаю' in s for s in steps))

    def test_workout_progress(self):
        steps = parse((FEATURES / 'workout_progress.feature').read_text())
        self.assertEqual(len(steps), 7)
        self.assertTrue(steps[-1].startswith('в Progress'))

    def test_agent_scenarios(self):
        connect = parse((FEATURES / 'ai_agents_connect.feature').read_text())
        programs = parse((FEATURES / 'ai_agents_programs.feature').read_text())
        self.assertEqual(len(connect), 6)
        self.assertIn('Mobility', connect[-1])
        self.assertEqual(len(programs), 7)
        self.assertIn('без активации', programs[-2])

    def test_replacement_scopes(self):
        current = parse((FEATURES / 'replacement.feature').read_text())
        future = parse((FEATURES / 'replacement_future.feature').read_text())
        self.assertEqual(len(current), 7)
        self.assertEqual(current[:4], future[:4])
        self.assertIn('только для текущей', current[4])
        self.assertIn('для будущих', future[4])
        self.assertEqual(current[5:], future[5:])

    def test_production_replacement_checks_both_rows(self):
        steps = parse((FEATURES / 'replacement_production.feature').read_text())
        self.assertEqual(len(steps), 6)
        self.assertIn('до старта шаблон не изменился', steps)
        self.assertIn('в шаблоне только вторая', steps[-1])

    def test_reject_unsupported_structure_before_install(self):
        prefix = 'Функция: A\nСценарий: B\n'
        for body in [
            'Когда action\nДопустим condition\nТогда result',
            'Допустим condition\nКогда action\nИ action',
            'Допустим condition\nКогда action\nТогда result\nСценарий: C',
            'Допустим condition\nКогда action\nТогда result\n| examples |',
        ]:
            with self.subTest(body=body), self.assertRaises(ValueError):
                parse(prefix + body)


if __name__ == '__main__':
    unittest.main()
