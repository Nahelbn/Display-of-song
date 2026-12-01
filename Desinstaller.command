#!/bin/bash
# Retire Raccoe du Mac.
pkill -x Raccoe 2>/dev/null
rm -rf "$HOME/Applications/Raccoe.app"
rm -f "$HOME/Library/LaunchAgents/fr.raccoe.app.plist"
echo "Raccoe est désinstallé."
echo "Tes raccourcis sont conservés dans ~/Library/Application Support/Raccoe"
echo "(supprime ce dossier si tu veux tout effacer)."
read -n 1 -s -r -p "Appuie sur une touche pour fermer."; echo
