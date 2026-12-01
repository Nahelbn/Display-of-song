<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/logo-dark.svg">
    <img src="docs/logo.svg" alt="Raccoe" width="96">
  </picture>
</p>

<h1 align="center">Raccoe</h1>

<p align="center"><b>Le mixeur audio de la barre des menus de macOS.</b><br>
Volume, micro, sortie audio — une icône qui suit ce qui joue.</p>

<p align="center">
  <img alt="macOS 12+" src="https://img.shields.io/badge/macOS-12%2B-lightgrey?logo=apple&logoColor=white">
  <img alt="Swift 5" src="https://img.shields.io/badge/Swift-5-orange?logo=swift&logoColor=white">
  <img alt="6 langues" src="https://img.shields.io/badge/langues-fr%20en%20es%20de%20it%20pt-blue">
  <img alt="Open source" src="https://img.shields.io/badge/open%20source-oui-brightgreen">
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/mixeur-dark.png">
    <img src="docs/mixeur-light.png" alt="Le mixeur de Raccoe" width="300">
  </picture>
  &nbsp;&nbsp;
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/reglages-dark.png">
    <img src="docs/reglages-light.png" alt="Les réglages de Raccoe" width="300">
  </picture>
</p>
<p align="center"><sub>Aperçu de l'interface (clair / sombre selon ton thème GitHub).</sub></p>

## Fonctions

- **Curseurs en pilule** pour le volume et le micro, appliqués pendant le glissement.
- **Coupure en un clic** : touche l'icône d'un curseur, le niveau précédent est rétabli à la réactivation.
- **Choix de la sortie audio** (haut-parleurs, casque, écran…).
- **Icône qui suit la lecture** : pochette du morceau, photo de la chaîne pour une vidéo, logo de la plateforme pour une série, sinon l'app. Désactivable.
- **Suit ton macOS** : clair/sombre, couleur d'accent et style propre à ta version (12, 13–15, 26+), sans réglage.
- **6 langues** : français, anglais, espagnol, allemand, italien, portugais.
- **Mises à jour intégrées** depuis les releases de ce dépôt.
- **Rien n'est enregistré, rien n'est envoyé** (hors récupération des images de pochette/chaîne).

## Installer

Prérequis : macOS 12 ou plus récent et les outils Apple (`xcode-select --install`).

1. Télécharge `Raccoe.zip` dans la page [**Releases**](../../releases/latest) et décompresse-le.
2. Double-clique sur `Installer.command` (clic droit › Ouvrir si macOS refuse).
3. L'icône apparaît dans la barre des menus. Clic droit dessus pour quitter.

L'installateur compile l'app sur ton Mac (environ 1 minute), l'installe dans `~/Applications` et la lance à l'ouverture de session.
Désinstaller : `Desinstaller.command`.

## Utiliser

| Geste | Effet |
|---|---|
| Clic sur l'icône de la barre | Ouvre le mixeur |
| Glisser un curseur | Règle le volume / le micro, instantanément |
| Clic sur l'icône d'un curseur | Coupe / rétablit |
| Clic sur une sortie | Change la sortie audio |
| Engrenage | Réglages : langue, icône selon la lecture, ouverture à la connexion, mises à jour |
| Clic droit sur l'icône | Quitter |

### Autorisations

macOS peut demander l'autorisation de contrôler le lecteur de musique ou le navigateur : elle sert uniquement à lire le titre ou l'adresse de l'onglet en cours pour choisir l'icône. Refuser n'empêche pas le mixeur de fonctionner.

## Mises à jour

Raccoe vérifie les releases de ce dépôt 20 secondes après le lancement ; un point rouge apparaît sur l'engrenage s'il y a mieux. **Réglages › Mises à jour › Installer** télécharge la nouvelle version, la compile et relance l'app.

Après une mise à jour **majeure de macOS**, Raccoe se refabrique seul à partir de la copie de ses sources (`~/Library/Application Support/Raccoe/source`).

## Compiler à la main

```sh
swiftc -O -swift-version 5 Sources/main.swift -o Raccoe
```

Un seul fichier (`Sources/main.swift`) : Swift, SwiftUI, AppKit, CoreAudio.

## Publier une version (mainteneurs)

```sh
git tag v3.4 && git push --tags
```

Le workflow [`release.yml`](.github/workflows/release.yml) compile, fabrique `Raccoe.zip`, renseigne le dépôt dans `Info.plist` (clé `RaccoeRepo`) et crée la release. Voir aussi le [CHANGELOG](CHANGELOG.md).

## Contribuer

Les idées et les corrections sont bienvenues : lis [CONTRIBUTING.md](CONTRIBUTING.md), ouvre une [issue](../../issues/new/choose) ou une pull request. Merci de respecter le [code de conduite](CODE_OF_CONDUCT.md). Pour une faille de sécurité, voir [SECURITY.md](SECURITY.md).

## Feuille de route

- [ ] Égaliseur
- [ ] Volume par application
- [ ] Alertes sonores
