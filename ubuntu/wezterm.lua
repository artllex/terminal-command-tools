-- Terminal Command Tools: isolated Ubuntu/WezTerm profile.
local wezterm = require 'wezterm'
local act = wezterm.action

local function select_previous(kind)
  local selection = act.Multiple {
    act.CopyMode 'ClearSelectionMode',
    act.CopyMode 'MoveToScrollbackBottom',
    act.CopyMode { MoveBackwardZoneOfType = kind },
    act.CopyMode { SetSelectionMode = 'SemanticZone' },
  }
  return wezterm.action_callback(function(window, pane)
    if pane:is_alt_screen_active() then
      window:toast_notification('Terminal Command Tools', 'Leave the full-screen application first.', nil, 4000)
      return
    end
    local prompts = pane:get_semantic_zones('Prompt')
    local zones = pane:get_semantic_zones(kind)
    local prompt = prompts[#prompts]
    local completed = false
    if prompt then
      for _, zone in ipairs(zones) do
        if zone.start_y < prompt.start_y or
          (zone.start_y == prompt.start_y and zone.start_x < prompt.start_x) then
          completed = true
        end
      end
    end
    if not completed then
      window:toast_notification('Terminal Command Tools', 'No completed command/output markers. Enable Bash integration and run a command first.', nil, 5000)
      return
    end
    -- Reset the selection cursor, including when another selection is active.
    window:perform_action(act.ActivateCopyMode, pane)
    -- The copy overlay is created asynchronously on the first invocation.
    wezterm.time.call_after(0.05, function()
      window:perform_action(selection, pane)
    end)
  end)
end

return {
  default_prog = { '/bin/bash', '-l' },
  keys = {
    { key = 'i', mods = 'CTRL|SHIFT', action = select_previous('Input') },
    { key = 'o', mods = 'CTRL|SHIFT', action = select_previous('Output') },
    { key = 'c', mods = 'CTRL|SHIFT', action = act.Multiple {
      act.CopyTo 'Clipboard', act.CopyMode 'Close',
    } },
  },
}
