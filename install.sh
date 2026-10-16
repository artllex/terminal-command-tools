#!/usr/bin/env bash
# System-wide OSC 133 integration. Run with sudo bash install.sh.
set -euo pipefail
mode=${1:---install}
case "$mode" in --install|--uninstall|--check) ;; *) echo 'Usage: sudo bash install.sh [--install|--uninstall|--check]'; exit 2;; esac
target=/etc/profile.d/terminal-command-marks.sh
marker='# terminal-command-marks managed hook'
hook='[ ! -r /etc/profile.d/terminal-command-marks.sh ] || . /etc/profile.d/terminal-command-marks.sh # terminal-command-marks managed hook'
rcfiles=()
for file in /etc/bash.bashrc /etc/bashrc; do
    [[ ! -f $file ]] || rcfiles+=("$file")
done
if [[ $mode == --check ]]; then
    test -f "$target"
    bash -n "$target"
    for file in "${rcfiles[@]}"; do grep -qF "$marker" "$file"; done
    echo 'Installed; syntax OK. Open a new interactive Bash session to activate.'
    exit
fi
[[ $EUID == 0 ]] || { echo 'Run with sudo bash install.sh'; exit 1; }
[[ -d /etc/profile.d && ${#rcfiles[@]} -gt 0 ]] || { echo 'Unsupported layout: requires /etc/profile.d and /etc/bash.bashrc or /etc/bashrc.'; exit 1; }
backup=$(mktemp -d /var/backups/terminal-command-marks.XXXXXXXX)
for file in "${rcfiles[@]}"; do cp -p "$file" "$backup/$(basename "$file")"; done
if [[ -f $target ]]; then cp -p "$target" "$backup/profile-hook.sh"; fi
echo "Backup: $backup"
if [[ $mode == --uninstall ]]; then
    for file in "${rcfiles[@]}"; do sed -i '\|# terminal-command-marks managed hook$|d' "$file"; done
    rm -f "$target"
    echo 'Removed system integration. Existing shells keep it until closed.'
    exit
fi
if [[ -e $target ]] && ! grep -qF '# terminal-command-marks version 1' "$target"; then
    echo "Refusing to replace unrelated file: $target"; exit 1
fi
cat > "$target" <<'INTEGRATION'
# terminal-command-marks version 1
# POSIX-compatible guard: /etc/profile.d is also read by non-Bash shells.
[ -n "${BASH_VERSION-}" ] || return 0
case $- in *i*) ;; *) return 0;; esac
case ${TERM-} in ''|dumb) return 0;; esac
[[ ${TERMINAL_COMMAND_MARKS_DISABLE:-0} != 1 ]] || return 0
(( BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 4) )) || return 0
[[ -z ${__tcm_loaded-} ]] || return 0
__tcm_loaded=1
# Prevent the earlier cloud-only integration from adding a second wrapper.
__cloud_marks_loaded=1

__tcm_prompt() {
    local previous_status=$?
    # Apply after user prompt hooks, preserving their text and colour codes.
    # Do not wrap prompts already integrated by another tool.
    if [[ ${PS1-} != *']133;'* && ${PS1-} != *']633;'* ]]; then
        PS1='\[\e]133;D\a\e]133;A\a\]'"${PS1-}"'\[\e]133;B\a\]'
    fi
    if [[ ${PS0-} != *']133;'* && ${PS0-} != *']633;'* ]]; then
        PS0='\e]133;C\a'"${PS0-}"
    fi
    # Continuation text would otherwise be included in multiline commands.
    PS2=''
    return "$previous_status"
}

# Preserve existing commands, including Bash 5.1+ PROMPT_COMMAND arrays.
if [[ $(declare -p PROMPT_COMMAND 2>/dev/null) == 'declare -a '* ]]; then
    if (( BASH_VERSINFO[0] < 5 || (BASH_VERSINFO[0] == 5 && BASH_VERSINFO[1] < 1) )); then
        unset __tcm_loaded
        return 0
    fi
    PROMPT_COMMAND+=(__tcm_prompt)
else
    if [[ -n ${PROMPT_COMMAND-} ]]; then PROMPT_COMMAND+=$'\n'; fi
    PROMPT_COMMAND+='__tcm_prompt'
fi
INTEGRATION
chmod 644 "$target"
bash -n "$target"
for file in "${rcfiles[@]}"; do
    if ! grep -qF "$marker" "$file"; then printf '\n%s\n' "$hook" >> "$file"; fi
    bash -n "$file"
done
echo 'Installed for all users. Reconnect SSH or open a new Bash session.'
