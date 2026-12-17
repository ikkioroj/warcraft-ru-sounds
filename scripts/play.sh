#!/bin/bash
# Plays a random phrase from sounds/<event>: prompt, permission or stop.
shopt -s nullglob
dir="$(cd "$(dirname "$0")/.." && pwd)/sounds/${1:?usage: play.sh prompt|permission|stop}"
files=("$dir"/*.wav)
[ ${#files[@]} -gt 0 ] || exit 0

for player in afplay pw-play paplay aplay; do
  if command -v "$player" >/dev/null 2>&1; then
    exec "$player" "${files[RANDOM % ${#files[@]}]}" >/dev/null
  fi
done
echo "warcraft-ru-sounds: no audio player found (afplay, pw-play, paplay, aplay)" >&2
