#!/usr/bin/env bash
# Per-user graphical launcher; does not replace GNOME Terminal or its settings.
set -euo pipefail
mode=install
install_terminal=0
for argument in "$@"; do
    case "$argument" in
        --check) mode=check ;;
        --uninstall) mode=uninstall ;;
        --install-wezterm) install_terminal=1 ;;
        --help|-h)
            echo 'Usage: bash install-ubuntu.sh [--install-wezterm | --check | --uninstall]'
            echo 'Creates a separate Terminal Command Tools (WezTerm) launcher for this user.'
            echo 'GNOME Terminal has no equivalent semantic selection actions; it is not modified.'
            exit 0 ;;
        *) echo "Unknown option: $argument" >&2; exit 2 ;;
    esac
done
if [[ $mode != install && $install_terminal == 1 ]]; then echo 'Use --install-wezterm only with installation.' >&2; exit 2; fi
if (( install_terminal )) && ! command -v wezterm >/dev/null; then
    command -v apt-get >/dev/null || { echo 'Automatic package installation requires Ubuntu/Debian APT.' >&2; exit 1; }
    # Opt-in installation using the upstream signed APT repository.
    sudo apt-get update
    sudo apt-get install -y ca-certificates curl gnupg
    keyring=/usr/share/keyrings/wezterm-fury.gpg
    source_file=/etc/apt/sources.list.d/wezterm.list
    source_line='deb [signed-by=/usr/share/keyrings/wezterm-fury.gpg] https://apt.fury.io/wez/ * *'
    if sudo test -f "$source_file" && ! sudo grep -qxF "$source_line" "$source_file"; then
        echo "Existing $source_file differs; configure the upstream repository manually." >&2; exit 1
    fi
    if ! sudo test -f "$keyring"; then
        curl -fsSL https://apt.fury.io/wez/gpg.key | sudo gpg --batch --yes --dearmor -o "$keyring"
        sudo chmod 644 "$keyring"
    fi
    if ! sudo test -f "$source_file"; then printf '%s\n' "$source_line" | sudo tee "$source_file" >/dev/null; fi
    sudo apt-get update
    sudo apt-get install -y wezterm
fi
base=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
command -v python3 >/dev/null || { echo 'Requires Python 3 (sudo apt install python3).' >&2; exit 1; }
python3 "$base/ubuntu/configure.py" "$mode" --source "$base/ubuntu/wezterm.lua"
