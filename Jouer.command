#!/bin/zsh
# MAELSTROM — double-cliquez sur ce fichier pour jouer.
# Il lance le jeu directement, sans ouvrir l'éditeur Godot.
# Godot doit être installé dans le dossier Applications.

cd "$(dirname "$0")"
GODOT="/Applications/Godot.app/Contents/MacOS/Godot"

if [ ! -x "$GODOT" ]; then
  echo "Godot est introuvable dans le dossier Applications."
  echo "Appuyez sur Entrée pour fermer."
  read
  exit 1
fi

echo "Préparation du jeu…"
"$GODOT" --headless --path . --import > /dev/null 2>&1
echo "C'est parti ! (vous pouvez laisser cette fenêtre ouverte)"
"$GODOT" --path . > /dev/null 2>&1
