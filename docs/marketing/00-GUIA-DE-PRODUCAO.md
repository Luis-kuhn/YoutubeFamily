# Guia de produção — 60 vídeos do SafeYoutube

Este arquivo vale para TODOS os vídeos. Cada roteiro em `videos/NN-*.md` cita
códigos daqui (T1, M3, C2, `<Mascote>`…). Quem for gerar um vídeo lê este guia
inteiro + o roteiro do vídeo, nessa ordem.

**Prompt sugerido para gerar um vídeo:**
> Leia `docs/marketing/00-GUIA-DE-PRODUCAO.md` e `docs/marketing/videos/NN-….md`.
> Implemente esse vídeo como uma composição Remotion em `marketing/`, reutilizando
> os componentes de `marketing/src/kit/` (crie os que faltarem seguindo o guia),
> gere a narração e renderize o MP4 em `marketing/out/NN.mp4`.

---

## 1. O produto, e o que PODE e NÃO PODE ser afirmado

SafeYoutube é um app (Flutter; Android celular/tablet e Fire TV) em que a
criança só enxerga os vídeos do YouTube que o responsável liberou, um por um.

**Pode afirmar (existe no código):**
- A criança só vê vídeos que o adulto colou e o app aprovou. Nada mais aparece.
- O adulto cola links do YouTube — vários de uma vez, separados por `;` ou um por linha. O app confere sozinho se cada vídeo toca.
- Área de pais trancada por PIN. A porta "🔒 Pais" fica visível na tela de perfis; quem tranca é o PIN.
- Perfis por criança ("Quem vai assistir hoje?"), categorias com emoji, e cada perfil enxerga só as categorias liberadas para ele.
- A busca da criança procura só dentro dos vídeos liberados ("Procurar desenhos, músicas...").
- O vídeo é pausado antes da tela final do YouTube: a grade de sugestões não aparece; aparece o cartão do próprio app (🐰 + "A seguir" + título do próximo).
- **A reprodução continua sozinha, mas só dentro da lista:** ao fim de um vídeo, toca o próximo da MESMA prateleira; no fim da prateleira, volta ao primeiro (loop). Nunca diga "acabou o vídeo, acabou" nem "nada vem depois" — o certo é "o próximo vem da sua lista".
- **O app só roda DEITADO (paisagem)** — `lib/main.dart` trava a orientação. Todo celular/tablet que mostra a interface aparece em paisagem; só cenas ilustradas (fora do app) usam celular em pé.
- Tempo de tela por perfil: minutos por dia, faixa de horário, dias da semana. Mensagens reais: "Acabou o tempo de hoje", "Agora não é hora de assistir", "Hoje não é dia de assistir". Minutos extras só com PIN ("PIN para liberar mais tempo"). O tempo só conta com o vídeo rodando — pausa não gasta.
- "Arquivo de texto" (aba Sincronizar; antes "🔁 Levar junto"): exporta o catálogo como texto para colar/mandar (ex.: WhatsApp) e importar em outro aparelho. PIN e histórico não viajam.
- Sem conta, sem cadastro, sem servidor: tudo fica no aparelho.
- Funciona na TV com controle remoto (setas + OK).

**NÃO afirmar (não existe ou não é garantido):**
- "Sem anúncios" — o player é o do YouTube; anúncio pode aparecer.
- Liberar canal ou playlist inteira — hoje é vídeo por vídeo.
- iPhone/iPad, download offline, relatórios, controle remoto pelo celular dos pais.
- "100% seguro", "à prova de tudo", "aprovado por pediatras".
- Qualquer vínculo com YouTube/Google. Nunca usar o logo do YouTube, o play vermelho, nem interface copiada. Diga "vídeos do YouTube" só em texto/voz.
- Estatística sem fonte. Nenhum roteiro usa número inventado; onde há dado (ex.: SBP), o roteiro diz a fonte e ela deve ser conferida antes de publicar.
- Nomes, thumbnails ou trechos de canais reais. Use sempre o catálogo fictício da §11.
- Nunca mostrar rosto de criança real. Crianças aparecem só como avatar/emoji, mãos em stock de banco de imagens licenciado, ou fora de quadro.

**Tom:** amiga que já passou por isso. Nunca culpa a mãe, nunca apavora. O medo
dura no máximo o gancho; o resto do vídeo é alívio e passo a passo.

---

## 2. Stack (todas as bibliotecas existem e são mantidas)

| Para quê | Biblioteca | Observação |
|---|---|---|
| Composição e render | `remotion`, `@remotion/cli` (v4) | React + TypeScript. Grátis para indivíduo/empresa de até 3 pessoas |
| Transições | `@remotion/transitions` | `TransitionSeries`, `slide()`, `fade()`, `wipe()` |
| Fontes | `@remotion/google-fonts` | `Baloo2`, `Nunito`, `NotoColorEmoji` |
| Formas e traços | `@remotion/shapes`, `@remotion/paths` | estrelas, círculos, `evolvePath` para traço se desenhando |
| Ajuste de texto | `@remotion/layout-utils` | `fitText()` para o gancho caber em 2 linhas |
| Movimento orgânico | `@remotion/noise` | flutuar das nuvens e do mascote |
| Áudio | `@remotion/media-utils` | `getAudioDurationInSeconds` para a cena durar a narração |
| Legendas | marcas `WordBoundary` do próprio edge-tts | sem Whisper; já vêm no `narracao.json` |
| Lottie (opcional) | `@remotion/lottie` | confete, check — arquivos de lottiefiles.com (licença Lottie Simple) |
| Narração | `edge-tts` 7.3.1 (Python, grátis; versões antigas levam 403 do serviço) — `marketing/scripts/narrar.py` gera MP3 + tempo de cada palavra | vozes pt-BR abaixo. Alternativa paga: ElevenLabs `eleven_multilingual_v2` |
| Mixagem final | `ffmpeg` | `loudnorm=I=-14:TP=-1.5:LRA=11` |
| Captura de tela real (opcional) | `adb shell screenrecord` / `scrcpy` | só com o emulador; põe em `marketing/public/capturas/` |

Projeto Remotion fica em `marketing/` na raiz do repositório (package.json
próprio, não mistura com o Flutter). **Já existe** — o vídeo 01 é a referência
de implementação; o passo a passo e a lista do que o kit já tem estão em
`marketing/README.md`. Remotion fixado em 4.0.538. Não há ffmpeg no sistema:
use `npx remotion ffmpeg` (tem `loudnorm`, mas não `select`/`hstack`). `marketing/src/kit/` guarda os componentes
da §5; cada vídeo é `marketing/src/videos/VNN.tsx` registrado em `Root.tsx`.

**As telas do app são RECRIADAS em React**, não gravadas — fica nítido em
1080×1920 e não depende de aparelho. Fonte de verdade para copiar layout, textos
e medidas: `lib/kid/*.dart` (cores, mascote, nuvens, card, bottom nav, grade) e
`lib/telas/*.dart` (home, seletor de perfil, área de pais, tempo de tela,
teclado de PIN, troca de catálogo). Texto de interface é sempre o texto real do
código — confira lá antes de escrever.

---

## 3. Formato técnico

- 1080×1920, 30 fps, H.264, AAC 48 kHz. Duração em cada roteiro (15–45 s).
- **Zona segura:** nada importante nos 220 px de cima, nos 420 px de baixo, nem nos 130 px da direita (botões das redes). Texto vive entre y=260 e y=1460.
- Primeiro quadro já tem o gancho legível (serve de capa). Nada de fade-in do preto.
- Corte ou mudança visual a cada 1,5–3 s. Último segundo combina com o primeiro (loop).
- Legenda queimada em TODO vídeo (a maioria assiste sem som).
- Exportar também `NN-capa.png` (quadro 0) e `NN-legenda.txt` (texto do post).

---

## 4. Identidade visual

**Paleta (hex exatos do app, `lib/kid/cores.dart`):**

| Nome | Claro | Forte | Uso |
|---|---|---|---|
| cream | `#FFF7EC` | — | fundo padrão |
| pink | `#FFB4C6` | `#FF8FAE` | destaque, CTA, mascote |
| sky | `#9FE0E8` | `#6FCBD8` | céu, calma, TV |
| sun | `#FFD866` | `#FFC233` | alerta amigável, tempo |
| mint | `#B7EAC0` | `#8EDD9E` | aprovado, "sim" |
| grape | `#D9BCEF` | `#C79BE6` | noite, pais, PIN |
| ink | `#4A4458` | soft `#7A7288` | todo texto (nunca preto puro) |

Cores "do problema" (só nas cenas de susto, nunca no app): cinza `#2B2A33`,
cinza médio `#55535F`, vermelho-alerta `#E5484D`. Elas marcam "lá fora".

**Sombra-adesivo:** `box-shadow: 0 6px 0 rgba(160,140,180,.13)` — sólida, sem
blur. Em fundo escuro use `0 8px 0 rgba(0,0,0,.25)`. É a assinatura visual.

**Formas:** tudo arredondado. Cartões raio 36 px, botões raio 999 (pílula),
telas de aparelho raio 64. Decoração: nuvens, estrelas de 4 pontas
(`@remotion/shapes` `Star` points=4, innerRadius 40%), bolinhas, confete em
retângulos arredondados. Nunca ângulo vivo, nunca gradiente metálico.

**Tipografia:** títulos `Baloo 2` 800 (gancho 110–140 px, entrelinha 0.95);
corpo e legenda `Nunito` 800 (54–64 px); interface recriada `Nunito` 700.
Texto em ink sobre claro; cream sobre escuro. Palavra-chave do gancho em pílula
colorida (fundo sun ou pink, raio 24, padding 8×20, leve rotação −2°).

**Mascote — coelhinho (viewBox 100×100, `lib/kid/mascote.dart`):**
```
orelha esq: elipse cx35 cy18 rx9 ry22 #FFD6E1 ; interior cx35 cy18 rx5 ry16 #FF9FB8
orelha dir: elipse cx63 cy14 rx9 ry22 #FFD6E1 ; interior cx63 cy14 rx5 ry16 #FF9FB8
cabeça:     círculo cx50 cy55 r34 #FFF3F6
olhos:      círculos r4.5 #4A4458 em (38,52) e (62,52); brilho branco r1.3 em (39.5,50.5) e (63.5,50.5)
bochechas:  elipses rx5 ry3.4 #FFC2D1 em (30,63) e (70,63)
focinho:    elipse cx50 cy60 rx4 ry3 #FF8FAE
boca:       path M46 66 Q50 71 54 66, traço #4A4458 2.2, ponta redonda
```
Animação base `bob`: sobe 8 px e gira −2°→2°, ciclo 2,6 s. Expressões (só
mudando olhos/boca): **feliz** (padrão), **piscando** (olhos viram traço 3 px
por 4 quadros), **surpreso** (boca vira círculo r3; orelhas +6°), **sono**
(olhos em arco para baixo), **bravo-fofo** (sobrancelhas: dois traços
inclinados acima dos olhos). Em cream o contorno some: ponha um disco pink
`#FFB4C6` atrás ou contorno ink 2 px.

---

## 5. Componentes do kit (`marketing/src/kit/`)

- `<Fundo cor nuvens?>` — fundo chapado + 3–5 nuvens brancas (3 círculos fundidos, opacidade .7) derivando com `@remotion/noise`, 12–20 px/s.
- `<Mascote tamanho expressao fala?>` — SVG da §4; `fala` abre balão branco raio 36 com rabicho.
- `<Celular deitado?>` — deitado (padrão para telas do app): moldura 880×420; em pé (só cenas ilustradas): 620×1280; raio 64, borda ink 10 px, sombra-adesivo 12 px; conteúdo é filho. `<Tablet>` 900×640 paisagem. `<TV>` 940×540, borda ink 14, pé trapezoidal, com `<ControleRemoto>` (pílula ink 120×360, anel de setas e OK no centro) que pisca a tecla apertada.
- `<TelaPerfis>` — "Quem vai assistir hoje?", avatares redondos (cor pastel + emoji) e a porta "🔒 Pais".
- `<TelaHome perfil>` — "Oi, {nome}! 🌈", "O que vamos assistir hoje?", busca, prateleiras por categoria, bottom nav.
- `<CardDeVideo titulo emoji cor>` — 16:9, raio 28, fundo pastel com emoji gigante (thumbnail fictícia), título Nunito 800, sombra-adesivo.
- `<TelaPais>` — campo "Cole links do YouTube — pode ser vários de uma vez", listas Liberados / Parados / Recusados, progresso "Verificando 2 de 5…".
- `<TecladoPIN>` — grade 3×4 de teclas redondas grape, quatro bolinhas no topo que preenchem.
- `<TelaTempo>` — "Tempo de tela", "Por dia", "Começa"/"Termina", dias da semana em pílulas.
- `<TelaBloqueio motivo>` — mascote sono + mensagem real + botão "Mais tempo".
- `<PlayerSeguro>` — retângulo 16:9 com vídeo fictício (animação simples de formas), barra de progresso pink, e `<CartaoDeFim>` como no código (`_cardDeFim` em `lib/player/safe_player.dart`): fundo escuro, 🐰, "A seguir" (branco 70%), título do próximo vídeo em branco 700, três pontos pulsando em pinkDeep; em seguida o próximo vídeo começa.
- `<FeedLaFora>` — caricatura GENÉRICA de site de vídeo: fundo `#2B2A33`, player cinza, coluna de 6 miniaturas cinza com títulos em CAIXA ALTA e "!!!", botão de play cinza. Nenhum elemento de marca.
- `<Gancho texto destaque>` — título Baloo 2 com `fitText`, entra com spring por palavra (stagger 3 quadros).
- `<Legenda>` — palavra-a-palavra, Nunito 800 58 px, cream com contorno ink 10 px (`paint-order: stroke`), palavra ativa em sun; centro em y=1380.
- `<Selo texto cor>` — adesivo redondo girado 8°, borda branca 8 px.
- `<Dedo>` — círculo branco 70 px opacidade .85 com anel; mostra o toque (escala 1→.8→1 em 8 quadros + onda).
- `<Cronometro>`, `<Check>`, `<Xis>`, `<Confete>` — utilitários.
- `<CTA variante>` — §9.

**Movimento:** entradas `spring({damping: 12, stiffness: 180})` (leve
overshoot); saídas 6 quadros com `Easing.in(Easing.cubic)`. Cenas trocam com
`slide({direction:'from-right'})` de 10 quadros ou corte seco na batida. Itens
de lista entram com stagger de 4 quadros. Zoom lento de 100→104% em toda cena
parada com mais de 2 s.

---

## 6. Templates de vídeo

- **T1 — Demonstração no aparelho:** `<Fundo>` + `<Celular>` (ou TV) central, `<Dedo>` operando, rótulos apontando.
- **T2 — Coelho apresentador:** mascote grande (520 px) no terço de baixo falando, quadros/cartões aparecem em cima.
- **T3 — Texto cinético:** só tipografia e formas; uma ideia por tela.
- **T4 — Tela dividida:** metade de cima "lá fora" (`<FeedLaFora>`, cores do problema), metade de baixo "aqui" (app, pastel). Divisória ondulada branca 12 px.
- **T5 — Lista numerada:** número gigante (Baloo 2 360 px, cor pastel forte) + item; barra de progresso de bolinhas no topo.
- **T6 — POV / conversa:** balões de chat, notificações ou legenda "POV:" sobre cena ilustrada simples (cozinha, sofá, carro em formas chapadas).
- **T7 — B-roll com sobreposição:** vídeo de banco (Pexels/Pixabay/Mixkit, licença livre; sem rosto de criança) escurecido 35% + texto e mascote por cima. Sempre com alternativa ilustrada caso não ache o clipe.

---

## 7. Áudio

**Vozes (`edge-tts`):**
- **V1 Mãe/narradora:** `pt-BR-FranciscaNeural`, `--rate=+8%`. Tom de amiga.
- **V2 Coelho:** `pt-BR-ThalitaMultilingualNeural`, `--rate=+12% --pitch=+25Hz`. Frases curtas, animado.
- **V3 Pai/voz alternativa:** `pt-BR-AntonioNeural`, `--rate=+6%`.

Gerar um MP3 por cena (`scripts/narrar.py`; nomes próprios em grafia fonética + `trocas` para a legenda, ex.: "Seif Iutúbi" → "SafeYoutube"); a duração da cena = duração do áudio + 6 quadros.
Narração a 0 dB relativo, música 14 dB abaixo com "ducking" durante a fala.

**Trilhas — escolher faixa de uso livre (Biblioteca de Áudio do YouTube,
Pixabay Music, Uppbeat, Mixkit) pelo perfil abaixo; conferir a licença e
guardar o comprovante. Ao postar, pode-se trocar por um áudio em alta da
própria rede, mantendo o BPM parecido para os cortes continuarem na batida.**

| Código | Clima | BPM | Instrumentos | Termos de busca |
|---|---|---|---|---|
| M1 | alegre, brincalhão | 110–120 | ukulele, palmas, glockenspiel, assobio | "happy ukulele", "playful kids" |
| M2 | aconchego | 78–86 | lo-fi, piano elétrico, vinil | "lofi cozy", "chill study" |
| M3 | suspense de comédia | 88–96 | pizzicato, fagote, tique-taque | "sneaky pizzicato", "quirky suspense" |
| M4 | energia, virada | 122–128 | pop com palmas, baixo sintetizado | "upbeat pop claps", "feel good" |
| M5 | emotivo | 66–74 | piano solo, cordas suaves | "soft emotional piano", "tender" |
| M6 | ninar | 60–70 | caixinha de música, celesta | "music box lullaby" |
| M0 | sem música | — | só efeitos (formato ASMR) | — |

**Efeitos (Pixabay Sound Effects / Mixkit / Freesound CC0):** `pop` (item
entra), `whoosh` (troca de cena), `tap` (toque na tela), `ding` (aprovado),
`trava` (cadeado fechando), `erro-suave` (bloop grave, nunca buzina),
`tique` (relógio), `disco-arranhando` (quebra de expectativa), `plim-estrela`,
`teclado` (digitando), `tv-liga`. Volume −10 dB.

---

## 8. Legendas e texto do post

`<Legenda>` segue a narração palavra a palavra. Texto de tela ("TELA:") é
elemento gráfico separado e pode coexistir com a legenda, nunca um sobre o
outro. Cada roteiro traz o texto do post e as hashtags. Hashtags fixas da
marca: `#safeyoutube #maternidadereal #temposdetela`.

---

## 9. Encerramentos (CTA)

`{{LINK}}` = onde baixar. **Ainda não definido** — até lá, usar "link na bio".

- **C1 — Cartão do coelho (2,5 s):** fundo pink, `<Mascote>` 360 px no centro com `bob`, acima "SafeYoutube" (Baloo 2 120 px, ink), abaixo pílula branca "Você escolhe. Eles assistem." e, menor, "Baixe grátis · link na bio". Som `plim-estrela`.
- **C2 — Fala do coelho (2 s):** continua a cena; coelho entra pelo canto inferior esquerdo com balão "Monta a lista do seu pequeno → link na bio".
- **C3 — Pergunta para comentar (2,5 s):** fundo sun, pergunta em Baloo 2 + seta para baixo pulando + "comenta aqui 👇"; faixa inferior "SafeYoutube · link na bio".

(Confirme se o app é grátis antes de usar "Baixe grátis"; se não for, trocar por "Baixe agora".)

---

## 10. Estrutura de todo roteiro

Gancho (0–2 s) → problema ou promessa (até 5 s) → passo a passo/valor →
virada para o app → CTA. O gancho aparece escrito E falado.

---

## 11. Elenco e catálogo fictícios (usar sempre os mesmos)

- **Carol**, mãe, narradora (V1). Nunca aparece o rosto: mãos, silhueta chapada ou só a voz.
- **Nina, 4 anos** — avatar pink com 🦄. **Téo, 7 anos** — avatar sky com 🦖. **Bebê Lia, 2** — avatar sun com 🐥 (só nos vídeos de idade).
- **Vó Lúcia** — avatar grape com 🌷 (vídeos da avó).
- **Coelho** — mascote, sem nome próprio; refere-se a si como "o coelho".

Os emojis dos avatares são atalho visual das cenas ilustradas. DENTRO da interface recriada do app, o avatar do perfil segue o código real (`lib/telas/seletor_de_perfil.dart` e `perfis.dart`: nome + cor do tema), sem inventar campo de emoji.

**Rótulos reais de botões** (conferidos no código): área de pais — abas Controle · Vídeos · Crianças · Este aparelho · Sincronizar · Ajustes, e Sair, com Sincronizar no alto de todas; em Controle — Pausar · Parear um tablet; em Vídeos — Adicionar · Colar · Categorias, e as listas Para aprovar (com Aprovar todos) · Liberados · Canais · Playlists; em Crianças — Histórico · Tempo de tela · Apps embaixo de cada criança, e Adicionar ou remover crianças; em Este aparelho — Usar como tela inicial · Ligar a trava · Ligar o atalho (Trava rápida: segurar o cadeado dos Pais por 1 segundo) · Limitar o volume; em Sincronizar — Atualizar agora · Conectar ao Google · Enviar · Receber; em Ajustes — as bandeirinhas de Língua · Trocar a senha · Ver o passo a passo; em cada vídeo liberado — Categorias · Bloquear; parados — Verificar de novo; Arquivo de texto — Enviar · Receber · Conferir · Importar; bloqueio de tempo — Voltar · Mais tempo (vale 15 min, pede PIN).

**Categorias:** 🎵 Músicas · 🌙 Hora de dormir · 🦁 Bichos · 🔬 Ciência · ✏️ Desenhar · 🌎 Inglês · 🧘 Calma.

**Vídeos (títulos inventados, thumbnail = cor pastel + emoji):**
"A Dança do Sapinho" 🐸 mint · "Canção das Cores" 🌈 pink · "Boa Noite, Lua" 🌙 grape ·
"Por Que o Céu é Azul?" ☁️ sky · "Como Desenhar um Gato" 🐱 sun · "Os Bichos da Fazenda" 🐮 mint ·
"Hello, Colors!" 🎨 sky · "Respira Comigo" 🫧 grape · "O Trem dos Números" 🚂 sun · "Dinossauros de Verdade" 🦖 mint.

**Títulos "lá fora" (para o `<FeedLaFora>`, sempre genéricos e em cinza):**
"ABRINDO 100 OVOS SURPRESA!!!", "DESAFIO PROIBIDO 😱", "NÃO ASSISTA À NOITE",
"PEGADINHA NO IRMÃO", "COMPREI TUDO DA LOJA".

---

## 12. Conferência antes de entregar cada vídeo

1. Nenhuma afirmação fora da lista "Pode afirmar". 2. Sem marca, logo ou canal real.
3. Gancho legível no quadro 0. 4. Nada fora da zona segura. 5. Legenda sincronizada.
6. Texto de interface igual ao do código. 7. Áudio em −14 LUFS. 8. Termina em CTA e fecha o loop.
