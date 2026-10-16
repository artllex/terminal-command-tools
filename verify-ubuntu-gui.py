#!/usr/bin/env python3
"""Optional real selection smoke test. Requires WezTerm, Xvfb and Openbox."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time


def main():
    root = Path(__file__).resolve().parent
    for executable in ('wezterm', 'Xvfb'):
        if not shutil.which(executable):
            raise SystemExit('Missing test dependency: ' + executable)
    manager_program = os.environ.get('TCT_TEST_WINDOW_MANAGER') or shutil.which('openbox')
    if not manager_program:
        raise SystemExit('Missing test dependency: openbox (used only on the virtual display).')
    with tempfile.TemporaryDirectory(prefix='terminal-command-tools-gui-') as directory:
        temp = Path(directory)
        display = ':' + str(100 + os.getpid() % 10000)
        env = dict(os.environ, DISPLAY=display, LIBGL_ALWAYS_SOFTWARE='1',
                   XDG_CONFIG_HOME=str(temp / 'config'), XDG_CACHE_HOME=str(temp / 'cache'))
        log = open(temp / 'xvfb.log', 'w+')
        server_args = ['Xvfb', display, '-screen', '0', '1024x768x24', '-nolisten', 'tcp', '-ac']
        if os.environ.get('TCT_TEST_XKB_DIR'):
            server_args += ['-xkbdir', os.environ['TCT_TEST_XKB_DIR']]
        if os.environ.get('TCT_TEST_FONT_PATH'):
            server_args += ['-fp', os.environ['TCT_TEST_FONT_PATH']]
        server = subprocess.Popen(server_args, env=env, stdout=log, stderr=log)
        gui = None
        manager = None
        try:
            for _ in range(50):
                if Path('/tmp/.X11-unix/X' + display[1:]).exists():
                    break
                if server.poll() is not None:
                    log.seek(0)
                    raise RuntimeError(log.read())
                time.sleep(0.1)
            if manager_program:
                twm_config = temp / 'twmrc'
                twm_config.write_text('NoGrabServer\nRandomPlacement\nNoTitle\nTitleFont "fixed"\nResizeFont "fixed"\nMenuFont "fixed"\nIconFont "fixed"\nIconManagerFont "fixed"\n')
                manager_command = [manager_program, '--sm-disable']
                if Path(manager_program).name == 'twm':
                    manager_command = [manager_program, '-display', display, '-f', str(twm_config)]
                manager = subprocess.Popen(manager_command, env=env, stdout=log, stderr=log)
                time.sleep(0.5)
            result = temp / 'result.json'
            fixture = temp / 'fixture.sh'
            fixture.write_text("#!/bin/bash\nprintf '\\e]133;A\\aP> \\e]133;B\\aecho FIRST\\r\\n\\e]133;C\\aFIRST\\r\\n\\e]133;D\\a\\e]133;A\\aP> \\e]133;B\\aecho SECOND\\r\\n\\e]133;C\\aSECOND\\r\\n\\e]133;D\\a\\e]133;A\\aP> \\e]133;B\\a'\nsleep 40\n")
            config = temp / 'gui-test.lua'
            # JSON-quoted paths are valid Lua strings for these temporary paths.
            code = '''local wezterm = require 'wezterm'
local config = dofile(SOURCE)
config.front_end = 'Software'
config.enable_wayland = false
config.font = wezterm.font('DejaVu Sans Mono')
config.default_prog = { '/bin/bash', FIXTURE }
local scheduled = false
wezterm.on('window-config-reloaded', function(window)
  if scheduled then return end
  scheduled = true
  wezterm.time.call_after(2, function()
    local pane = window:active_pane()
    local results = {}
    results.zones = pane:get_semantic_zones()
    results.screen = pane:get_lines_as_text()
    window:perform_action(config.keys[2].action, pane)
    wezterm.time.call_after(0.3, function()
      results.output = window:get_selection_text_for_pane(pane)
      window:perform_action(config.keys[1].action, pane)
      wezterm.time.call_after(0.3, function()
        results.input = window:get_selection_text_for_pane(pane)
        local file = assert(io.open(RESULT, 'w'))
        file:write(wezterm.json_encode(results)); file:close()
      end)
    end)
  end)
end)
return config
'''
            code = code.replace('SOURCE', json.dumps(str(root / 'ubuntu/wezterm.lua'))).replace('FIXTURE', json.dumps(str(fixture))).replace('RESULT', json.dumps(str(result)))
            config.write_text(code)
            with open(temp / 'wezterm.log', 'w+') as gui_log:
                gui = subprocess.Popen(['wezterm', '--config-file', str(config), 'start', '--always-new-process'], env=env, stdout=gui_log, stderr=gui_log)
                for _ in range(150):
                    if result.exists() or gui.poll() is not None:
                        break
                    time.sleep(0.1)
                if not result.exists():
                    gui_log.seek(0)
                    log.seek(0)
                    raise RuntimeError('No GUI result: ' + gui_log.read() + '\nXvfb/WM: ' + log.read())
                values = json.loads(result.read_text())
                if values.get('output', '').strip() != 'SECOND' or values.get('input', '').strip() != 'echo SECOND':
                    gui_log.seek(0)
                    raise AssertionError(str(values) + '\n' + gui_log.read())
                print('PASS: real WezTerm selects SECOND and echo SECOND on a virtual Ubuntu display.')
        finally:
            for process in (gui, manager, server):
                if process and process.poll() is None:
                    process.terminate()
                    try:
                        process.wait(timeout=5)
                    except subprocess.TimeoutExpired:
                        process.kill()
                        process.wait()
            log.close()


if __name__ == '__main__':
    main()
