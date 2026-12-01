# Contribuer à Raccoe

Merci de t'intéresser au projet !

## Avant de commencer

- Cherche dans les [issues](../../issues) : ton idée ou ton bug y est peut-être déjà.
- Pour une grosse fonction, ouvre d'abord une issue pour en discuter.

## Le code

- Tout tient dans `Sources/main.swift` (Swift 5, SwiftUI + AppKit + CoreAudio, macOS 12 minimum).
- Garde l'app simple : une fonction à la fois, interface claire, aucun réglage inutile.
- L'apparence suit le système : pas de thème personnalisé. Les valeurs propres à chaque macOS sont dans `Look`.
- Les textes passent par `Txt` : ajoute **les 6 langues** (fr, en, es, de, it, pt) pour chaque nouvelle clé, sans doublon.
- Aucune marque dans l'interface : les noms d'apps sont lus à l'exécution.
- Évite les vues SwiftUI de plus de 10 enfants directs : découpe en sous-vues.
- Pas de dépendance externe.

## Vérifier

```sh
swiftc -O -swift-version 5 Sources/main.swift -o /tmp/Raccoe
```

La commande doit passer sans erreur (la CI la lance sur chaque pull request). Teste à la main sur ta version de macOS et dis laquelle dans la pull request.

## Pull request

1. Une branche par sujet, des commits courts et clairs.
2. Décris le changement, ajoute des captures pour l'interface.
3. Mets à jour le `CHANGELOG.md`.
