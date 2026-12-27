# Troca de catálogo — exportar e importar um arquivo `.txt`

Plano de projeto, e o que existe hoje. **Implementado**: formato, validador,
partes, resumo, exportador, importador, pasta de arquivo e a tela (rota
"Arquivo de texto" na aba Sincronizar da área de pais; antes de 18/12/2026
se chamava "🔁 Levar junto"), com 80 testes (12 de formato, 25 de entrada
hostil, 11 de partes, 4 de resumo, 11 de ponta a ponta, 9 de arquivo em disco,
8 de tela/foco na TV). Os dois caminhos — copiar-e-colar e arquivo com
`adb push`/`pull` — foram verificados no emulador (Android 16) em 2026-10-05.
**Falta**: medir no Fire Stick o limite da ponte do QR por colagem (§2.3) e
confirmar a pasta de arquivo na Fire OS.

**O que resolve.** Levar o catálogo já montado num aparelho para outro —
tablet → celular, celular → Fire Stick, seu aparelho → o da avó — sem servidor,
sem conta, sem rede. Um arquivo de texto puro que dá para colar num campo,
mandar no WhatsApp ou empurrar por `adb push`.

**O que já olha para o futuro.** Cada linha do arquivo é UMA linha de tabela,
com `atualizadoEm`/`deletadoEm` junto. Quando existir nuvem (§14), o mesmo
formato vira o corpo do `push`/`pull` e o mesmo validador vira a barreira de
entrada do servidor. Não é um formato descartável.

---

## 1. O que viaja e o que não viaja

| Tabela | Viaja? | Por quê |
|---|---|---|
| `perfis_de_crianca` | ✅ | é a "lista de usuários" que o pai montou |
| `colecoes`, `itens_da_colecao` | ✅ | as categorias e o que tem dentro |
| `acessos_do_perfil` | ✅ | quais categorias cada criança enxerga |
| `regras_de_tempo` | ✅ | os horários e o limite diário |
| `fontes`, `videos_da_fonte` | ✅ | canais/playlists cadastrados e a ordem |
| `videos` | ✅ | o catálogo de metadados |
| `videos_da_familia` | ✅ | **a permissão** — aprovado/pendente/bloqueado |
| `familias` | ⚠️ só no cabeçalho | ver §4.1 |
| `responsaveis` | ❌ **nunca** | tem `senhaHash` e e-mail |
| `configuracao_local` | ❌ **nunca** | é o `pinHash`+`pinSalt` da área de pais |
| `eventos_de_reproducao` | ❌ | histórico é local ao aparelho (§3) |
| `extras_de_tempo` | ❌ | "hoje a mãe liberou +15min na TV da sala" não é acordo da família |
| `registros_de_sync` | ❌ | diário técnico de um aparelho |

As três primeiras exclusões são de segurança; as três últimas são a mesma
decisão que a §3 já tomou. Um arquivo que carregasse `configuracao_local`
seria um arquivo capaz de **trocar o PIN da área de pais de quem o importa** —
por isso o exportador nem sabe serializar essas colunas, e o importador
**rejeita a linha** em vez de ignorá-la em silêncio (linha que tenta escrever
onde não pode é sinal de arquivo hostil, não de arquivo velho).

O que o usuário precisa saber, dito na tela: *histórico, tempo já gasto hoje e
o PIN não vão junto. Cada aparelho tem o seu.*

---

## 2. O formato: um JSON por linha (JSONL)

Texto puro, uma linha por registro, cada linha um objeto JSON completo —
**JSON Lines**, sem nada em volta. Nenhum comentário, nenhum preâmbulo,
nenhuma extensão nossa: é o dialeto que `jq`, `pandas.read_json(lines=True)`,
o carregador do BigQuery e o `COPY … FORMAT json` do Postgres já leem sem
adaptador. Foi por isso que a versão anterior deste plano, que abria com um
cabeçalho comentado em `#`, foi descartada: comentário não é JSON, e bastava
ele para nenhuma dessas ferramentas aceitar o arquivo.

```
{"formato":"safeyoutube/1","esquema":3,"gerado":"2026-09-06T17:03:11Z","origem":"tablet da sala","registros":128,"soma":"sha256:9f2c1ab4…"}
{"t":"video","youtubeId":"dQw4w9WgXcQ","titulo":"Galinha Pintadinha","duracaoSeg":212,"canalId":"UCxxxx","canalTitulo":"Galinha Pintadinha","publicadoEm":"2019-04-02T00:00:00Z","aptidao":"ok","atualizadoEm":"2026-09-05T12:00:00Z"}
{"t":"permissao","youtubeId":"dQw4w9WgXcQ","estado":"aprovado","aprovadoEm":"2026-09-05T12:00:00Z","atualizadoEm":"2026-09-05T12:00:00Z"}
{"t":"perfil","id":"3f2b…","nome":"Manu","avatar":"coelho","corTema":"#FFB300","ativo":true,"atualizadoEm":"2026-09-01T10:00:00Z"}
{"t":"regraDeTempo","id":"8a1c…","perfilId":"3f2b…","minutosPorDia":60,"horaInicio":7,"horaFim":19,"diasSemana":[0,1,2,3,4,5,6],"atualizadoEm":"2026-09-01T10:00:00Z"}
{"t":"colecao","id":"c17d…","nome":"Musiquinhas","icone":"nota","ordem":0,"atualizadoEm":"2026-09-02T09:00:00Z"}
{"t":"itemDaColecao","colecaoId":"c17d…","youtubeId":"dQw4w9WgXcQ","ordem":0,"atualizadoEm":"2026-09-02T09:00:00Z"}
{"t":"acessoDoPerfil","perfilId":"3f2b…","colecaoId":"c17d…","atualizadoEm":"2026-09-02T09:00:00Z"}
```

**A primeira linha é o cabeçalho** — o único objeto sem `t`. `esquema` é o
`schemaVersion` do Drift que gerou o arquivo; importar arquivo de esquema
MAIOR que o do aparelho é recusado com texto claro ("atualize o app").
`registros` e `soma` existem porque colagem trunca: sem eles, meio catálogo
entra achando que entrou inteiro.

**As chaves são os nomes dos campos do Drift**, em camelCase. A linha é
literalmente a linha da tabela — é isso que faz o arquivo ser "compatível com
o banco" sem camada de tradução, hoje no `.txt` e amanhã no corpo do `push`.

| `t` | Tabela | Campos |
|---|---|---|
| `video` | `videos` | youtubeId, titulo, thumbUrl, duracaoSeg, canalId, canalTitulo, publicadoEm, aptidao, motivoInapto |
| `permissao` | `videos_da_familia` | youtubeId, estado, origemFonteId, aprovadoEm |
| `fonte` | `fontes` | id, tipo, youtubeId, urlOriginal, titulo, thumbUrl, autoAprovar, ativo |
| `videoDaFonte` | `videos_da_fonte` | fonteId, youtubeId, posicao |
| `perfil` | `perfis_de_crianca` | id, nome, avatar, corTema, ativo |
| `colecao` | `colecoes` | id, nome, icone, ordem |
| `itemDaColecao` | `itens_da_colecao` | colecaoId, youtubeId, ordem |
| `acessoDoPerfil` | `acessos_do_perfil` | perfilId, colecaoId |
| `regraDeTempo` | `regras_de_tempo` | id, perfilId, minutosPorDia, horaInicio, horaFim, diasSemana, videosPorSessao |

Toda linha carrega ainda **`atualizadoEm` e `deletadoEm`**, as duas colunas de
`ColunasDeCatalogo`. É isso que torna cada linha autossuficiente para a
mesclagem — e é exatamente o que o `pull` da nuvem vai precisar mandar.

**Convenções:**

- Campo ausente = `NULL`. Não se escreve `null` explícito: encurta o arquivo
  e "ausente" e "nulo" passam a ser a mesma coisa, sem terceiro caso.
- `diasSemana` é um **array de inteiros de verdade** (`[0,1,2,3]`). A coluna é
  CSV porque SQLite não tem tipo array; o arquivo não precisa herdar a
  limitação, e o importador re-serializa para CSV ao gravar.
- Datas em ISO-8601 UTC com `Z`. Booleanos são `true`/`false` de JSON.
- `thumbUrl` só é escrita quando **não** for a canônica derivável do
  `youtubeId` — o que é o caso quase sempre. Corta o campo mais longo do
  arquivo sem perder informação.

**Compatibilidade para frente:** chave desconhecida é ignorada (app mais novo
exportou um campo que este ainda não conhece); `t` desconhecido **recusa a
linha com aviso no relatório**, não em silêncio; campo obrigatório faltando
recusa a linha. Não existe regra de contagem de campos — o nome resolve.

### 2.1 Por que JSONL e não um documento JSON único

Um `{"videos":[…],"perfis":[…]}` é mais bonito e é o que uma API devolveria,
mas quebra inteiro num único caractere errado e não tem número de linha para
pôr no relatório. Com uma linha por registro: colagem cortada recusa só a
última linha, cada recusa tem endereço ("linha 44"), o parser é um `for` sobre
linhas em vez de uma árvore inteira na memória de um Fire Stick 32-bit, e cada
linha já é o registro individual que o `push` da nuvem manda.

O preço é ~60 KB para um catálogo de 300 vídeos, contra ~25 KB de um formato
posicional. É irrelevante: o arquivo trafega como arquivo, e onde ele é colado
de verdade (celular, tablet) o clipboard não se importa.

### 2.2 Por que não XML

XML é tão universal quanto, e o projeto até já depende de `package:xml` para o
RSS. Perde aqui em três pontos:

1. **Superfície de ataque.** O padrão inclui DTD e expansão de entidades — a
   família do XXE e do *billion laughs*. É funcionalidade que você precisa
   **saber** desligar, num arquivo que chega por WhatsApp e pendrive editado
   por qualquer um. JSON não tem equivalente por construção: o pior que uma
   linha faz é não parsear.
2. **Recuperação.** Documento único quebra inteiro num caractere errado e não
   dá número de linha para o relatório. É o mesmo motivo da §2.1.
3. **Destino.** `jsonDecode` já vem na linguagem, e a nuvem vai falar JSON de
   qualquer jeito — com XML sobraria uma conversão no meio do caminho para
   sempre. Além de ser o mais verboso dos três.

### 2.3 Colagem em partes

O Fire Stick resolve a digitação abrindo um QR quando o campo de texto ganha
foco: o pai lê pelo celular e escreve de lá, e o texto cai no campo. É o
caminho principal de importação na TV — não exige `adb`, então serve para a
casa da avó.

O que ele **não** aguenta é um catálogo inteiro numa tacada: são dezenas de
milhares de caracteres atravessando uma ponte de texto com limite que não
controlamos, e um corte no meio é justamente o que o formato não pode não
perceber.

Então a exportação sai **em partes numeradas**, e cada parte é colada
separadamente:

```
{"formato":"safeyoutube/1","esquema":3,"lote":"7c3e…","parte":1,"de":4,"gerado":"…","registros":128,"soma":"sha256:9f2c…","somaDaParte":"sha256:41ab…"}
{"t":"video",…}
```

- **O corte é sempre em quebra de linha.** Nunca no meio de um objeto: cada
  parte continua sendo JSONL válido, e uma parte que chegou torta pode ser
  recolada sozinha, sem refazer o resto.
- **`lote`** é o mesmo nas quatro partes. Impede misturar a parte 2 de uma
  exportação de ontem com a parte 3 de hoje — que é o erro silencioso mais
  provável de todos.
- **`somaDaParte`** confere aquela colagem; **`soma`** e **`registros`**
  conferem o todo, depois que as quatro chegaram.
- A tela acumula e mostra o que falta: *"partes 1, 2 e 4 recebidas — falta a
  3"*. Nada é gravado antes de o conjunto fechar, e ordem de chegada não
  importa.
- Tamanho da parte: começar em ~4 000 caracteres e **medir no aparelho antes
  de fixar** — é um limite prático da ponte do Fire OS, não uma constante que
  dá para deduzir. Catálogo pequeno sai em parte única, e aí a tela não fala
  em partes nenhuma.

Vale saber: esse texto passa pela ponte de digitação da Amazon. Vão nele os
nomes dos perfis e o catálogo — nunca PIN nem senha, que a §1 já mantém fora
do arquivo por outro motivo. Quem quiser evitar a ponte tem o `adb push`.

## 3. A referência de vídeo é o `youtubeId`, não o `id` interno

Este é o ponto que quebra a implementação ingênua.

`Videos.id` é UUID gerado no aparelho; `Videos.youtubeId` é `unique`. O mesmo
vídeo em dois aparelhos tem **dois UUIDs diferentes e o mesmo youtubeId**.
Exportar o UUID faria o import estourar o `unique` (ou, pior, criar uma
segunda linha do mesmo vídeo e deixar a permissão pendurada na errada).

Então: `video`, `permissao`, `itemDaColecao` e `videoDaFonte` referenciam
vídeo por `youtubeId`, e o
importador monta um mapa `youtubeId → id local` (o existente, ou um UUID novo)
antes de escrever qualquer coisa, remapeando todas as referências.

Perfis, coleções, fontes e regras mantêm o `id` do arquivo: já são UUID, já são
globalmente únicos por construção — é justamente para isso que
`ChavePrimariaDeTexto` existe.

---

## 4. Como a mesclagem decide

Nunca "substituir tudo". Importar é **mesclar**, sempre, e nunca apaga nada que
o arquivo não cite.

**Regra base: last-write-wins por `atualizadoEm`.** Linha do arquivo com
`atualizadoEm` mais novo que o local vence. Empate ou ausência → o local fica.

Quatro exceções, todas com motivo:

1. **`permissao` — bloqueio vence empate.** Se o arquivo diz `aprovado` e o local diz
   `bloqueado` com o mesmo carimbo, fica `bloqueado`. Empate não pode
   desbloquear: das duas decisões possíveis, só uma é a segura.
2. **`video.aptidao` — passa por `Importador.aptidaoResultante`.** Escrever
   direto apagaria um `ok` medido pelo pré-voo neste aparelho e devolveria
   vídeo bom para a fila. Falha definitiva (`semEmbed`/`indisponivel`) sempre
   vence, como já vence hoje.
3. **`regraDeTempo` — `perfilId` é `unique`.** Mesmo cuidado de `definirRegraDeTempo`:
   procurar pela linha do perfil ignorando `deletadoEm` e **ressuscitar**, não
   inserir (linha apagada logicamente ainda ocupa o `unique`).
4. **`itemDaColecao`/`acessoDoPerfil`/`videoDaFonte` — chave composta.** `insertOnConflictUpdate` com
   `deletadoEm: null`, o mesmo padrão de `porNaColecao`.

**Tombstone viaja.** `deletadoEm` preenchido aplica exclusão lógica no destino.
É o motivo de a coluna existir: o vídeo que você bloqueou aqui precisa sumir da
TV da avó também.

**Idempotência.** Importar o mesmo arquivo duas vezes não pode duplicar nada
nem mexer em nada na segunda vez. Vira teste.

### 4.1 A família

O arquivo **não cria família**. Toda linha importada é pendurada na família
local (`FamiliaLocal.id`, hoje fixo em `familia-local`). O cabeçalho pode
trazer `familia=` só como informação.

Motivo: hoje todo aparelho usa o mesmo id fixo, então importar por id
funcionaria por acidente; amanhã, com nuvem, `familiaId` vem da conta e um
arquivo capaz de escolher a família seria um arquivo capaz de **injetar
conteúdo no catálogo de outra família**. A regra "entra sempre na minha
família" está certa nos dois mundos.

---

## 5. O arquivo é dado hostil

O arquivo chega por WhatsApp, pendrive, `adb push` — pode ter sido editado por
qualquer um, inclusive por uma criança curiosa. **Nada dele toca o banco antes
de passar inteiro pelo validador**, que é Dart puro e testável linha a linha.

**Ordem das barreiras:**

1. **Arquivo.** Teto de tamanho (1 MiB) e de linhas (20 000) — o Fire Stick é
   32-bit e o parser não pode ser o que derruba o app. Cabeçalho bem formado,
   versão conhecida, `esquema` ≤ o local, `registros` e `soma` conferem.
2. **Partes.** `lote` igual em todas, `parte` dentro de `1…de`, sem repetida,
   sem buraco, `somaDaParte` conferida na hora da colagem. Só depois de o
   conjunto fechar é que `registros` e `soma` do todo são conferidos e a
   validação de conteúdo começa.
3. **Campo a campo**, com regra por tipo:
   - `youtubeId`: `^[A-Za-z0-9_-]{11}$`. Canal: `^UC[A-Za-z0-9_-]{22}$`.
   - URLs: só `https`, e host na mesma allowlist do resto do app —
     `*.ytimg.com` inclusive (o RSS espalha as thumbs por `i1`…`i4`). Thumb com
     host fora da lista **não descarta o vídeo**: é trocada pela thumb canônica
     derivada do `youtubeId`. Um `thumbUrl` arbitrário é a home da criança
     buscando imagem num servidor de estranho.
   - Enums: só os `.name` exatos de `Aptidao`, `EstadoDoVideo`, `TipoDeFonte`.
     Valor desconhecido **recusa a linha** — não cai num padrão.
   - Inteiros com faixa: `duracaoSeg` 0…86400, `minutosPorDia` 0…1440,
     `videosPorSessao` 1…100, horas
     0…23, `ordem`/`posicao` 0…100000.
   - `diasSemana`: parseado para um conjunto de 0…6 e **re-serializado**.
     Nunca gravado como veio: é CSV que outro código dá `split`.
   - Textos: teto de tamanho (nome 80, título 200, motivo 500) e caracteres de
     controle removidos.
   - Ids: `^[A-Za-z0-9_-]{1,64}$`.
   - **Datas: recusar antes de 2020 e mais de 24h no futuro.** Sem isto, uma
     linha com `atualizadoEm=2999-01-01` ganha TODA mesclagem futura, para
     sempre — o jeito silencioso de fixar um vídeo aprovado que ninguém
     consegue mais bloquear.
4. **Referências.** Todo `perfilId`/`colecaoId`/`fonteId` citado tem que
   existir no arquivo ou já no banco. Senão a linha é recusada — órfão calado
   é bug que aparece semanas depois.
5. **Os riscos que o JSON traz junto.** O parser é da linguagem, mas a
   confiança nos valores não é:
   - **Tipo é conferido, nunca convertido.** `"minutosPorDia": "60"` (string)
     é recusa, não `int.parse`. Idem `true` onde se espera texto, array onde
     se espera escalar. Nada de `as int` solto — cast que estoura vira crash,
     e cast que passa por acaso vira lixo no banco.
   - **Chave repetida.** `{"estado":"aprovado","estado":"bloqueado"}`: o
     `dart:convert` fica com a última, em silêncio. O valor final ainda passa
     pela allowlist de enum, então não vira nada além de uma das duas opções
     válidas — mas o relatório avisa.
   - **Profundidade e tamanho.** Teto por linha (16 KB) e recusa de objeto
     aninhado onde se espera escalar. Objeto de 10 000 níveis é o jeito
     clássico de derrubar um parser recursivo.
   - **Números.** Só inteiro dentro da faixa; `1e309`, `NaN` e fracionário em
     campo inteiro são recusa.
   - **`jsonDecode` que estoura recusa AQUELA linha**, não o arquivo.
6. **Tabela permitida.** `t` fora da tabela da §2 é recusado, e
   qualquer tentativa de escrever em `configuracao_local`/`responsaveis` é
   recusada com destaque no relatório.
7. **Escrita.** Tudo dentro de UM `banco.transaction`. Nenhum SQL montado por
   concatenação — só Companions e variáveis, como o resto do `Banco` já faz.
8. **Confirmação humana.** O validador roda ANTES de escrever e a tela mostra
   o relatório: *"126 linhas prontas, 2 recusadas: linha 44 — thumb de host
   desconhecido; linha 91 — estado inválido. Importar as 126?"*. Nada entra sem
   o pai dizer sim, e nada é recusado em silêncio (mesmo princípio do "Não foi
   possível adicionar", §13.4).
9. **O que o arquivo diz de si mesmo não é dado.** `origem` é texto livre de
   quem exportou e pode mentir. `registros` e `soma` são CONFERIDOS, não
   acreditados. E a tela de confirmação mostra um resumo **recalculado do que
   foi realmente lido e vai ser gravado** — nunca o que o arquivo afirma ter.
   O que o pai confirma é o que entra.
10. **Atrás do PIN.** Exportar e importar ficam dentro da área de pais
   (`PortaComPin`). O arquivo exportado lista tudo que a criança assiste e os
   nomes dos perfis — não é tela de criança.

**Teste que precisa existir:** exportar um banco COM PIN definido e afirmar que
o texto de saída não contém o hash nem o salt.

---

## 6. Os arquivos

```
lib/troca/formato.dart      nomes de linha, cabeçalho, soma, encode/decode JSONL (Dart puro)
lib/troca/partes.dart       cortar em partes numeradas e remontar as coladas (Dart puro)
lib/troca/validador.dart    linha → registro validado | motivo da recusa (Dart puro)
lib/troca/resumo.dart       registros → resumo em português (só para as telas)
lib/troca/exportador.dart   banco → texto
lib/troca/importador_de_catalogo.dart   texto validado → banco, numa transação
lib/troca/pasta_de_troca.dart           salvar / listar / ler o .txt na pasta do app
lib/telas/troca_de_catalogo.dart        tela na área de pais: exportar / importar
```

`resumo.dart` é o mesmo código na tela de exportação e na confirmação da
importação — o que o pai lê antes de mandar é exatamente o que o outro
aparelho mostra antes de gravar. **A legibilidade mora aqui, não no arquivo**:
o `.txt` é para máquina, e é a tela que traduz para gente. Na importação o
resumo sai dos registros JÁ VALIDADOS, nunca do que o arquivo diz de si.

Nome `ImportadorDeCatalogo` de propósito: `lib/ingestao/importador.dart` já é o
importador de LINKS e os dois vão conviver.

**Testes:**
`test/formato_de_troca_test.dart` — ida-e-volta, título com aspas/emoji/quebra
de linha, soma detectando truncamento, linha ilegível não derruba o arquivo, saída
aceita por um leitor de JSONL genérico.
`test/resumo_de_troca_test.dart` — perfil sem regra vira "sem limite de tempo";
o resumo sai dos registros validados, não do que o cabeçalho afirma.
`test/partes_test.dart` — corte só em quebra de linha, parte fora de ordem,
parte de outro lote, parte faltando, parte repetida.
`test/validador_de_troca_test.dart` — as linhas hostis da §5, uma a uma.
`test/importacao_de_catalogo_test.dart` — LWW, tombstone, bloqueio vence
empate, dedupe por `youtubeId` com UUIDs diferentes, importar duas vezes não
muda nada.
`test/pasta_de_troca_test.dart` — nome com a data, ida e volta byte a byte,
lista só de `.txt` e sem seguir link, arquivo grande demais recusado sem ser
lido, binário recusado, arquivo salvo pelo Bloco de Notas (BOM + CRLF) aceito.
`test/troca_de_catalogo_tela_test.dart` — o controle alcança Copiar, Conferir,
Salvar arquivo e o arquivo da lista; abrir um arquivo no meio de uma colagem
em partes não estraga as partes.

Todos existem. A tela entra pela área de pais, aba **Sincronizar**, cartão
**Arquivo de texto (.txt)**: o botão **Enviar** abre na exportação e o
**Receber** na importação.

---

## 7. Instruções de uso

### Onde o arquivo mora — e por que não é a `Download`

O desenho original mandava o arquivo para `Download/`. Não serve: até o
Android 9 (a Fire OS 7) escrever lá exige permissão pedida em tempo de
execução; do 10 em diante, só pelo MediaStore; e do 11 em diante o app não
consegue nem **ler** um `.txt` que o `adb push` deixou lá.

O arquivo vai para a pasta do próprio app no armazenamento externo:

```
/sdcard/Android/data/com.safeyoutube.safeyoutube/files/
```

Ela atende as duas pontas em qualquer versão, sem pedir permissão nenhuma: o
app lê e escreve, e o `adb` alcança de fora. Verificado no emulador
(Android 16): o arquivo empurrado pelo `adb` fica com dono `shell`, e o app lê
mesmo assim. **Desinstalar o app apaga a pasta** — tire o arquivo antes com
`adb pull`. A tela mostra o caminho completo depois de salvar.

### Exportar

1. Área de pais → PIN → **Sincronizar** → **Arquivo de texto** → **Enviar**.
2. A tela mostra o resumo do que vai, com **Copiar o texto** e **Salvar
   arquivo**. O arquivo sai inteiro, em parte única:
   `safeyoutube-AAAA-MM-DD.txt`. Salvar de novo no mesmo dia substitui o
   anterior.
3. Mande por onde quiser. Quem receber vê o que tem dentro na tela de
   importação, antes de confirmar.

### Importar (celular, tablet)

1. Copie o texto inteiro — **da primeira linha (a que começa com
   `{"formato"`) até a última**.
2. Área de pais → PIN → **Sincronizar** → **Arquivo de texto** → **Receber**.
3. Cole no campo e toque em **Conferir**.
4. Leia o resumo — *"2 perfis, Heloisa 60 min/dia das 7h às 19h, 128 vídeos"* —
   e confirme. Esse resumo é montado do que o app leu de verdade, não do que o
   arquivo diz sobre si mesmo. Se disser *"faltaram linhas"*, a colagem veio
   cortada: copie de novo, inteiro.

### Importar no Fire Stick

Não dá para digitar na TV, mas dá para colar do celular: quando o campo de
texto abre, a Fire OS mostra um **QR Code**. Leia com o celular, e o que você
escrever lá cai no campo da TV.

1. No aparelho de origem: **Enviar**. Catálogo grande sai em partes numeradas
   ("parte 1 de 4"), com **Próxima parte**. Mande as partes para o seu celular.
2. Na TV: Área de pais → PIN → **Sincronizar** → **Arquivo de texto** →
   **Receber**.
3. Abra o campo, leia o QR com o celular, cole a **parte 1**, confirme.
4. A tela diz *"parte 1 de 4 recebida"*. Repita para as outras. A ordem não
   importa; parte repetida é ignorada.
5. Fechadas as quatro, leia o resumo e confirme.

Se uma parte der erro de verificação, é só recolar aquela — as outras já
recebidas continuam guardadas. Abrir um arquivo no meio do caminho não mexe
nelas.

**Com computador por perto**, o caminho curto evita as partes:

```bash
adb connect <ip-do-fire-stick>:5555
adb push safeyoutube-2026-09-06.txt /sdcard/Android/data/com.safeyoutube.safeyoutube/files/
```

E na TV: **Receber** → em *"Ou abra um arquivo deste aparelho"*, escolha o
arquivo com o controle (aparecem os cinco mais recentes). Se a tela já estava
aberta quando o `push` aconteceu, use **Procurar de novo**.

Para exportar da TV: **Enviar** → **Salvar arquivo**, e então:

```bash
adb pull /sdcard/Android/data/com.safeyoutube.safeyoutube/files/safeyoutube-2026-09-06.txt .
```

### O que NÃO vai junto

Histórico do que já foi assistido, o tempo gasto hoje e o PIN da área de pais.
São de cada aparelho. Depois de importar, defina o PIN no aparelho novo.

---

## 8. Quando a nuvem existir

- Cada linha JÁ É um registro do `POST /sync/push` — o corpo da requisição é
  o mesmo texto, sem tradução. O `gerado` do cabeçalho vira o cursor do
  `pull` (`since`).
- `atualizadoEm` passa a ser carimbado pelo SERVIDOR (§14) — o exportador
  continua mandando o que tem, o servidor reescreve. O limite de data da §5
  continua valendo, do lado do servidor.
- `familiaId` deixa de ser o id fixo local e passa a vir da conta; a regra
  "entra na minha família" não muda.
- O validador da §5 é o MESMO código que o servidor precisa rodar na borda.
  Por isso ele é Dart puro, sem Flutter e sem Drift.
- O arquivo `.txt` continua útil depois disso: é o caminho de quem não tem
  conta, e é o backup que não depende de ninguém.
