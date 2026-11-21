#!/usr/bin/env bash
# Renderiza um vídeo do plano com áudio normalizado, capa e texto do post.
# Uso: scripts/render.sh 01        (composição V01 → out/01.mp4, out/01-capa.png, out/01-legenda.txt)
set -euo pipefail
cd "$(dirname "$0")/.."
NN="${1:?informe o número do vídeo, ex.: 01}"

npx remotion render src/index.ts "V$NN" "out/$NN-bruto.mp4" --codec=h264 --audio-codec=aac --log=error
# -14 LUFS, pico -1,5 dB (§7). O ffmpeg embutido no Remotion tem loudnorm, mas não select/hstack.
npx remotion ffmpeg -hide_banner -v error -y -i "out/$NN-bruto.mp4" -c:v copy \
  -af "loudnorm=I=-14:TP=-1.5:LRA=11" -ar 48000 -c:a aac -b:a 192k "out/$NN.mp4"
npx remotion still src/index.ts "V$NN" "out/$NN-capa.png" --frame=0 --log=error

python3 - "$NN" <<'EOF'
import re, sys, pathlib
nn = sys.argv[1]
roteiro = next(pathlib.Path('../docs/marketing/videos').glob(f'{nn}-*.md'))
post = re.search(r'\*\*Post:\*\* "(.+?)" (.+)', roteiro.read_text())
pathlib.Path(f'out/{nn}-legenda.txt').write_text(post.group(1) + '\n\n' + post.group(2).replace('`', '') + '\n')
EOF
rm "out/$NN-bruto.mp4"
echo "pronto: out/$NN.mp4"
