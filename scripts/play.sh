#!/bin/bash
# Plays a random phrase from sounds/<event>: prompt, permission or stop.
shopt -s nullglob
dir="$(cd "$(dirname "$0")/.." && pwd)/sounds/${1:?usage: play.sh prompt|permission|stop}"
files=("$dir"/*.wav)
[ ${#files[@]} -gt 0 ] || exit 0
file="${files[RANDOM % ${#files[@]}]}"

for player in afplay pw-play paplay aplay; do
  if command -v "$player" >/dev/null 2>&1; then
    exec "$player" "$file" >/dev/null
  fi
done

# Windows (Git Bash): the path goes through the environment, so quotes in it are safe.
if command -v powershell.exe >/dev/null 2>&1 && command -v cygpath >/dev/null 2>&1; then
  WAV="$(cygpath -w "$file")"
  export WAV
  # shellcheck disable=SC2016
  exec powershell.exe -NoProfile -NonInteractive -Command '(New-Object System.Media.SoundPlayer $env:WAV).PlaySync()' >/dev/null
fi
echo "warcraft-ru-sounds: no audio player found (afplay, pw-play, paplay, aplay, powershell.exe)" >&2
