#!/bin/sh
# Gera as artes da ficha da Play com o visual atual (cabaninha) e copia para
# docs/loja/:
#   - icone-512.png        o ícone do app (o mesmo do iOS, 1024 → 512)
#   - destaque-<l>.jpg     imagem de destaque 1024×500
#   - capturas/<l>/N.jpg   6 capturas 1920×1080 com legenda
# para en-US e pt-BR.
#
#   sh tool/loja/vitrine.sh            # fotografa as telas e desenha tudo
#   SEM_PREVIA=1 sh tool/loja/vitrine.sh   # reaproveita as telas já tiradas
#
# As telas saem do tool/previa (tamanho tablet; em inglês com os vídeos de
# exemplo traduzidos) e as artes do molde tool/loja/vitrine.html, aberto no
# Chrome sem janela. A Play quer JPEG ou PNG sem alfa: tudo vira JPEG.
set -eu
cd "$(dirname "$0")/../.."
RAIZ=$(pwd)
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
SAIDA=build/vitrine
DESTINO=docs/loja

if [ -z "${SEM_PREVIA:-}" ]; then
  for l in pt en; do
    mkdir -p "$SAIDA/$l"
    PREVIA_LINGUA=$l PREVIA_SAIDA="$SAIDA/$l" \
      flutter test tool/previa/telas_test.dart --name "tablet" >/dev/null
  done
fi

PERFIL=$(mktemp -d)
trap 'rm -rf "$PERFIL"' EXIT

foto() { # largura altura consulta arquivo
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars \
    --user-data-dir="$PERFIL" --force-device-scale-factor=1 \
    --allow-file-access-from-files --virtual-time-budget=8000 \
    --window-size="$1,$2" --screenshot="$4" \
    "file://$RAIZ/tool/loja/vitrine.html?$3" >/dev/null 2>&1
  sips -s format jpeg -s formatOptions 92 "$4" --out "${4%.png}.jpg" >/dev/null
  rm "$4"
}

mkdir -p "$DESTINO"
sips -z 512 512 ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png \
  --out "$DESTINO/icone-512.png" >/dev/null

for par in pt:pt-BR en:en-US; do
  l=${par%%:*}
  idioma=${par#*:}
  foto 1024 500 "tipo=destaque&l=$l" "$DESTINO/destaque-$idioma.png"
  rm -rf "$DESTINO/capturas/$idioma"
  mkdir -p "$DESTINO/capturas/$idioma"
  for n in 1 2 3 4 5 6; do
    foto 1920 1080 "tipo=captura&n=$n&l=$l" "$DESTINO/capturas/$idioma/$n.png"
  done
done

ls -la "$DESTINO" "$DESTINO"/capturas/*
