#!/usr/bin/env bash
# Run without sudo; tests in isolated Bash processes, not the current shell.
set -eu
cd -- "$(dirname -- "$0")"
temp=$(mktemp)
trap 'rm -f "$temp"' EXIT
sed -n "/^cat > .*<<'INTEGRATION'$/,/^INTEGRATION$/p" install.sh | sed '1d;$d' > "$temp"
bash -n install.sh
bash -n "$temp"
for variant in scalar array; do
    TERM=xterm-256color bash --noprofile --norc -ic '
      PS1="CUSTOM> "
      PS0=""
      if [[ $2 == array ]]; then
        PROMPT_COMMAND=("PS1=\"CUSTOM> \"")
      else
        PROMPT_COMMAND="PS1=\"CUSTOM> \""
      fi
      source "$1"
      source "$1"
      for pass in 1 2; do
        if [[ $2 == array ]]; then
          for hook in "${PROMPT_COMMAND[@]}"; do eval "$hook"; done
        else
          eval "$PROMPT_COMMAND"
        fi
        [[ $PS1 == *"CUSTOM> "* && $PS1 == *"]133;A"* && $PS1 == *"]133;B"* ]] || exit 11
        [[ $PS0 == "\e]133;C\a" ]] || exit 12
      done
      [[ $PROMPT_COMMAND != *__tcm_prompt*__tcm_prompt* ]] || exit 13
      echo "PASS: $2, repeated load, prompt reset and output markers"
    ' bash "$temp" "$variant"
done
TERM=dumb bash --noprofile --norc -ic 'source "$1"; [[ -z ${__tcm_loaded-} ]]' bash "$temp"
bash --noprofile --norc -c 'source "$1"; test -z "${__tcm_loaded-}"' bash "$temp"
sh -c '. "$1"' sh "$temp"
echo 'PASS: dumb terminal, noninteractive Bash, POSIX shell guard'
