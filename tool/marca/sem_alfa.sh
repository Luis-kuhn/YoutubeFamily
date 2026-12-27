#!/bin/sh
# Tira o canal alfa do que não pode tê-lo, depois do icones_test.dart.
#
# O Flutter só grava PNG com alfa. O ícone de 1024 do iOS é recusado pela
# App Store com alfa, e o banner da TV não precisa dele. Passar por JPEG e
# voltar a PNG é o jeito do `sips` de achatar a imagem.
set -eu
cd "$(dirname "$0")/../.."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for f in \
  ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png \
  android/app/src/main/res/drawable-xhdpi/banner.png \
  android/app/src/main/res/drawable-xxhdpi/banner.png \
  android/app/src/main/res/drawable-xxxhdpi/banner.png
do
  sips -s format jpeg -s formatOptions 100 "$f" --out "$tmp/x.jpg" >/dev/null
  sips -s format png "$tmp/x.jpg" --out "$f" >/dev/null
done
