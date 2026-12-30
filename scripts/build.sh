#!/bin/bash
# Construit DamaCraft.app (binaire universel arm64 + x86_64) et, au choix, un .dmg.
#   ./scripts/build.sh app       -> dist/DamaCraft.app
#   ./scripts/build.sh dmg       -> dist/DamaCraft.app + dist/DamaCraft-<version>.dmg (défaut)
#   ./scripts/build.sh install   -> compile et installe dans ~/Applications
# Version : variable d'environnement VERSION (ex. VERSION=1.2.0 ./scripts/build.sh dmg)
set -euo pipefail

cd "$(dirname "$0")/.."
ROOT="$(pwd)"
MODE="${1:-dmg}"
VERSION="${VERSION:-1.0.0}"
APP_NAME="DamaCraft"
DIST="$ROOT/dist"
APP="$DIST/$APP_NAME.app"

if ! command -v swift >/dev/null 2>&1; then
  echo "Swift introuvable. Installe Xcode (ou les Command Line Tools) puis réessaie." >&2
  exit 1
fi

echo "==> Compilation $APP_NAME $VERSION (universal)…"
swift build -c release --arch arm64 --arch x86_64
BIN_DIR="$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)"

echo "==> Assemblage de $APP_NAME.app…"
rm -rf "$DIST"
mkdir -p "$DIST"

# Le rack est stocké en plusieurs fichiers texte. On en fait l'icône .icns.
shopt -s nullglob
PARTS=( "$ROOT"/assets/logo.b64.[0-9] )
if [ -f "$ROOT/assets/logo.b64" ]; then
  cp "$ROOT/assets/logo.b64" "$DIST/logo.b64"
elif [ ${#PARTS[@]} -gt 0 ]; then
  cat "${PARTS[@]}" > "$DIST/logo.b64"
fi
if [ -f "$DIST/logo.b64" ]; then
  echo "==> Icône : rack de serveurs"
  LOGO_JPG="$DIST/logo-src.jpg"
  if ! base64 -D -i "$DIST/logo.b64" -o "$LOGO_JPG" 2>/dev/null; then
    base64 -d "$DIST/logo.b64" > "$LOGO_JPG"
  fi
  ICONSET="$DIST/DamaCraft.iconset"
  rm -rf "$ICONSET"
  mkdir -p "$ICONSET"
  sips -s format png -z 16 16 "$LOGO_JPG" --out "$ICONSET/icon_16x16.png" >/dev/null
  sips -s format png -z 32 32 "$LOGO_JPG" --out "$ICONSET/icon_16x16@2x.png" >/dev/null
  cp "$ICONSET/icon_16x16@2x.png" "$ICONSET/icon_32x32.png"
  sips -s format png -z 64 64 "$LOGO_JPG" --out "$ICONSET/icon_32x32@2x.png" >/dev/null
  sips -s format png -z 128 128 "$LOGO_JPG" --out "$ICONSET/icon_128x128.png" >/dev/null
  sips -s format png -z 256 256 "$LOGO_JPG" --out "$ICONSET/icon_128x128@2x.png" >/dev/null
  cp "$ICONSET/icon_128x128@2x.png" "$ICONSET/icon_256x256.png"
  sips -s format png -z 512 512 "$LOGO_JPG" --out "$ICONSET/icon_256x256@2x.png" >/dev/null
  cp "$ICONSET/icon_256x256@2x.png" "$ICONSET/icon_512x512.png"
  sips -s format png -z 1024 1024 "$LOGO_JPG" --out "$ICONSET/icon_512x512@2x.png" >/dev/null
  iconutil -c icns "$ICONSET" -o "$ROOT/DamaCraftRack.icns"
  cp "$ROOT/DamaCraftRack.icns" "$ROOT/DamaCraft.icns"
  sips -s format png -z 512 512 "$LOGO_JPG" --out "$ROOT/assets/logo.png" >/dev/null
fi

mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/$APP_NAME" "$APP/Contents/MacOS/$APP_NAME"
chmod +x "$APP/Contents/MacOS/$APP_NAME"
sed "s/__VERSION__/$VERSION/g" packaging/Info.plist > "$APP/Contents/Info.plist"
printf 'APPL????' > "$APP/Contents/PkgInfo"
if [ -f "$ROOT/DamaCraftRack.icns" ]; then
  cp "$ROOT/DamaCraftRack.icns" "$APP/Contents/Resources/DamaCraftRack.icns"
elif [ -f "$ROOT/DamaCraft.icns" ]; then
  cp "$ROOT/DamaCraft.icns" "$APP/Contents/Resources/DamaCraft.icns"
  echo "Ancienne icône seulement : le rack n'a pas été généré."
else
  echo "Icône introuvable."
fi

codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP" && echo "    signature ad hoc OK"

case "$MODE" in
  app)
    echo "OK $APP"
    ;;
  install)
    osascript -e "tell application \"$APP_NAME\" to quit" >/dev/null 2>&1 || true
    mkdir -p "$HOME/Applications"
    rm -rf "$HOME/Applications/$APP_NAME.app"
    cp -R "$APP" "$HOME/Applications/$APP_NAME.app"
    xattr -dr com.apple.quarantine "$HOME/Applications/$APP_NAME.app" >/dev/null 2>&1 || true
    touch "$HOME/Applications/$APP_NAME.app"
    killall Dock >/dev/null 2>&1 || true
    echo "OK Installé : $HOME/Applications/$APP_NAME.app"
    open "$HOME/Applications/$APP_NAME.app"
    ;;
  dmg)
    echo "==> Création du .dmg…"
    STAGE="$DIST/dmg-stage"
    DMG="$DIST/$APP_NAME-$VERSION.dmg"
    mkdir -p "$STAGE"
    cp -R "$APP" "$STAGE/"
    ln -s /Applications "$STAGE/Applications"
    cat > "$STAGE/LISEZ-MOI.txt" <<'TXT'
DamaCraft — premier lancement

1. Glisse DamaCraft dans le dossier Applications.
2. Ouvre DamaCraft. Si macOS affiche « Apple ne peut pas vérifier… » :
   - Ouvre Réglages Système > Confidentialité et sécurité,
   - descends jusqu'au message sur DamaCraft et clique sur « Ouvrir quand même ».
   (L'app n'est pas encore notarisée par Apple ; cette étape n'est nécessaire qu'une fois.)
3. Il faut un JDK Java installé pour lancer un serveur Minecraft : https://adoptium.net
TXT
    hdiutil create -volname "$APP_NAME" -srcfolder "$STAGE" -ov -format UDZO -fs HFS+ "$DMG"
    rm -rf "$STAGE"
    (cd "$DIST" && shasum -a 256 "$(basename "$DMG")" > "$(basename "$DMG").sha256")
    echo "OK $DMG"
    ;;
  *)
    echo "Mode inconnu : $MODE (app | dmg | install)" >&2
    exit 2
    ;;
esac
