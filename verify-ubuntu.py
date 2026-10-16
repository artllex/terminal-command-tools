#!/usr/bin/env python3
"""Isolated installer tests; never changes the user's desktop or APT."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parent


class UbuntuInstallerTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='terminal-command-tools-tests-')
        self.home = Path(self.temp.name) / 'home with spaces'
        self.home.mkdir()
        self.bin = self.home / 'mockbin'
        self.bin.mkdir()
        self.wezterm = self.bin / 'wezterm'
        self.wezterm.write_text('#!/bin/sh\nif [ "$1" = --version ]; then echo "wezterm ${TC_TEST_VERSION:-20240203-110809-5046fc22}"; exit 0; fi\nexit "${TC_TEST_VALIDATION_EXIT:-0}"\n')
        self.wezterm.chmod(0o755)
        self.env = dict(os.environ, HOME=str(self.home), XDG_CONFIG_HOME=str(self.home / 'config'),
                        XDG_DATA_HOME=str(self.home / 'data'), PATH=str(self.bin) + os.pathsep + os.environ['PATH'])
        self.config = self.home / 'config/terminal-command-tools/wezterm.lua'
        self.launcher = self.home / '.local/bin/terminal-command-tools'
        self.desktop = self.home / 'data/applications/terminal-command-tools.desktop'
        self.state = self.config.parent / 'installation.json'

    def tearDown(self):
        self.temp.cleanup()

    def run_installer(self, *args, success=True):
        result = subprocess.run(['bash', str(ROOT / 'install-ubuntu.sh'), *args], env=self.env, capture_output=True, text=True)
        self.assertEqual(result.returncode == 0, success, result.stdout + result.stderr)
        return result

    def test_install_repeat_check_uninstall(self):
        original = self.home / '.wezterm.lua'
        original.write_text('-- existing configuration remains unchanged\nreturn {}\n')
        before = original.read_bytes()
        self.run_installer()
        self.assertEqual(self.config.read_bytes(), (ROOT / 'ubuntu/wezterm.lua').read_bytes())
        self.assertTrue(os.access(self.launcher, os.X_OK))
        self.assertIn('start --always-new-process', self.launcher.read_text())
        self.assertIn('Terminal=false', self.desktop.read_text())
        state_before = self.state.read_bytes()
        self.run_installer()
        self.run_installer('--check')
        self.assertEqual(state_before, self.state.read_bytes())
        subprocess.run(['sh', '-n', str(self.launcher)], check=True)
        self.run_installer('--uninstall')
        self.run_installer('--uninstall')
        self.assertEqual(before, original.read_bytes())
        self.assertFalse(self.config.exists())
        self.assertFalse(self.launcher.exists())
        self.assertFalse(self.desktop.exists())

    def test_conflict_and_modified_files(self):
        self.config.parent.mkdir(parents=True)
        self.config.write_text('user file')
        self.run_installer(success=False)
        self.assertEqual(self.config.read_text(), 'user file')
        self.assertFalse(self.launcher.exists())
        self.config.unlink()
        self.run_installer()
        self.config.write_text('-- user edited this\nreturn {}\n')
        self.run_installer('--check', success=False)
        self.run_installer(success=False)
        self.run_installer('--uninstall')
        self.assertTrue(self.config.exists())
        self.assertFalse(self.launcher.exists())

    def test_validation_failure_writes_nothing(self):
        self.env['TC_TEST_VALIDATION_EXIT'] = '1'
        self.run_installer(success=False)
        self.assertFalse(self.config.exists())
        self.assertFalse(self.state.exists())
        self.assertFalse(self.launcher.exists())

    def test_old_wezterm_rejected(self):
        self.env['TC_TEST_VERSION'] = '20220101-000000-old'
        self.run_installer(success=False)
        self.assertFalse(self.config.exists())

    def test_missing_installation_and_invalid_arguments(self):
        self.run_installer('--check', success=False)
        self.run_installer('--uninstall')
        self.run_installer('--unknown', success=False)
        self.run_installer('--check', '--install-wezterm', success=False)

    def test_ledger_cannot_delete_outside_owned_paths(self):
        self.run_installer()
        victim = self.home / 'keep.txt'
        victim.write_text('keep')
        ledger = json.loads(self.state.read_text())
        ledger['files'][0] = {'path': str(victim), 'sha256': hashlib.sha256(victim.read_bytes()).hexdigest()}
        self.state.write_text(json.dumps(ledger))
        self.run_installer('--uninstall', success=False)
        self.assertEqual(victim.read_text(), 'keep')


if __name__ == '__main__':
    unittest.main(verbosity=2)
