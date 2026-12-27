# Play Console — rascunho do cadastro do Burrow

Rascunho de tudo que o Play Console pede antes do primeiro envio. Nada foi
enviado para revisão ainda. Os itens marcados com **DECIDIR** dependem de você.

App no Play Console: conta pessoal "Luis Augusto Kühn", pacote
`com.burrowkids.app`, idioma padrão inglês (EUA), gratuito.

## Situação em 2026-12-19 (conferida no Console)

**Fim do dia 19/12:** a AAB 1.0.0 está salva no Alpha, sem envio. A ficha
(textos novos com aviso de anúncios e dados do YouTube, ícone, destaque e
capturas de celular e tablet, em en-US e pt-BR) e a Segurança dos dados
(acrescentados nome do perfil, fotos e "outro conteúdo do usuário", todos
opcionais, só para funcionamento, sem compartilhamento) estão salvas como
rascunho. A política de privacidade publicada foi reescrita (seção 5).
**Nada foi enviado para revisão:** o Público-alvo continua sem preencher
porque você não certifica COPPA/GDPR/Famílias enquanto o player do YouTube
puder mostrar anúncios e coletar dados ("não tem como eu certificar algo
que não vai acontecer"). Sem ele, a Segurança dos dados não salva de vez e o
envio fica travado.

Situação anterior, do começo do dia:


- Painel: 10 de 12 tarefas feitas. Faltam **Público-alvo** (não iniciado) e
  **Segurança dos dados** (rascunho de 30/11, que não cobre a sincronização
  pelo Drive nem a foto de fundo que viaja para o appDataFolder).
- Teste fechado "Alpha" existe, inativo: 178 países/regiões (todos, salvo em
  19/12), versão em rascunho sem AAB. Testadores:
  o Grupo do Google do Amamenta, `amamentaapp@googlegroups.com`, renomeado
  para "Testadores de apps", com descrição e boas-vindas para os dois apps
  (decisão sua, salvo em 19/12). O campo de feedback para testadores está vazio.
- Assinatura de apps: chave da Play ativa (clássica + pós-quântica). **Nenhuma
  chave de upload registrada**: a primeira .aab enviada vira a chave de upload.
- Página da loja: "pronta para revisão", mas desatualizada: fala do coelho, de
  "sem campo de busca", de "interface só em português" e de "sem conta"; o
  ícone e as capturas são do visual antigo (coelho).
- Política de privacidade (Google Docs de 29/11): não cita o Google Drive, que
  a Política de Dados do Usuário das APIs do Google exige.
- O app não mostra link para a política nem para os Termos do YouTube.

## Situação em 2026-11-30

| Seção | Situação |
|---|---|
| Página da loja (en-US e pt-BR) | Texto, ícone, imagem de destaque e 5 capturas por idioma. Salvo como rascunho. |
| Categoria e contato | Parenting; e-mail kuehnrafael79@gmail.com. Salvo. |
| Política de privacidade | Publicada num Google Docs da conta do Console ("Publicar na web"): https://docs.google.com/document/d/e/2PACX-1vQIfr8-chMcZDZOnXt1ySeI7r9yubumqzXG6ZTGVZoHg0ikTCe_UWQ9ia8xoO69RYUPHWfJ5VNpF9Me/pub. Salvo. |
| Anúncios | "Não" (decisão sua). Salvo. |
| Classificação de conteúdo | IARC concluído: Livre (ClassInd), Everyone (ESRB), PEGI 3. |
| Comerciante (UE) | "Sim", herdado da conta, que já estava declarada como comerciante. Salvo. |
| Segurança dos dados | Rascunho: coleta "Interações no app" e "Identificadores do aparelho" (o que o player do YouTube recebe), só para funcionalidade, sem compartilhamento, obrigatória, criptografada em trânsito, sem contas. Só dá para enviar depois do público-alvo. |
| Público-alvo | **DECIDIR**. Faltou só a etapa em que você certifica que o app, "incluindo APIs, SDKs e anúncios", cumpre COPPA e GDPR. Não marquei, porque a declaração é sua e o player do YouTube é o ponto duvidoso (ver seção 4). As faixas pensadas: 5 ou menos, 6–8, 9–12. |
| Login, ID de publicidade, governo, financeiro, saúde | Salvos antes. |

Os gráficos ficam em `docs/loja/` e são gerados por `tool/loja/` a partir das
telas de verdade (veja o cabeçalho de `tool/loja/capturas_test.dart`). Os
vídeos das capturas são inventados, sem miniatura de canal real.

---

## 1. Página da loja (Main store listing)

### en-US (padrão)

Texto refeito em 2026-12-19 para o app de hoje (cabaninha, cinco línguas,
busca dentro da estante, canais com aprovação, tela inicial, Drive opcional).
Não promete "sem anúncios" (o player do YouTube pode mostrar) nem o controle
pelo celular (ainda não testado com dois aparelhos).

**App name** (28/30)
> Burrow: Parent-Picked Videos

**Short description** (71/80)
> Only the videos you picked, on a cozy shelf made for each of your kids.

**Full description** (2701/4000)
> Burrow turns a phone or tablet into a cozy corner where your kids watch only the videos you picked.
>
> You choose every video. Each child gets a simple shelf with big pictures, organized in categories. Search only looks inside that shelf, and nothing shows up that you haven't allowed.
>
> ADD VIDEOS YOUR WAY
> • Paste links, one or many at once, or share a video straight from the YouTube app to Burrow.
> • Follow channels and playlists: new videos wait in "To approve" until you say yes.
> • Trust a channel you love and its new videos go straight to the shelf.
>
> A SHELF FOR EACH CHILD
> • One profile per child, each with their own videos and categories.
> • Themes make the shelf feel like theirs: space, dinosaurs, under the sea, ballet and many more, or a photo from your gallery.
> • Rotation keeps it fresh: a few videos on show at a time, like rotating toys. The rest come back weeks later.
>
> SCREEN TIME WITHOUT THE FIGHT
> • A daily limit for each child, plus allowed hours and days.
> • Paused time doesn't count.
> • "Just a little more"? Give extra time with your PIN.
> • When time is up, Burrow tells them. Not you.
> • History shows what each child watched.
>
> TURN THE WHOLE TABLET INTO A BURROW
> • Set Burrow as the home screen and your kid only finds the apps you allow, under Games and Camera and photos.
> • The home button always brings them back to Burrow. If an ad tries to open the Play Store, Burrow comes right back.
> • The Play Store and Android settings open only from the parent area.
> • Time in games counts toward the daily limit.
> • Quick lock: hold the padlock for one second and Burrow stays pinned on screen.
>
> FOR THE WHOLE FAMILY
> • Optional sync through your own Google Drive: what you allow on your phone shows up on your kid's tablet within minutes.
> • Or send your lists to grandma as a simple text file.
> • Works on phones and tablets, and on TV with a remote control.
> • Available in English, Portuguese, Spanish, Hindi and Arabic.
> • The parent area is protected by a PIN.
>
> PRIVATE BY DESIGN
> • No Burrow account and no Burrow servers.
> • Profiles, lists, history and the PIN stay on your device.
> • If you turn on sync, your lists and background photos go to a hidden folder in your own Google Drive that only Burrow opens. History and the PIN never leave the device.
> • Videos play in YouTube's own player. YouTube may show its own ads on some videos and receives data such as your IP address and device info, under Google's Privacy Policy. Burrow doesn't choose those ads or earn from them.
>
> Burrow is an independent app and is not affiliated with, endorsed by or sponsored by YouTube or Google. Videos play in the official YouTube embedded player and are subject to the YouTube Terms of Service.

### pt-BR (tradução)

**Nome** (25/30)
> Burrow: vídeos escolhidos

**Descrição curta** (67/80)
> Só os vídeos que você escolheu, numa estante feita para cada filho.

**Descrição completa** (2806/4000)
> O Burrow transforma o celular ou o tablet num cantinho aconchegante onde as crianças assistem só os vídeos que você escolheu.
>
> Você escolhe cada vídeo. Cada filho ganha uma estante simples, com imagens grandes, separada por categorias. A busca procura só dentro dessa estante, e nada aparece sem você liberar.
>
> ADICIONE DO SEU JEITO
> • Cole links, um ou vários de uma vez, ou compartilhe um vídeo direto do app do YouTube para o Burrow.
> • Siga canais e playlists: os vídeos novos esperam em "Para aprovar" até você dizer sim.
> • Confia num canal? Ligue "Liberar sozinho" e os vídeos novos dele vão direto para a estante.
>
> UMA ESTANTE PARA CADA FILHO
> • Um perfil por criança, cada um com seus vídeos e categorias.
> • Temas deixam a estante com a cara dela: espaço, dinossauros, fundo do mar, balé e muitos outros, ou uma foto da sua galeria.
> • O rodízio deixa tudo sempre novo: poucos vídeos à vista por vez, como no rodízio de brinquedos. Os outros voltam semanas depois.
>
> TEMPO DE TELA SEM BRIGA
> • Limite por dia para cada criança, com horários e dias permitidos.
> • Pausou, não conta.
> • "Só mais um pouquinho"? Dê tempo extra com o seu PIN.
> • Quando o tempo acaba, quem avisa é o Burrow. Não você.
> • O histórico mostra o que cada filho assistiu.
>
> O TABLET INTEIRO VIRA UM BURROW
> • Deixe o Burrow como tela inicial e a criança só encontra os apps que você liberou, em Jogos e em Câmera e fotos.
> • O botão de início sempre volta para o Burrow. Se um anúncio tentar abrir a Play Store, o Burrow volta na hora.
> • A Play Store e os ajustes do Android só abrem pela área dos pais.
> • O tempo nos jogos conta no limite do dia.
> • Trava rápida: segure o cadeado por um segundo e o Burrow fica fixo na tela.
>
> PARA A FAMÍLIA TODA
> • Sincronização opcional pelo seu próprio Google Drive: o que você libera no celular aparece no tablet da criança em poucos minutos.
> • Ou mande suas listas para a vovó num arquivo de texto.
> • Funciona no celular e no tablet, e na TV com controle remoto.
> • Em português, inglês, espanhol, hindi e árabe.
> • A área dos pais é protegida por PIN.
>
> PRIVADO DE VERDADE
> • Sem conta do Burrow e sem servidor do Burrow.
> • Perfis, listas, histórico e PIN ficam no seu aparelho.
> • Se você ligar a sincronização, as listas e as fotos de fundo vão para uma pasta escondida do seu Google Drive, que só o Burrow abre. O histórico e o PIN nunca saem do aparelho.
> • Os vídeos tocam no player do próprio YouTube. O YouTube pode mostrar anúncios dele em alguns vídeos e recebe dados como o seu endereço IP e informações do aparelho, pela Política de Privacidade do Google. O Burrow não escolhe esses anúncios nem ganha com eles.
>
> O Burrow é um app independente, sem vínculo, patrocínio ou aprovação do YouTube ou do Google. Os vídeos tocam no player oficial do YouTube e seguem os Termos de Serviço do YouTube.

### Gráficos

| Item | Tamanho | Situação |
|---|---|---|
| Ícone | 512×512 PNG | `docs/loja/icone-512.png`: o coelho saindo da toca. Enviado. |
| Imagem de destaque | 1024×500 | `docs/loja/destaque-{en-US,pt-BR}.jpg`. Enviadas, uma por idioma. |
| Capturas de celular | 2 a 8, entre 320 e 3840 px | `docs/loja/capturas/{en-US,pt-BR}/`: 5 por idioma, 1920×1080, com legenda. Enviadas. |
| Capturas de tablet 7" e 10" | opcional, ajuda a aparecer em tablet | Falta. O gerador faz em outro tamanho trocando `_logico`. |
| Banner de TV + capturas de TV | 1280×720 | Só se for distribuir para Android TV |

---

## 2. Configurações da loja (Store settings)

- **Categoria:** Parenting. (Alternativa: Entertainment, onde está o YouTube Kids.)
- **Tags:** escolher até 5 na lista do Console (ex.: Kids, Parenting, Video).
- **E-mail de contato:** **DECIDIR**. Fica público na página da loja.
- **Site:** opcional.

---

## 3. Conteúdo do app (App content)

### Política de privacidade — obrigatória
Precisa de uma URL pública. Rascunho do texto na seção 5. **DECIDIR** onde
publicar (GitHub Pages, Google Sites, Notion público…).

### Acesso ao app (App access)
> All functionality is available without special access.

Instruções para o revisor (campo opcional):
> On first launch the app asks the user to create a 4-digit parent PIN. The
> parent area is reached from the "Pais" (Parents) button on the profile
> screen and unlocked with that PIN. No account or login exists.

### Anúncios (Ads)
**Respondido "Não"** (decisão sua, 2026-11-29). O contexto continua valendo:
o app não tem SDK de anúncio, mas o player do YouTube mostra
os anúncios que o YouTube puser no vídeo (vídeos monetizados, inclusive os
marcados como "para crianças"). Responder "Sim" põe o selo "Contém anúncios"
e, com público infantil, cai na regra de Famílias que só aceita anúncio de
SDK autocertificado — o player do YouTube não é um. Responder "Não" pode ser
considerado declaração incorreta. Por isso os textos da loja não prometem
"sem anúncios".

### Classificação de conteúdo (questionário IARC)
- Categoria: **All other app types** (não é jogo, não é rede social).
- Violência, sexo, linguagem, drogas, apostas: **Não** — o app não traz
  conteúdo próprio; o pai escolhe cada vídeo.
- Usuários interagem ou trocam conteúdo entre si dentro do app? **Não.**
  (A troca de catálogo é um arquivo que o pai manda por fora.)
- Compartilha a localização do usuário? **Não.**
- Permite compras digitais? **Não.**
- Navegador de internet sem restrição? **Não.**

> **DECIDIR**: o questionário pergunta sobre conteúdo gerado por usuários.
> Os vídeos vêm do YouTube, escolhidos pelo pai. Minha leitura é "não", mas
> vale ler a pergunta com calma quando ela aparecer.

### Público-alvo (Target audience and content)
- Faixas etárias: **5 e menos, 6–8, 9–12** (a criança assiste) e
  **18 ou mais** (o pai configura).
- Isso coloca o app na **Política de Famílias**: sem SDKs não aprovados para
  crianças (o app não tem nenhum), sem identificadores de anúncio,
  política de privacidade obrigatória.
- Apelo para crianças na página da loja: sim.

> **DECIDIR**: marcar as faixas de criança é o correto para um app feito para
> criança assistir. Também é o que ativa a revisão de Famílias e o trecho das
> regras do YouTube sobre apps voltados a crianças (§III.J).

### Segurança dos dados (Data safety)
- **O app coleta ou compartilha dados do usuário?** Proposta: **Não.**
  - Perfis, listas, regras de tempo, histórico e o PIN (guardado como hash)
    ficam só no aparelho. Nada vai para servidor nosso — não existe servidor.
  - As chamadas de rede vão para `youtube.com` (oEmbed e RSS) e só levam o id
    do vídeo ou do canal.
  - A troca de catálogo sai do aparelho só quando o pai manda o arquivo, por
    escolha dele.
- **Dados criptografados em trânsito:** sim (HTTPS).
- **Como apagar os dados:** desinstalar o app apaga tudo.

> **DECIDIR**: o player do YouTube roda numa WebView dentro do app e o
> próprio YouTube recebe IP, dados do aparelho e o que é assistido (o modo
> `youtube-nocookie` reduz, mas não zera). Pelo guia do Data safety, dado
> coletado por código de terceiros dentro do app conta como coletado pelo
> app. A resposta conservadora seria declarar "Atividade no app" e
> "Identificadores do aparelho" como coletados pelo YouTube, para
> funcionalidade do app, não compartilhados.

### ID de publicidade (Advertising ID)
> No. (O app não usa o AAID nem declara a permissão `AD_ID`.)

### Outras declarações
- App de notícias: **Não.**
- Recursos financeiros: **Nenhum.**
- Apps de saúde: **Não.**
- App governamental: **Não.**

---

## 4. Antes do primeiro envio (fora do Console)

- ~~Trocar `applicationId` para `com.burrowkids.app`~~ — feito.
- ~~Trocar `android:label` para "Burrow" e o "Guardar no Burrow" do
  compartilhar~~ — feito.
- ~~Trocar o ícone do app pelo coelho da toca~~ — feito (Android, iOS, web e
  banner da Fire TV, gerados por `tool/marca/icones_test.dart`).
- Criar a chave de upload. A assinatura de release já lê
  `android/key.properties`; falta a chave em si, que é você quem cria.
- Resolver os conflitos do player com as regras do YouTube (camada por cima,
  corte antes do fim, player de pré-voo escondido, link "Assistir no YouTube").
- Colocar no app o link para a política de privacidade e para os Termos do
  YouTube, e identificar o app no cabeçalho Referer do player.
- Conta pessoal nova: teste fechado com pelo menos 12 testadores por 14 dias
  antes de liberar produção.

---

## 5. Política de privacidade (publicada em 2026-12-19)

Texto que está no Google Doc publicado (o link da Play não mudou). Os
títulos não têm número porque o Docs transforma "1. " digitado em lista.

> Burrow — Privacy Policy
> Last updated: December 19, 2026
>
> Burrow ("the app") is developed by Luis Augusto Kühn. This policy explains what happens to information when you use the app. Burrow has no accounts and no servers of its own: we, the developer, never receive information about you or your children.
>
> What stays on your device
> Child profiles (the names and avatars you choose), video lists, categories, followed channels and playlists, screen-time rules, viewing history and the parent PIN (stored only as a one-way hash) are saved on your device. Uninstalling the app deletes all of it.
>
> Optional sync through your own Google Drive
> If you turn on sync, Burrow asks Google for access to a hidden app folder in your own Google Drive (the drive.appdata scope). Burrow cannot see any other file in your Drive. It stores there: child profile names and avatars, video lists, categories, followed channels, screen-time rules and the background photos you picked from your gallery. Viewing history and the PIN are never sent. Burrow reads the email address of the connected Google account only to show which account is connected and to keep syncing with that same account; it stays on your device. Google stores this folder under the Google Privacy Policy.
> To delete it: in Burrow, open the parent area and choose Disconnect; then, in Google Drive on the web, open Settings > Manage apps > Burrow > Options > Delete hidden app data. You can also remove Burrow's access at https://myaccount.google.com/permissions.
> Burrow's use and transfer of information received from Google APIs adheres to the Google API Services User Data Policy, including the Limited Use requirements.
>
> YouTube
> Burrow uses YouTube API Services. Videos play in the official YouTube embedded player, in privacy-enhanced mode, and the app fetches video titles, thumbnails and channel feeds from YouTube. When this happens, YouTube receives information such as your IP address, device and browser information and which video is requested or played, and the player may store and read cookies or similar data on your device. YouTube may show its own ads on some videos; Burrow does not choose these ads and does not earn from them. This is governed by the Google Privacy Policy (https://policies.google.com/privacy). By using Burrow you also agree to the YouTube Terms of Service (https://www.youtube.com/t/terms).
>
> Sharing your lists
> If you choose to export your lists, the app creates a text file (without the PIN or the viewing history) that you send wherever you want. We never receive it.
>
> Remote control and home screen
> Pairing a phone to control a tablet (pause and volume) works directly between your devices, over your local network or Nearby connections; nothing goes through a server. When Burrow is set as the home screen, it checks which app is on screen (with the Usage access permission you grant) only on the device, to bring your child back to Burrow; this information is not stored or sent.
>
> Children
> Burrow is designed for children to watch videos chosen by their parents. We do not collect personal information from children. The app itself includes no advertising, analytics or tracking tools. The ads YouTube may show inside its player, and the information YouTube receives, are described in the YouTube section above.
>
> Changes
> We will update this page if anything changes and change the date above.
>
> Contact
> kuehnrafael79@gmail.com
>
> —
>
> Burrow — Política de Privacidade
> Atualizada em 19 de dezembro de 2026
>
> O Burrow ("o app") é desenvolvido por Luis Augusto Kühn. Esta política explica o que acontece com as informações quando você usa o app. O Burrow não tem contas nem servidores próprios: nós, o desenvolvedor, nunca recebemos informações sobre você ou seus filhos.
>
> O que fica no seu aparelho
> Os perfis das crianças (os nomes e avatares que você escolhe), as listas de vídeos, as categorias, os canais e playlists seguidos, as regras de tempo de tela, o histórico e o PIN dos pais (guardado só como hash, sem volta) ficam salvos no seu aparelho. Desinstalar o app apaga tudo.
>
> Sincronização opcional pelo seu próprio Google Drive
> Se você ligar a sincronização, o Burrow pede ao Google acesso a uma pasta escondida do app no seu Google Drive (o escopo drive.appdata). O Burrow não vê nenhum outro arquivo do seu Drive. Ele guarda lá: nomes e avatares dos perfis, listas de vídeos, categorias, canais seguidos, regras de tempo de tela e as fotos de fundo que você escolheu da galeria. O histórico e o PIN nunca são enviados. O Burrow lê o e-mail da conta Google conectada só para mostrar qual conta está conectada e continuar sincronizando com essa mesma conta; ele fica no seu aparelho. O Google guarda essa pasta pela Política de Privacidade do Google.
> Para apagar: no Burrow, abra a área dos pais e escolha Desconectar; depois, no Google Drive pela web, abra Configurações > Gerenciar apps > Burrow > Opções > Excluir dados ocultos do app. Você também pode tirar o acesso do Burrow em https://myaccount.google.com/permissions.
> O uso e a transferência de informações recebidas das APIs do Google pelo Burrow seguem a Política de Dados do Usuário dos Serviços de API do Google, inclusive os requisitos de Uso Limitado.
>
> YouTube
> O Burrow usa os Serviços de API do YouTube. Os vídeos tocam no player oficial do YouTube incorporado, no modo de privacidade aprimorada, e o app busca títulos, miniaturas e feeds de canais no YouTube. Quando isso acontece, o YouTube recebe informações como o seu endereço IP, dados do aparelho e do navegador e qual vídeo foi pedido ou tocado, e o player pode gravar e ler cookies ou dados parecidos no seu aparelho. O YouTube pode mostrar anúncios dele em alguns vídeos; o Burrow não escolhe esses anúncios e não ganha com eles. Isso segue a Política de Privacidade do Google (https://policies.google.com/privacy). Ao usar o Burrow, você também concorda com os Termos de Serviço do YouTube (https://www.youtube.com/t/terms).
>
> Compartilhar suas listas
> Se você exportar suas listas, o app cria um arquivo de texto (sem o PIN e sem o histórico) que você manda para onde quiser. Nós nunca o recebemos.
>
> Controle remoto e tela inicial
> Parear um celular para controlar um tablet (pausa e volume) funciona direto entre os seus aparelhos, pela rede local ou por conexões Nearby; nada passa por servidor. Quando o Burrow é a tela inicial, ele confere qual app está na tela (com a permissão de Acesso ao uso que você dá) só no aparelho, para trazer a criança de volta ao Burrow; essa informação não é guardada nem enviada.
>
> Crianças
> O Burrow é feito para crianças assistirem vídeos escolhidos pelos pais. Não coletamos informações pessoais de crianças. O app não tem nenhuma ferramenta própria de anúncio, análise ou rastreamento. Os anúncios que o YouTube pode mostrar no player dele, e as informações que o YouTube recebe, estão descritos na parte sobre o YouTube, acima.
>
> Mudanças
> Atualizaremos esta página se algo mudar e trocaremos a data acima.
>
> Contato
> kuehnrafael79@gmail.com
