#!/bin/sh
# Converte o que o capturas_test.dart gerou para os formatos do Play Console
# e copia para docs/loja/.
#
# - Ícone: PNG 512×512 de 32 bits (com alfa), como o Play pede.
# - Imagem de destaque e capturas: o Play aceita JPEG ou PNG de 24 bits SEM
#   alfa. O Flutter só grava PNG com alfa, então tudo vira JPEG aqui.
set -eu
cd "$(dirname "$0")/../.."

origem=build/loja/png
destino=docs/loja
mkdir -p "$destino"

cp "$origem/icone-512.png" "$destino/icone-512.png"

for idioma in en-US pt-BR; do
  sips -s format jpeg -s formatOptions 92 "$origem/destaque-$idioma.png" \
    --out "$destino/destaque-$idioma.jpg" >/dev/null
  mkdir -p "$destino/capturas/$idioma"
  for f in "$origem/$idioma"/*.png; do
    nome=$(basename "$f" .png)
    sips -s format jpeg -s formatOptions 90 "$f" \
      --out "$destino/capturas/$idioma/$nome.jpg" >/dev/null
  done
done

ls -la "$destino" "$destino"/capturas/*
