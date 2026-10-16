#!/usr/bin/env python3
"""Install only owned files; preserve unrelated terminal/user configuration."""
import argparse
import hashlib
import json
import os
import re
from pathlib import Path
import shlex
import shutil
import subprocess
import tempfile


def digest(data):
    return hashlib.sha256(data).hexdigest()


def atomic_write(path, data, mode=0o644):
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, name = tempfile.mkstemp(prefix='.tct-', dir=path.parent)
    try:
        with os.fdopen(fd, 'wb') as stream:
            stream.write(data)
        os.chmod(name, mode)
        os.replace(name, path)
    finally:
        if os.path.exists(name):
            os.unlink(name)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('mode', choices=['install', 'check', 'uninstall'])
    parser.add_argument('--source', required=True, type=Path)
    args = parser.parse_args()
    home = Path.home()
    config_home = Path(os.environ.get('XDG_CONFIG_HOME') or home / '.config')
    data_home = Path(os.environ.get('XDG_DATA_HOME') or home / '.local/share')
    if not config_home.is_absolute() or not data_home.is_absolute():
        raise SystemExit('XDG_CONFIG_HOME and XDG_DATA_HOME must be absolute paths.')
    config = config_home / 'terminal-command-tools/wezterm.lua'
    launcher = home / '.local/bin/terminal-command-tools'
    desktop = data_home / 'applications/terminal-command-tools.desktop'
    state = config.parent / 'installation.json'
    paths = {str(config), str(launcher), str(desktop)}
    ledger = json.loads(state.read_text()) if state.exists() else None
    if ledger and (ledger.get('version') != 1 or {r['path'] for r in ledger['files']} != paths):
        raise SystemExit('Unknown or mismatched installation state; no files changed.')
    if args.mode == 'uninstall':
        if not ledger:
            print('No managed Ubuntu launcher installation.')
            return
        modified = []
        for record in ledger['files']:
            path = Path(record['path'])
            if path.is_symlink():
                modified.append(str(path))
            elif path.exists() and digest(path.read_bytes()) == record['sha256']:
                path.unlink()
            elif path.exists():
                modified.append(str(path))
        state.unlink()
        print('Removed unchanged managed launcher files. WezTerm/APT and Bash integration are retained.')
        for path in modified:
            print('User-modified file retained:', path)
        return
    if ledger:
        for record in ledger['files']:
            path = Path(record['path'])
            if path.is_symlink() or not path.is_file() or digest(path.read_bytes()) != record['sha256']:
                raise SystemExit('Managed file changed or missing; uninstall before reinstalling: ' + str(path))
        print('Ubuntu launcher files verified; existing installation retained.')
        return
    if args.mode == 'check':
        raise SystemExit('Ubuntu launcher not installed.')
    wezterm = shutil.which('wezterm')
    if not wezterm:
        raise SystemExit('WezTerm is not installed. Run: bash install-ubuntu.sh --install-wezterm\nGNOME Terminal is not changed.')
    version_result = subprocess.run([wezterm, '--version'], capture_output=True, text=True, timeout=15)
    version = re.search(r'\b(20\d{6})-', version_result.stdout)
    if version_result.returncode or not version or version.group(1) < '20230320':
        raise SystemExit('Requires native WezTerm 20230320-124340-559cb7b0 or newer.')
    if any('\n' in str(p) or '\r' in str(p) for p in (config, launcher, desktop)):
        raise SystemExit('Newlines in installation paths are unsupported.')
    content = args.source.read_bytes()
    # Validate real Lua actions and APIs through WezTerm, even on headless systems.
    with tempfile.TemporaryDirectory(prefix='terminal-command-tools-validate-') as directory:
        candidate = Path(directory) / 'wezterm.lua'
        candidate.write_bytes(content)
        result = subprocess.run([wezterm, '--config-file', str(candidate), 'show-keys', '--lua'], capture_output=True, text=True, timeout=30)
        if result.returncode:
            raise SystemExit('WezTerm could not validate the configuration; update WezTerm.\n' + result.stderr)
    script = '#!/bin/sh\n# Managed by Terminal Command Tools\nexec ' + shlex.quote(wezterm) + ' --config-file ' + shlex.quote(str(config)) + ' start --always-new-process "$@"\n'
    # Desktop Exec follows the freedesktop quoting rules, not shell quoting.
    quoted_launcher = '"' + str(launcher).replace('\\', '\\\\').replace('"', '\\"').replace('`', '\\`').replace('$', '\\$').replace('%', '%%') + '"'
    entry = '[Desktop Entry]\nType=Application\nName=Terminal Command Tools (WezTerm)\nComment=Select previous Bash command or output with Ctrl+Shift+I/O\nExec=' + quoted_launcher + '\nIcon=utilities-terminal\nTerminal=false\nCategories=System;TerminalEmulator;\n'
    files = [(config, content, 0o644), (launcher, script.encode(), 0o755), (desktop, entry.encode(), 0o644)]
    for path, _, _ in files:
        if path.exists() or path.is_symlink():
            raise SystemExit('Refusing to overwrite an unowned file: ' + str(path))
    written = []
    try:
        for path, data, permissions in files:
            atomic_write(path, data, permissions)
            written.append(path)
        atomic_write(state, json.dumps({'version': 1, 'files': [{'path': str(p), 'sha256': digest(d)} for p, d, _ in files]}, indent=2).encode())
    except Exception:
        for path in written:
            path.unlink()
        raise
    print('Installed: Terminal Command Tools (WezTerm) in the applications menu.')
    print('Launch:', launcher)
    print('Ctrl+Shift+I = previous command; Ctrl+Shift+O = previous output; Ctrl+Shift+C = copy; Esc = leave selection.')
    print('Enable Bash markers with sudo bash install.sh on this computer and on SSH destinations, then open a new session.')
    if not os.environ.get('DISPLAY') and not os.environ.get('WAYLAND_DISPLAY'):
        print('No graphical session detected. Open the launcher later from the Ubuntu desktop.')


if __name__ == '__main__':
    main()
