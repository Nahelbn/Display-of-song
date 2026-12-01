#!/bin/bash
# Installe Raccoe dans la barre de menus. Double-clique ce fichier.
cd "$(dirname "$0")" || exit 1
# Retire le blocage « fichier téléchargé » de tout le dossier (sinon macOS refuse d'ouvrir certains fichiers).
xattr -cr . >/dev/null 2>&1
chmod +x ./*.command >/dev/null 2>&1

APP="$HOME/Applications/Raccoe.app"
AGENT="$HOME/Library/LaunchAgents/fr.raccoe.app.plist"

pause() { [ -n "$RACCOE_AUTO" ] && return 0; echo; read -n 1 -s -r -p "Appuie sur une touche pour fermer."; echo; }

echo "=== Installation de Raccoe ==="
echo

if [ "$(uname)" != "Darwin" ]; then
  echo "Ce programme fonctionne seulement sur un Mac."; pause; exit 1
fi

# 1. Outils Apple (gratuits) : nécessaires une seule fois pour fabriquer l'app.
if ! xcrun --find swiftc >/dev/null 2>&1; then
  echo "Il faut d'abord installer les outils de développement d'Apple (gratuits)."
  echo "Une fenêtre Apple va s'ouvrir : clique sur « Installer » et attends la fin."
  xcode-select --install >/dev/null 2>&1
  echo
  echo "Quand c'est terminé, double-clique de nouveau sur Installer.command."
  pause; exit 1
fi

# 2. Fabrication de l'app.
echo "Fabrication de l'app (environ 1 minute)..."
mkdir -p build
ARCH="$(uname -m)"
MAJOR="$(sw_vers -productVersion | cut -d. -f1)"
BUILT=0
SETS=("")
: > build/erreurs.txt
for F in "${SETS[@]}"; do
  if swiftc -O -swift-version 5 $F -target "$ARCH-apple-macos12.0" Sources/main.swift -o build/Raccoe 2> build/essai.txt; then
    BUILT=1
    echo "Options de fabrication : ${F:-aucune}" > build/options.txt
    break
  fi
  { echo "=== Essai avec options : ${F:-aucune} ==="; cat build/essai.txt; } >> build/erreurs.txt
done
if [ "$BUILT" != "1" ]; then
  echo
  echo "La fabrication a échoué. Voici le message d'erreur :"
  echo "-----------------------------------------------"
  head -n 40 build/erreurs.txt
  echo "-----------------------------------------------"
  echo "Le message complet est dans : $(pwd)/build/erreurs.txt"
  echo "Envoie-le moi et je corrige."
  pause; exit 1
fi
[ -f build/options.txt ] && cat build/options.txt

# Garde une copie des sources : Raccoe peut ainsi se refabriquer seul après une mise à jour de macOS.
KEEP="$HOME/Library/Application Support/Raccoe/source"
if [ "$(pwd -P)" != "$KEEP" ]; then
  mkdir -p "$KEEP"
  rsync -a --exclude build --exclude .git --exclude .DS_Store ./ "$KEEP/" >/dev/null 2>&1
fi

# 3. Installation dans Applications (dossier personnel).
# Retire l'ancienne version « Raccourcis » si elle était installée.
pkill -x Raccourcis 2>/dev/null
rm -rf "$HOME/Applications/Raccourcis.app"
launchctl unload "$HOME/Library/LaunchAgents/fr.raccourcis.barre.plist" 2>/dev/null
rm -f "$HOME/Library/LaunchAgents/fr.raccourcis.barre.plist"
pkill -x Raccoe 2>/dev/null
mkdir -p "$HOME/Applications"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp build/Raccoe "$APP/Contents/MacOS/Raccoe"
cp Info.plist "$APP/Contents/Info.plist"
codesign --force --deep -s - "$APP" >/dev/null 2>&1
xattr -dr com.apple.quarantine "$APP" >/dev/null 2>&1

# 4. Lancement automatique à l'ouverture de session.
mkdir -p "$HOME/Library/LaunchAgents"
cat > "$AGENT" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key>
	<string>fr.raccoe.app</string>
	<key>ProgramArguments</key>
	<array>
		<string>$APP/Contents/MacOS/Raccoe</string>
	</array>
	<key>RunAtLoad</key>
	<true/>
</dict>
</plist>
PLIST

# 5. Démarrage, puis vérification : si Raccoe ne reste pas ouverte, on cherche pourquoi.
open "$APP"
sleep 6
if ! pgrep -x Raccoe >/dev/null; then
  echo
  echo "Raccoe ne reste pas ouverte. Recherche du problème..."
  ( "$APP/Contents/MacOS/Raccoe" > build/lancement.txt 2>&1 & P=$!; sleep 6; kill $P 2>/dev/null )
  echo "--- Messages au lancement ---"
  tail -n 15 build/lancement.txt
  D="$HOME/Library/Application Support/Raccoe/diagnostic.txt"
  if [ -f "$D" ]; then echo "--- Diagnostic de Raccoe ---"; cat "$D"; fi
  C="$(ls -t "$HOME"/Library/Logs/DiagnosticReports/Raccoe* 2>/dev/null | head -1)"
  if [ -n "$C" ]; then echo "--- Rapport de plantage : $C ---"; head -n 25 "$C"; fi
  echo "-----------------------------"
  echo "Envoie-moi ce texte et je corrige."
  pause; exit 1
fi
echo
echo "C'est installé."
echo "Cherche ton icône dans la barre du haut, à côté de la batterie, et clique dessus : le mélangeur s'ouvre."
echo "Elle s'ouvrira toute seule au prochain démarrage du Mac."
pause
