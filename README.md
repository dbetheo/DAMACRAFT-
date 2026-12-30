<p align="center">
  <img src="assets/logo.svg" width="128" alt="DamaCraft">
</p>

<h1 align="center">DamaCraft</h1>

<p align="center">
  Crée et gère tes serveurs Minecraft depuis une application Mac.<br>
  Paper, Purpur, Spigot, Vanilla. macOS 14 ou plus, Apple Silicon et Intel.
</p>

<p align="center">
  <a href="https://github.com/dbetheo/DAMACRAFT-/releases/download/v1.0.0/DamaCraft-1.0.0.dmg"><strong>Télécharger DamaCraft 1.0.0</strong></a>
  ·
  <a href="https://github.com/dbetheo/DAMACRAFT-/releases/latest">Toutes les versions</a>
</p>

DamaCraft n'est pas un launcher de jeu. C'est le panneau du serveur : tu crées le monde, tu le démarres, tu vois qui est connecté, tu installes des plugins et tu fais des sauvegardes. Tout reste sur ton Mac.

DamaCraft n'est pas affilié à Mojang ni à Microsoft.

## Installation

1. Télécharge [DamaCraft-1.0.0.dmg](https://github.com/dbetheo/DAMACRAFT-/releases/download/v1.0.0/DamaCraft-1.0.0.dmg) (environ 4 Mo).
2. Ouvre le disque et glisse **DamaCraft** dans **Applications**.
3. Au premier lancement, macOS peut dire « Apple ne peut pas vérifier… ». L'application est signée en local, pas notarisée. Va dans **Réglages Système → Confidentialité et sécurité**, puis **Ouvrir quand même**. Une seule fois.
4. Installe un JDK 21 ou plus récent : [Adoptium](https://adoptium.net). Sans Java, le serveur ne démarre pas. Le Java fourni par macOS (`/usr/bin/java`) ne suffit pas.

Le fichier [`.sha256`](https://github.com/dbetheo/DAMACRAFT-/releases/download/v1.0.0/DamaCraft-1.0.0.dmg.sha256) permet de vérifier le téléchargement.

## Ce que tu peux faire

- Créer un serveur **Paper**, **Purpur**, **Spigot** ou **Vanilla**, choisir la version, le dossier et la mémoire.
- Suivre plusieurs serveurs : CPU, RAM, TPS, joueurs, port, console.
- Installer plugins et mods depuis **Modrinth**, filtrés pour ta version.
- Modifier `server.properties` et les fichiers `.yml` des plugins.
- Gérer les joueurs : kick, ban, op, gamemode, whitelist.
- Sauvegarder à chaud (`save-off` puis `save-all`), avec rotation, et restaurer un monde.
- Recevoir une notification macOS ou un message Discord (arrivée, départ, plantage).
- Relancer automatiquement après un crash, avec une limite pour ne pas boucler.

Les réglages restent dans les préférences du Mac. Rien n'est envoyé ailleurs, sauf le webhook Discord si tu en colles un.

## Compiler soi-même

Xcode 15 ou les Command Line Tools.

```bash
git clone https://github.com/dbetheo/DAMACRAFT-.git
cd DAMACRAFT-
./scripts/build.sh app       # dist/DamaCraft.app
./scripts/build.sh dmg       # dist/DamaCraft-<version>.dmg
./scripts/build.sh install   # compile et ouvre ~/Applications/DamaCraft.app
```

`VERSION=1.2.0 ./scripts/build.sh dmg` fixe le numéro. Un double-clic sur `Installer-DamaCraft.command` fait la même installation.

Un tag `v*` déclenche la compilation sur GitHub Actions et publie le `.dmg` dans les Releases.

```bash
git tag v1.1.0
git push origin v1.1.0
```

## Licence

[MIT](LICENSE). Tu peux l'utiliser, la modifier et la redistribuer. Minecraft, Paper, Purpur, Spigot et Modrinth restent la propriété de leurs auteurs.
