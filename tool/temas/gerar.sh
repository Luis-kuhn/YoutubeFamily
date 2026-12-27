#!/bin/sh
# Gera os fundos de tema da criança a partir das artes originais em `temas/`.
#
#     sh tool/temas/gerar.sh
#
# Para cada arte saem dois WebP: `assets/temas/<id>.webp`, em 1920 de largura
# (o fundo da home, do tamanho de uma TV 1080p), e
# `assets/temas/mini/<id>.webp`, em 480 (a miniatura na tela de escolha). As
# originais têm 2688×1512 e somam 15 MB; assim o APK leva uns 3 MB.
#
# Tema novo: ponha a arte em `temas/`, acrescente a linha abaixo, acrescente
# o tema em `lib/kid/temas.dart` e os dois arquivos no `pubspec.yaml`. O
# `test/temas_test.dart` reclama se algum dos três ficar faltando.
#
# Precisa do `cwebp` (brew install webp).
set -eu

cd "$(dirname "$0")/../.."

origem=temas
destino=assets/temas
mkdir -p "$destino/mini"

# arquivo original → id do tema
while read -r arquivo id; do
  [ -z "$arquivo" ] && continue
  cwebp -quiet -q 75 -m 6 -resize 1920 0 "$origem/$arquivo" -o "$destino/$id.webp"
  cwebp -quiet -q 70 -m 6 -resize 480 0 "$origem/$arquivo" -o "$destino/mini/$id.webp"
  echo "$id"
done <<'LISTA'
1797612716711.jpg arco-iris
1797597128845.jpg gatinhos
1797597130440.jpg cachorrinhos
1797612993364.jpg bosque
1797612711667.jpg fundo-do-mar
1797612658856.jpg espaco
1797612649860.jpg dinossauros
1797597121848.jpg monster-trucks
1797597124556.jpg obras
1797612719013.jpg trenzinho
1797597135262.jpg corrida
1797612721198.jpg doces
1797612652388.jpg bale
1797612713472.jpg casa-na-arvore
1797612726078.jpg aurora
1797612727273.jpg savana
1797597146582.jpg cidade
1797597119895.jpg borboletas
1797597132583.jpg campo
1797597137107.jpg estradinha
1797597147807.jpg amanhecer
1797597144244.jpg ceu-de-bolinhas
1797612732112.jpg jardim
1797612724307.jpg oficina
1797597139437.jpg janela
1797612730131.jpg neon
1797597150639.jpg ondas-rosa
1797597154219.jpg ondas-azuis
LISTA
