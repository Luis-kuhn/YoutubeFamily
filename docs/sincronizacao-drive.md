# Sincronização do catálogo pelo Google Drive

Feita em 17/12/2026. O pai conecta a conta Google na aba **Sincronizar** da área dos pais de cada
aparelho (celular, tablet), e o catálogo fica igual em todos: vídeos e o
estado de cada um (aprovado, bloqueado, pendente), categorias, canais
seguidos, perfis e regras de tempo. O PIN não viaja: o exportador nem sabe
escrever essa coluna.

## 1. Como os outros projetos fazem

| | AppAmamenta | MiaLuceApp | Burrow (este) |
|---|---|---|---|
| Login | `google_sign_in` 7, só autorização de escopo | `google_sign_in` 7 + `googleapis` | igual ao AppAmamenta |
| Drive | REST v3 com `http` puro | pacote `googleapis` | REST v3 com `http` puro |
| Escopo | `drive.appdata` | `drive.appdata` + `drive.file` | `drive.appdata` |
| Formato | manifesto + uma parte por tabela + fotos | manifesto + uma parte cifrada por tabela | **um arquivo só**, `catalogo.jsonl` |
| Mescla | HLC por registro, tabela de conflitos | HLC por registro, tabela de conflitos | a da troca de catálogo (o mais novo vence) |
| Fonte das lições | `docs/plano-sincronizacao-drive.md` | `docs/LICAO_SINCRONIZACAO_GOOGLE_DRIVE.md` | este arquivo |

O que veio igual dos dois: a interface pequena do armazenamento
(`ProvedorDeArquivos`), com um Drive falso em memória nos testes; a pasta
escondida do app (`appDataFolder`, que o pai não vê e não apaga sem querer);
o token pedido **fixando a conta pelo e-mail**; "o arquivo mais antigo
vence" quando o Drive tem dois com o mesmo nome; conferir a versão antes de
gravar e recomeçar se outro aparelho gravou no meio; um teto de 2 minutos
por chamada; os erros traduzidos em poucas situações que a tela entende
(sem internet, conectar de novo, Drive cheio, pausa do Google, atualizar o
app, falha).

O que ficou de fora, e por quê:

- **Manifesto e partes.** O AppAmamenta e o MiaLuceApp guardam meses de
  registros e fotos. O catálogo da família cabe em poucas centenas de KB, e
  o formato da troca já para em 1 MB. Um arquivo só não deixa partes órfãs
  nem manifesto apontando para o que sumiu.
- **Relógio lógico (HLC) e tabela de conflitos.** O formato da troca já tem
  `atualizadoEm`/`deletadoEm` em toda linha e o `ImportadorDeCatalogo` já
  mescla registro por registro. Trocar por HLC mudaria o esquema e o
  formato da troca, que já circula em arquivos. O custo: um relógio de
  aparelho muito errado pode fazer uma edição perder para outra (ver 5).
- **Cifra.** O catálogo não tem dado sensível (o PIN não viaja). A proteção
  é a da pasta escondida e do HTTPS, como no AppAmamenta depois de 28/11.
- **Segundo plano (WorkManager).** O tablet da criança sincroniza com o app
  aberto, que é quando ela usa.

## 2. Onde está

- `lib/sincronia/provedor.dart`: a interface do armazenamento e os erros.
- `lib/sincronia/drive_google.dart`: o Drive de verdade (REST v3).
- `lib/sincronia/conta_google.dart`: o `google_sign_in`, só o escopo
  `drive.appdata`, sem `serverClientId`.
- `lib/sincronia/rodada.dart`: uma rodada (baixa, mescla, decide se envia,
  grava sem pisar no envio de outro aparelho).
- `lib/sincronia/controle.dart`: quando sincronizar e o que a tela mostra.
- `lib/sincronia/estado_do_drive.dart`: o que o aparelho lembra entre
  rodadas, num JSON fora do banco (senão gravar o estado dispararia outra
  rodada).
- `lib/telas/cartao_do_drive.dart`: o cartão "Google Drive" da aba
  Sincronizar. Desde 18/12/2026 ele não tem mais "Sincronizar agora": o
  cartão "Atualizar os aparelhos", logo acima, manda para o Drive e avisa os
  tablets por perto de uma vez.
- `lib/dados/unir_repetidos.dart`: junta perfis e categorias com o mesmo
  nome (ver "Repetidos", abaixo).
- Testes: `test/sincronia_drive_test.dart` (dois aparelhos e um Drive
  falso, incluindo fundo, fotos e repetidos), `test/unir_repetidos_test.dart`
  e `test/drive_google_test.dart` (o cliente HTTP).

## 3. Como uma rodada funciona

1. Confere se o Drive é da conta escolhida ao conectar. Outra conta: para.
2. Procura `catalogo.jsonl` (o mais antigo, se houver dois). Se ninguém
   mudou nada desde a última rodada (mesma versão lá, mesma soma aqui),
   termina: são duas chamadas.
3. Baixa. Esquema mais novo que o deste app: para e pede para atualizar.
   Soma que não bate (envio cortado): não aplica e manda o daqui no lugar.
4. Mescla pelo `ImportadorDeCatalogo`, o mesmo da troca por arquivo.
5. Envia só se este aparelho tem registro que o Drive não tem, ou mais novo
   que o de lá. Não compara o texto: o importador guarda de propósito
   algumas coisas do aparelho (o empate, o `ok` do pré-voo daqui), e
   comparar texto faria cada aparelho reenviar o seu para sempre.
6. O que vai é a união: o catálogo daqui mais as linhas do Drive que este
   aparelho recusou (uma data adiantada demais, por exemplo), em ordem fixa.
7. Antes de gravar, confere a versão. Mudou: recomeça (até 4 vezes).

Antes do passo 2, a rodada junta os repetidos daqui (ver abaixo); entre a
mescla e o envio, passa as fotos de fundo (ver "Fundo da home").

Quando roda: na abertura do app, 4 segundos depois de cada mudança no
catálogo, ao voltar para o app (no máximo uma vez por minuto), a cada 5
minutos com o app aberto, no "Sincronizar agora", **ao entrar num perfil e
ao sair dele** (`seletor_de_perfil.dart`), e quando o celular do pai manda
o tablet atualizar pelo controle por perto (ver
`docs/controle-por-perto.md`). Uma rodada que enviou algo avisa sozinha os
tablets pareados por perto (`ControleDoDrive.aoEnviar`, ligado em
`main.dart`), e eles buscam na hora em vez de esperar os 5 minutos.

A home da criança se relê sozinha quando uma rodada muda o banco (vídeos,
categorias, perfil, fundo, apps), uma vez a cada leva de gravações.

### Fundo da home (esquema 15)

O tema ou a foto que a criança escolheu viaja como o registro `fundo`, um
por perfil, pela mescla de sempre (vence o escolhido por último). A foto em
si não cabe no catálogo: vai como arquivo próprio no `appDataFolder`,
`fundo-<nome do arquivo>`, que já é um nome aleatório. Cada rodada sobe as
fotos daqui que o Drive não tem e baixa as que o banco cita e não estão na
pasta dos fundos; uma foto que já passou pelo Drive nesta vida do app não é
procurada de novo. Limite de 8 MB por foto, e só nomes simples (nada de
`/` ou `..`).

### Repetidos

Perfil e categoria nascem com UUID em cada aparelho, e a troca casa os dois
lados pelo id. Quem criou a "Heloísa" no celular e de novo no tablet antes
de ligar o Drive ficava com duas Heloísas nos dois, e os apps liberados
para uma não apareciam para a outra. Agora, antes de cada rodada e no fim
de cada importação, perfis ativos com o mesmo nome (sem diferença de
maiúscula, acento ou espaço) viram um só, e categorias também. Fica o de
**menor id**, a única escolha que todo aparelho faz igual sem conversar; o
outro sai com marca de exclusão. Passa para o que fica: as categorias
liberadas (a união, e quem tinha restrição continua restrito), a regra de
tempo e o fundo mais novos e, em cada aparelho, o que é só dele (apps
liberados, histórico, tempo extra do dia). A home aberta no perfil que saiu
troca sozinha para o que ficou.

Consequência de produto: dois filhos com o mesmo nome na mesma família
viram um só. O pai precisa diferenciar os nomes ("Ana" e "Ana Clara").

## 4. Para o Luis: Google Cloud (antes do primeiro teste no aparelho)

Sem isto, tocar em "Conectar ao Google" mostra "O Google recusou este app
(falta a configuração do Burrow no Google Cloud)". Mesmo roteiro do
AppAmamenta (seção 7.1 do plano dele), num projeto novo, porque o nome que
aparece na tela de permissão é o do projeto:

1. console.cloud.google.com, conta `luiskin2001@gmail.com` (a do Play
   Console): projeto novo **Burrow**.
2. APIs e serviços > Biblioteca > **Google Drive API** > Ativar.
3. Google Auth Platform:
   - Branding: nome **Burrow**, e-mail de suporte, **sem logo** (sem logo
     não há verificação de marca). Página inicial e política: o endereço da
     política de privacidade já usado no Play Console.
   - Público: **Externo**, e **Publicar em Produção**. Em "Teste" a
     autorização vence em cerca de 7 dias.
   - Acesso a dados: só `https://www.googleapis.com/auth/drive.appdata`
     (não sensível: sem verificação).
   - Clientes, tipo **Android**, pacote **`com.burrowkids.app`**, um por
     chave de assinatura:

     | Chave | SHA-1 |
     |---|---|
     | debug (este Mac) | `C2:C1:C8:72:85:D7:F7:DD:AC:D2:48:D4:A3:9F:94:08:E0:97:77:79` |
     | upload | quando a chave existir: `keytool -list -v -keystore ~/burrow-upload.jks -alias upload` (`/opt/homebrew/opt/openjdk@17/bin/keytool`) |
     | Play | Play Console > Integridade do app > Assinatura de apps: os SHA-1 de **todos** os certificados (clássico, pós-quântico e anteriores; ver a tabela abaixo) |

4. Nada disso vai no código: o Android confere pacote + SHA-1. O console
   avisa que um cliente novo leva de 5 minutos a algumas horas para valer.

### O que foi feito (17/12/2026)

| Item | Resultado |
|---|---|
| Projeto | "Burrow", ID `burrow-518101`, número 374685869842, na conta luiskin2001 (a mesma dos projetos Amamenta e AppEstetica) |
| Drive API | ativada |
| Branding | nome Burrow, **sem logo**; e-mail de suporte e contato do desenvolvedor: luiskin2001; página inicial e política: o Google Docs publicado da política (o mesmo do Play Console); domínio autorizado `google.com` (exigido pelo endereço `docs.google.com`) |
| Público | Externo, **Em produção** (a caixa da Política de Dados do Usuário das APIs do Google foi marcada pelo Luis) |
| Acesso a dados | só `https://www.googleapis.com/auth/drive.appdata`, não sensível: sem verificação |
| Cliente Android (debug) | "Burrow Android debug (Mac)", pacote `com.burrowkids.app`, SHA-1 de debug acima; ID `374685869842-jj7lkju4jf3a337gca7fi6k1bmqrumjs.apps.googleusercontent.com` |
| Clientes Android (Play) | três, todos com o pacote `com.burrowkids.app`, um para cada certificado que a Play mostra em Integridade do app > Assinatura de apps: "chave de assinatura" (clássica, em uso) `97:69:E2:C2:CB:BA:12:EC:CF:0A:42:AE:B5:A2:C5:D5:37:4C:F4:39`; "chave pós-quântica" `02:9E:E3:DA:1F:DF:27:DE:C1:A8:CA:53:0F:9A:B8:31:09:98:CF:D1`; "chave anterior" (29/11/2026, em "chaves de assinatura anteriores") `3E:4B:11:77:F5:EA:C9:C0:33:78:40:2F:D1:99:1B:5F:7D:1C:02:21`. Com rotação de chave, aparelhos antigos ainda recebem o app assinado pela chave anterior, por isso ela também entra |
| Cliente Android (upload) | só serve para o APK de release instalado direto (sem passar pela Play). Falta: depende da chave `~/burrow-upload.jks`, que o Luis cria com a senha dele |

A página inicial é a própria política porque o Burrow ainda não tem site.
Quando a ficha da Play estiver no ar, dá para trocar pela página da loja
(`play.google.com`, que já cabe no domínio autorizado).

## 5. Limites conhecidos

- **Fire TV não sincroniza pelo Drive.** Ela não tem os serviços do Google,
  e a escolha de conta do `google_sign_in` não abre. O cartão nem aparece
  lá (`MainActivity.temServicosDoGoogle`); a TV continua com a troca por QR.
  Para a TV entrar, o caminho é o fluxo de dispositivo do OAuth (código em
  google.com/device), que aceita `drive.appdata`, com um cliente do tipo
  "TVs e dispositivos de entrada limitada".
- **iOS e web:** o controle só nasce no Android. Cada um pede configuração
  própria do `google_sign_in` (cliente iOS com esquema de URL; cliente Web
  com origens autorizadas).
- **Relógio.** Vence o `atualizadoEm` mais novo, que vem do relógio do
  aparelho. Edições no mesmo registro em dois aparelhos com relógios
  desencontrados podem dar a vitória à mais velha. Linha com data mais de
  24 h no futuro é recusada (barreira do validador) e fica no Drive para os
  outros aparelhos.
- **Escritas que não carimbam `atualizadoEm` não viajam.** Aprovar e
  bloquear não carimbavam (corrigido no `Aprovador` nesta mudança, com
  teste). Ainda não carimbam: a atualização de título/aptidão ao recolar um
  link (`Importador`) e o título da fonte no sincronizador de canais. Toda
  escrita nova em tabela do catálogo precisa carimbar.
- **Esquema novo para tudo.** Subir o `schemaVersion` (até para uma tabela
  só local) faz os aparelhos com o app antigo pararem de sincronizar até
  atualizarem: é a regra do formato da troca. O esquema 15 (fundo) é um
  desses: os aparelhos precisam todos da versão nova.
- **Fotos de fundo trocadas ficam no Drive.** Quando a criança troca de
  foto, a velha continua no `appDataFolder` e na pasta dos fundos dos
  outros aparelhos. Ocupa espaço do pai, não aparece em lugar nenhum.
- **Apps liberados não viajam.** São pacotes instalados em cada aparelho:
  liberar o Minecraft no celular não o libera no tablet. O pai libera em
  cada aparelho.

## 6. Antes de publicar

- **Política de privacidade e Play Console (segurança dos dados):** o app
  passa a mandar o catálogo para o Google Drive do próprio pai, quando ele
  liga — e, desde o esquema 15, também a foto da galeria que a criança pôs
  de fundo. Declarar em "dados compartilhados/coletados" conforme o Play
  pede para dados que saem do aparelho (fotos incluídas), e citar a
  sincronização na política.
- O texto do "Sobre" (aba Ajustes) já diz que o catálogo pode ir para o
  Google Drive do pai.
- Permissões: o `androidx.credentials` traz `USE_BIOMETRIC` e
  `USE_FINGERPRINT`; o manifesto as tira com `tools:node="remove"`. Conferir
  no AAB final com `aapt2 dump badging`.
