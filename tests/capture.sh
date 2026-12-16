#!/bin/zsh
# Lance le jeu en démonstration et enregistre une capture d'écran.
# Usage : tests/capture.sh fichier.png [images]
cd "$(dirname "$0")/.."
G=/Applications/Godot.app/Contents/MacOS/Godot
OUT="${1:-captures/demo.png}"; FRAMES="${2:-420}"; shift 2 2>/dev/null; EXTRA=("$@")
"$G" --path . --windowed --resolution 1600x900 --position 30000,30000 -- --demo --capture="$PWD/$OUT" --frames="$FRAMES" "${EXTRA[@]}" > /tmp/maelstrom-capture.log 2>&1 &
PID=$!
for i in $(seq 1 150); do kill -0 $PID 2>/dev/null || break; sleep 1; done
kill $PID 2>/dev/null
grep -E "ERROR|SCRIPT ERROR|Capture|Clip" /tmp/maelstrom-capture.log
