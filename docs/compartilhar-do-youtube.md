# Compartilhar do YouTube — receber links pelo "Compartilhar" do Android

Plano de projeto, e o que existe hoje. **Implementado** em 2026-11-21:
activity de compartilhar, fila nativa, seção "📥 Recebidos" e linha no
tutorial, com 27 testes (16 de extração, 5 de agrupamento, 6 de tela e foco).
Verificado no emulador (Android 16) com o app do YouTube de verdade — ver §6.
**Falta**: confirmar o comportamento no Fire OS.

**O que resolve.** Hoje, para pôr um vídeo na lista, o pai abre o YouTube,
copia o link, abre o SafeYoutube, passa pela abertura, toca em "Pais", digita
o PIN, cola e confirma. São sete passos, e o momento em que ele acha o vídeo
(no ônibus, numa conversa do WhatsApp com a escola) quase nunca é o momento
em que está com tempo para isso. Com este plano, o SafeYoutube aparece no
"Compartilhar" do Android: um toque e o link fica guardado. O pai libera
depois, com calma, na área de pais.

**O que não resolve.** A Fire TV. O app do YouTube na TV não tem
"Compartilhar". Na TV, o caminho continua sendo colar, ou levar o catálogo
pelo arquivo de texto (aba Sincronizar; antes "🔁 Levar junto"). A resposta própria da TV é outra ideia (a ponte da
TV pela rede local).

---

## 1. A regra que não pode quebrar

**Compartilhar guarda; não libera.**

Colar um link na área de pais já equivale a aprová-lo: o pré-voo roda
sozinho e, se o vídeo toca, ele vira visível ("o pai não aprova nada à
mão", `area_de_pais.dart`). Isso só é aceitável porque, para colar, alguém
passou pelo PIN.

O "Compartilhar" não pede PIN, e não deve pedir: é justamente o passo que
estamos tirando. Então quem compartilha pode ser qualquer pessoa com o
aparelho na mão, inclusive a criança, se o tablet dela tiver o app do
YouTube instalado. Por isso:

- O que chega pelo "Compartilhar" **não entra no catálogo**. Nenhuma linha em
  `videos`, `videos_da_familia` ou `fontes`. Se entrasse como `pendente`, o
  próximo `_verificarPendentes()` aprovaria sozinho assim que o pai abrisse
  a área de pais, sem ele nem ver o que era.
- Cada item recebido só vira catálogo quando um adulto, **dentro da área de
  pais**, toca em "Liberar" diante da miniatura e do título.

Promessa ao pai, dita na tela: *nada que chega pelo Compartilhar aparece
para as crianças antes de você liberar.*

## 2. Do lado do Android: uma activity sem Flutter

O receptor é uma **segunda activity, nativa, sem interface**:
`ReceberCompartilhamentoActivity`. Ela não sobe o Flutter.

Por que não usar a `MainActivity`:

| Problema | Com a `MainActivity` |
|---|---|
| A abertura de ~6 s toca a cada compartilhamento | o `main.dart` sempre a mostra |
| O celular gira para paisagem no meio do YouTube | `screenOrientation="sensorLandscape"` |
| A criança no modo criança seria interrompida | `singleTop` + `taskAffinity=""` entrega o intent à sessão viva |
| Dois motores Flutter abrindo o mesmo `safeyoutube.sqlite` | um share com o app aberto noutra tarefa cria uma segunda instância |

O que a activity faz, em ordem:

1. Lê `Intent.EXTRA_TEXT` e, se vier, `Intent.EXTRA_SUBJECT` (o título).
2. Confere, de forma grosseira, se há ao menos um endereço `youtube.com` ou
   `youtu.be` no texto. Sem isso, mostra um aviso e para; nada é gravado.
3. Acrescenta **uma linha por link** a `filesDir/recebidos.jsonl`:
   `{"id":"…","texto":"https://youtu.be/…","assunto":"…","recebidoEm":1795284813631}`.
   Uma mensagem com três links vira três linhas, para o pai poder liberar
   uma e descartar as outras. O mesmo texto exato já guardado não entra de
   novo. (Mudou do plano, que guardava o compartilhamento inteiro numa
   linha só: com isso, decidir sobre um link arrastaria os outros.)
4. Mostra um `Toast` e chama `finish()`. Quem compartilhou continua no YouTube.

Manifesto:

```xml
<activity
    android:name=".ReceberCompartilhamentoActivity"
    android:exported="true"
    android:excludeFromRecents="true"
    android:noHistory="true"
    android:taskAffinity="com.safeyoutube.recebidos"
    android:theme="@android:style/Theme.Translucent.NoTitleBar"
    android:label="Guardar no SafeYoutube">
    <intent-filter>
        <action android:name="android.intent.action.SEND"/>
        <category android:name="android.intent.category.DEFAULT"/>
        <data android:mimeType="text/plain"/>
    </intent-filter>
</activity>
```

**Não** registrar `ACTION_VIEW` para links do YouTube. Isso faria o
SafeYoutube competir com o próprio YouTube na hora de abrir qualquer link, o
que é exatamente o tipo de sequestro que o produto não deve fazer.

Limites da fila:

- **200 linhas.** Acima disso, a activity recusa com um aviso. Ninguém
  compartilha 200 vídeos sem abrir o app; uma fila maior é sinal de
  automação.
- **Texto com até 4 KB por linha.** Uma mensagem de WhatsApp com dez links
  cabe; um livro colado, não.
- **Gravação atômica**: escrever num `.tmp` e renomear, para um app morto no
  meio da gravação não deixar a linha pela metade.

## 3. Do lado do Flutter: a caixa "📥 Recebidos"

### 3.1 Ler a fila

Dois métodos novos no canal que já existe (`safeyoutube/dispositivo`, em
`MainActivity.kt`):

- `recebidos` → devolve as linhas da fila, cada uma com um `id` (a posição
  ou um hash do conteúdo).
- `esquecerRecebidos(ids)` → tira essas linhas da fila.

A fila mora **só no arquivo nativo** até o pai decidir. A leitura roda
**fora** do `_carregar()` da área de pais: o catálogo aparece sem esperar o
canal (num teste de widget, canal sem handler nunca responde). Não há tabela nova
nem migração do Drift. Fica de fora do arquivo de texto pela mesma lógica do
histórico (§3 da spec): é coisa deste aparelho.

### 3.2 Tirar os links do texto

Função pura nova, `extrairLinks(String texto) → List<String>`, em
`lib/ingestao/link.dart`, ao lado do `LeitorDeLink`:

- Acha todo trecho com cara de URL do YouTube no texto livre: o texto
  compartilhado pode ser só a URL, ou "Assista 'X' no YouTube: https://…",
  ou uma mensagem inteira com vários links.
- Tira pontuação colada no fim (`.`, `,`, `)`, `!`).
- Remove duplicados, mantendo a ordem.
- Passa cada um pelo `LeitorDeLink.ler` que já existe. Quem sai como
  `LinkRecusado` aparece na caixa já com o motivo (é o mesmo motivo que o
  pai veria ao colar), com o botão "Descartar".

O parâmetro `?si=…` que o YouTube acrescenta ao compartilhar já não atrapalha:
o leitor ignora parâmetros que não conhece.

### 3.3 A seção na área de pais

Entra **no topo** da área de pais, acima de "⏳ Ainda verificando", e só
aparece quando há algo:

```
📥 Recebidos  (3)
Você mandou pelo Compartilhar. Nada aparece para as crianças antes de você liberar.

[miniatura]  Vulcões para crianças · Canal Ciência Kids     [ Liberar ] [ Descartar ]
[miniatura]  Galinha Pintadinha — canal inteiro             [ Seguir ]  [ Descartar ]
[   🚫   ]  music.youtube.com/… — mix gerado automaticamente  [ Descartar ]

                                               [ Liberar todos (2) ]
```

- **Miniatura sem rede**: `i.ytimg.com/vi/<id>/hqdefault.jpg`, a mesma
  montagem do `ClienteYoutube`.
- **Título**: o `EXTRA_SUBJECT` gravado na hora do compartilhamento, quando
  veio. Senão, o oEmbed, que a área de pais já usa. Se nenhum dos dois
  responder, aparece o próprio link.
- **"Liberar" / "Seguir" / "Liberar todos"** seguem **exatamente o caminho
  da colagem**: `_adicionar()` passa a receber o texto por parâmetro em vez
  de ler `_entrada`, e a caixa o chama com os links escolhidos. Um caminho
  só, já testado: pré-voo, fila do pré-voo, "Novos dos canais" para canal e
  playlist. Depois que der certo, chama `esquecerRecebidos`. "Deu certo" é
  o link ter virado linha no catálogo **em qualquer estado**
  (`videoId != null`), inclusive reprovado, que já aparece em "Não foi
  possível" com o motivo, ou o canal ter sido seguido. Usar `importado`
  deixaria o vídeo sem embed preso na caixa para sempre.
- **O mesmo vídeo compartilhado duas vezes** (cada compartilhamento traz um
  `?si=` diferente) vira **um item**: `ItemRecebido.agrupar` junta por id de
  vídeo, de playlist ou de canal, e liberar ou descartar esquece todas as
  linhas daquele item.
- **Vídeo com `&list=`**: mesma decisão da colagem (`aceitarPlaylistDoLink:
  false`), ou seja, entra o vídeo. Quem quiser a playlist compartilha a
  playlist.
- **Foco**: tudo por `BotaoFocavel`, como o resto da tela. Num tablet com
  teclado ou controle isso importa, e o teste de foco da área de pais
  (`foco_area_de_pais_test.dart`) deve cobrir a seção nova.

### 3.4 Um sinal discreto fora da área de pais

No botão "Pais" do seletor de perfil, um ponto pequeno quando a fila não
está vazia, **sem número e sem texto**. Ele lembra o adulto sem virar
assunto para a criança. É opcional; fica para depois de medir se o pai
esquece da caixa.

## 4. Textos

| Momento | Texto |
|---|---|
| Toast, 1 link | Guardado no SafeYoutube 📥 Libere na área de pais. |
| Toast, N links | N links guardados no SafeYoutube 📥 |
| Toast, sem link | Não achei link do YouTube nesse texto. |
| Toast, fila cheia | A caixa de recebidos está cheia. Abra a área de pais para liberar. |
| Seção, subtítulo | Você mandou pelo Compartilhar. Nada aparece para as crianças antes de você liberar. |
| Depois de liberar | Igual à colagem: "N link(s) adicionados." |
| Tutorial dos pais | Achou um vídeo bom no YouTube? Toque em Compartilhar → SafeYoutube. Ele espera aqui. |

## 5. Testes

**Unidade (Dart, puros)** — `test/extrair_links_test.dart`:

- só a URL; URL com `?si=`; `youtube.com/shorts/…?si=`; `@handle?si=`;
  `playlist?list=PL…&si=`
- frase com URL no meio; mensagem com 10 URLs e emoji; URL seguida de
  pontuação
- duplicadas; texto sem link; link de outro site; `list=RD…` (recusado, com
  o motivo de sempre)

**Widget** — `test/recebidos_test.dart`, com a fila trocada por uma falsa
(uma costura como a `superficieDoPreVoo`):

- seção some quando a fila está vazia
- "Liberar" chama o mesmo caminho da colagem e esquece só aquele item
- "Descartar" esquece sem importar nada
- **nada da fila vira linha no banco antes de "Liberar"**: o teste que
  segura a regra da §1
- o controle alcança "Liberar" e "Descartar"

**No emulador** — sem precisar do app do YouTube:

```
adb shell am start -a android.intent.action.SEND -t text/plain \
  --es android.intent.extra.TEXT "https://youtu.be/<id>?si=abc" \
  --es android.intent.extra.SUBJECT "Título de teste" \
  -n com.safeyoutube.safeyoutube/.ReceberCompartilhamentoActivity
```

Conferir: o toast aparece, o celular **não** gira, o app não abre, e
`run-as … cat files/recebidos.jsonl` mostra a linha.

## 6. Medido e o que falta medir

**Medido em 2026-11-21**, no emulador (Android 16), com o app do YouTube:

- O botão "Share" do YouTube abre uma folha própria (Gmail, Messages,
  "More", "Copy link"). O SafeYoutube só aparece em **"More"**, a folha do
  sistema, com o rótulo "Guardar no SafeYoutube".
- `EXTRA_TEXT` é **só a URL**, sem frase em volta:
  `https://youtube.com/watch?v=<id>&si=<rastreio>`. É `youtube.com/watch`,
  não `youtu.be`.
- `EXTRA_SUBJECT` traz o **título completo** do vídeo. O título provisório
  da caixa funciona sem rede.
- Depois do toque, quem compartilhou continua no vídeo, com o aviso por
  cima. O celular não gira e o SafeYoutube não abre.
- Na área de pais, "Liberar" levou o vídeo pelo pré-voo até `ok` +
  `aprovado`. Os itens descartados ou ainda não liberados não geraram linha
  nenhuma no catálogo.

**Falta medir:**

- **O que chega do YouTube Music, do Chrome e do WhatsApp** pelo mesmo
  caminho. O Chrome costuma mandar a URL limpa; o WhatsApp, a mensagem
  inteira.
- **Se o Fire OS mostra o "Compartilhar"** em algum app. A expectativa é que
  não; confirmar antes de prometer qualquer coisa no marketing.

## 7. Ordem de implementação

1. `extrairLinks` + testes (puro, sem plataforma)
2. `ReceberCompartilhamentoActivity` + manifesto + medição pelo `adb`
3. `recebidos` / `esquecerRecebidos` no canal
4. `_adicionar(texto)` como parâmetro; seção "📥 Recebidos"; testes de widget
   e de foco
5. Linha no tutorial dos pais; medir o texto real do YouTube num aparelho
