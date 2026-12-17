#!/bin/bash
# Runs every hook command with fake players and checks which file gets played.
set -u
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -f "$tmp"/*; rmdir "$tmp"' EXIT
fails=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: expected '$3', got '$2'"; fails=$((fails + 1)); fi; }

ln -s "$(command -v dirname)" "$tmp/dirname"
bash_bin="$(command -v bash)"
export CLAUDE_PLUGIN_ROOT="$root"

for pair in UserPromptSubmit:prompt Notification:permission Stop:stop; do
  hook="${pair%%:*}" event="${pair##*:}"
  cmd="$(jq -r ".hooks.${hook}[0].hooks[0].command" "$root/hooks/hooks.json")"
  for player in afplay aplay; do
    # shellcheck disable=SC2016
    printf '#!%s\necho "$1" > "%s/played"\n' "$bash_bin" "$tmp" > "$tmp/$player"
    chmod +x "$tmp/$player"
    rm -f "$tmp/played"
    PATH="$tmp" "$bash_bin" -c "${cmd/#bash/\"$bash_bin\"}"
    played="$(cat "$tmp/played" 2>/dev/null)"
    check "$hook plays from sounds/$event ($player)" "$(dirname "$played")" "$root/sounds/$event"
    check "$hook plays an existing file ($player)" "$([ -f "$played" ] && echo yes)" yes
    rm -f "$tmp/$player"
  done
done

PATH="$tmp" "$bash_bin" "$root/scripts/play.sh" stop 2>/dev/null
check "no player is not an error" "$?" 0

for f in "$root"/sounds/*/*.wav; do
  [ "$(head -c 4 "$f")" = RIFF ] || check "$f is WAV" no yes
done

[ "$fails" -eq 0 ] && echo "all passed" || exit 1
