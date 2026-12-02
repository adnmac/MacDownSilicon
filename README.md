# MacDownSilicon

Portage de **[MacDown](https://github.com/MacDownApp/macdown)** pour les Mac à puce Apple Silicon (M1, M2, M3, M4…), compilé en arm64 natif, sans Rosetta.

## Crédits

MacDown a été créé par **Tzu-ping Chung** ([@uranusjr](https://github.com/uranusjr)) et est maintenu par ses contributeurs dans le dépôt d'origine : **https://github.com/MacDownApp/macdown**. Tout le mérite de l'application lui revient, ainsi qu'à la communauté MacDown. MacDown s'inspire lui-même de [Mou](http://mouapp.com), de Chen Luo.

Ce dépôt est une copie de ce projet, avec son historique complet, et n'ajoute que les modifications nécessaires pour qu'il fonctionne sur Apple Silicon. Il est distribué sous la même [licence MIT](LICENSE), dont la mention de copyright d'origine est conservée.

## Modifications par rapport au dépôt d'origine

- **Sparkle retiré** : la version 1.18.1 utilisée par MacDown n'existait qu'en binaire Intel (x86_64), et son canal de mises à jour ne propose que la version Intel. Il est remplacé par une vérification des releases de ce dépôt GitHub (voir plus bas).
- **Version minimale de macOS : 10.8 → 12.0**, le minimum accepté par les versions récentes d'Xcode (Podfile et projet Xcode).
- **App renommée `MacDownSilicon.app`** (nom et menus). L'identifiant `com.uranusjr.macdown` et le dossier de données `~/Library/Application Support/MacDown` sont conservés : les réglages d'une installation MacDown existante sont repris, et l'outil en ligne de commande `macdown` fonctionne toujours. Conséquence : ne gardez pas MacDown et MacDownSilicon installés en même temps.
- **Correction d'un plantage au démarrage** dans `MPToolbarController.m` : la construction de la barre d'outils lisait au-delà de la fin de tableaux C (dont un tableau vide). Sur Intel l'erreur passait inaperçue ; sur Apple Silicon l'app plantait à l'ouverture de chaque fenêtre.

## Compiler

Prérequis : Xcode et CocoaPods (`brew install cocoapods`).

```bash
git clone --recursive https://github.com/adnmac/MacDownSilicon.git
cd MacDownSilicon
./build-silicon.sh
```

L'application compilée se trouve ensuite dans `build/Build/Products/Release/MacDownSilicon.app`.

## Mises à jour

Au démarrage, l'app interroge les [releases GitHub de MacDownSilicon](https://github.com/adnmac/MacDownSilicon/releases) et affiche une alerte si une version plus récente existe (boutons **Télécharger**, **Plus tard**, **Ignorer cette version**). Le menu **MacDown → Vérifier les mises à jour** lance la même vérification à la demande. La case « inclure les préversions » des réglages est respectée.

Sparkle et le canal de mises à jour officiel de MacDown (qui ne propose que la version Intel) ont été retirés.

### Publier une nouvelle version

1. Augmenter `MDSReleaseNumber` dans `MacDown/MacDown-Info.plist` (2, 3, 4…).
2. Compiler avec `./build-silicon.sh`, zipper `MacDownSilicon.app`.
3. Créer la release GitHub avec un tag qui se termine par `-silicon.N`, où N est ce même numéro (par exemple `v0.8.0-silicon.3`).

L'app compare son `MDSReleaseNumber` au plus grand N trouvé dans les tags des releases (un tag sans `-silicon.N` compte pour 1).

---

*Ci-dessous, le README d'origine de MacDown.*

# MacDown

[![](https://img.shields.io/github/release/MacDownApp/macdown.svg)](http://macdown.uranusjr.com/download/latest/)
![Total downloads](https://img.shields.io/github/downloads/MacDownApp/macdown/latest/total.svg)
[![Build Status](https://travis-ci.org/MacDownApp/macdown.svg?branch=master)](https://travis-ci.org/MacDownApp/macdown)


MacDown is an open source Markdown editor for OS X, released under the MIT License. The author stole the idea from [Chen Luo](https://twitter.com/chenluois)’s [Mou](http://mouapp.com) so that people can make crappy clones.

Visit the [project site](http://macdown.uranusjr.com/) for more information, or download [MacDown.app.zip](http://macdown.uranusjr.com/download/latest/) directly from the [latest releases](https://github.com/MacDownApp/macdown/releases/latest) page.

## Install

[Download](http://macdown.uranusjr.com/download/latest/), unzip, and drag the app to Applications folder. MacDown is also available through [Homebrew Cask](https://caskroom.github.io/):

    brew install --cask macdown

## Screenshot

![screenshot](assets/screenshot.png)

## License

MacDown is released under the terms of MIT License. You may find the content of the license [here](http://opensource.org/licenses/MIT), or inside the `LICENSE` directory.

You may find full text of licenses about third-party components in the `LICENSE` directory, or the **About MacDown** panel in the application.

The following editor themes and CSS files are extracted from [Mou](http://mouapp.com), courtesy of Chen Luo:

* Mou Fresh Air
* Mou Fresh Air+
* Mou Night
* Mou Night+
* Mou Paper
* Mou Paper+
* Tomorrow
* Tomorrow Blue
* Tomorrow+
* Writer
* Writer+
* Clearness
* Clearness Dark
* GitHub
* GitHub2

## Development

### Requirements

If you wish to build MacDown yourself, you will need the following components/tools:

* OS X SDK (10.14 or later)
* Git
* [Bundler](http://bundler.io)

> Note: Old versions of CocoaPods are not supported. Please use Bundler to execute CocoaPods, or make sure your CocoaPods is later than shown in `Gemfile.lock`.

> Note: The Command Line Tools (CLT) should be unnecessary. If you failed to compile without it, please install CLT with
>
>     xcode-select --install
>
> and report back.

An appropriate SDK should be bundled with Xcode 5 or later versions.

### Environment Setup

After cloning the repository, run the following commands inside the repository root (directory containing this `README.md` file):

    git submodule update --init
    bundle install
    bundle exec pod install
    make -C Dependency/peg-markdown-highlight

and open `MacDown.xcworkspace` in Xcode. The first command initialises the dependency submodule(s) used in MacDown; the second one installs dependencies managed by CocoaPods.

Refer to the official guides of Git and CocoaPods if you need more instructions. If you run into build issues later on, try running the following commands to update dependencies:

    git submodule update
    bundle exec pod install

### Translation

Please help translation on [Transifex](https://www.transifex.com/macdown/macdown/).

![Transifex translation percentage](https://www.transifex.com/projects/p/macdown/resource/macdownxliff/chart/image_png/)

## Discussion

[![Gitter](https://badges.gitter.im/Join%20Chat.svg)](https://gitter.im/MacDownApp/macdown)

Join our [Gitter channel](https://gitter.im/MacDownApp/macdown) if you have any problems with MacDown. Any suggestions are welcomed, too!

You can also [file an issue directly](https://github.com/MacDownApp/macdown/issues/new) on GitHub if you prefer so. But please, **search first to make sure no-one has reported the same issue already** before opening one yourself. MacDown does not update in your computer immediately when we make changes, so something you experienced might be known, or even fixed in the development version.

MacDown depends a lot on other open source projects, such as [Hoedown](https://github.com/hoedown/hoedown) for Markdown-to-HTML rendering, [Prism](http://prismjs.com) for syntax highlighting (in code blocks), and [PEG Markdown Highlight](https://github.com/ali-rantakari/peg-markdown-highlight) for editor highlighting. If you find problems when using those particular features, you can also consider reporting them directly to upstream projects as well as to MacDown’s issue tracker. I will do what I can if you report it here, but sometimes it can be more beneficial to interact with them directly.

## Tipping

If you find MacDown suitable for your needs, please consider [giving me a tip through PayPal](http://macdown.uranusjr.com/faq/#donation). Or, if you prefer to buy me a drink *personally* instead, just [send me a tweet](https://twitter.com/uranusjr) when you visit [Taipei, Taiwan](http://en.wikipedia.org/wiki/Taipei), where I live. I look forward to meeting you!

