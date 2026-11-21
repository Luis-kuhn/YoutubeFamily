# Vídeos de marketing (Remotion)

Roteiros e guia: `../docs/marketing/` — leia `00-GUIA-DE-PRODUCAO.md` antes de criar um vídeo.

## Montar o ambiente (uma vez)

```bash
npm install
python3 -m venv .venv && .venv/bin/pip install -r scripts/requirements.txt
python3 scripts/sintetizar_audio.py      # efeitos e trilhas PROVISÓRIAS em public/
```

## Fazer um vídeo NN

1. Escreva as falas em `scripts/falas/vNN.json` (`id`, `voz` V1/V2/V3, `texto`; nomes próprios em grafia fonética + `trocas` para a legenda).
2. `.venv/bin/python scripts/narrar.py scripts/falas/vNN.json public/vNN` — gera um MP3 por fala e `narracao.json` com o tempo de cada palavra.
3. Crie `src/videos/VNN.tsx` (veja `V01.tsx`: cada cena dura o tamanho da sua fala; ações sincronizam com `quando(trecho, 'palavra')`) e registre em `src/Root.tsx`.
4. Veja no navegador: `npm run studio`.
5. `scripts/render.sh NN` → `out/NN.mp4`, `out/NN-capa.png`, `out/NN-legenda.txt`.

## O que já existe em `src/kit/`

`cores` · `fontes` · `movimento` (entrada, saída, zoomLento) · `narracao` (quadrosDaFala, quando) ·
`Fundo` + `Nuvem` · `Mascote` (feliz, surpreso, sono, bravo; bob e piscada) · `Celular` (deitado por padrão) ·
`catalogo` (vídeos fictícios + títulos "lá fora") · `CardDeVideo` + `FichaDomino` · `TelaHome` + `centroDoCard` ·
`PlayerSeguro` + `CartaoDeFim` · `Texto` (Gancho, Pilula, Legenda) · `Dedo` · `CTA` (C1).

Ainda faltam (crie seguindo a §5 do guia quando um roteiro pedir): `Tablet`, `TV`, `ControleRemoto`,
`TelaPerfis`, `TelaPais`, `TecladoPIN`, `TelaTempo`, `TelaBloqueio`, `FeedLaFora`, `Selo`, `Cronometro`,
`Check`, `Xis`, `Confete`, CTAs C2 e C3.

## Antes de publicar

- As trilhas em `public/musica/` são sintetizadas e servem só de rascunho: troque por faixas licenciadas do mesmo perfil (§7).
- Ouça a pronúncia de "SafeYoutube" na narração (a voz lê "Seif Iutúbi").
