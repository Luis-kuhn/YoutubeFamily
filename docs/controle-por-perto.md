# Controle por perto

Feito em 18/12/2026. O pai, pelo celular, **pausa** o tablet da criança (uma
tela de pausa cobre o app) e muda o **volume máximo** dele, sem levantar.
Não tem servidor nem conta, e não precisa de internet: os dois aparelhos se
falam direto quando estão perto. Se o pai está ouvindo o som alto, ele está
perto.

## 1. Decisões

| Decisão | Por quê |
|---|---|
| Sem servidor (descartado: Firebase) | Pedido do Luis. Sem conta nova, sem dado saindo do aparelho, sem custo. O que se perde: controlar de longe. |
| O pai manda um **estado**, não um comando | "Fique pausado com volume até 40%", nunca "abaixe 10%". Repetir não muda nada, e o tablet responde como ficou: o pai vê se chegou. |
| Volume = o **volume máximo** que já existe | O mesmo `LimiteDeVolume`/`TravaDeVolume.kt` dos ajustes. O que o pai muda de longe e o que muda no tablet são a mesma escolha. Ao mudar de longe, o tablet também vai para aquele volume na hora (o pai quer ouvir mais alto ou mais baixo já). |
| Pausa só com a tela de pausa | Decisão do Luis: sem mensagem do pai por enquanto. |
| Pausa gravada | Fechar o app ou reiniciar o tablet não tira a pausa. Sai pelo celular, ou no tablet segurando "Pais" e digitando o PIN. |
| **Dois meios**: rede local e Nearby | Decisão do Luis. A rede local não pede permissão nenhuma; o Nearby funciona sem rede em volta. |
| Nearby **só no Android 13+** | Antes dele o Nearby exige localização, e a política de Famílias da Play proíbe app só para crianças de pedir localização. As permissões de localização que a biblioteca traz são removidas no manifesto. No Android 10–12 fica só a rede local. |

## 2. Como funciona

**Pareamento (uma vez).** No tablet: área dos pais → aba Controle → "Deixar
um celular controlar este aparelho". No celular: área dos pais → aba Controle
→ "Parear um tablet" → escolher o tablet. Desde 18/12/2026 o painel mora
direto na aba Controle (antes era uma tela dentro de Ajustes), e o "Pausar"
de cada tablet pareado aparece assim que a aba abre. Os dois trocam chaves X25519 e
mostram o mesmo código de 6 dígitos. O adulto confere e toca em "Os números
batem" **no tablet**. Com alguém no meio da conversa os códigos não batem
(é a comparação numérica do Bluetooth). O tablet espera 2 minutos.

**Depois.** O celular procura o tablet, conecta e manda o estado assinado
com HMAC-SHA256, com uma sequência que só cresce. O tablet recusa quem não
está pareado, assinatura errada e sequência repetida (um pedido gravado e
reenviado). Aplica, grava e responde com o estado em que ficou, também
assinado.

**Meios:**
- *Rede local* (`lib/controle/rede_local.dart`): busca por UDP em broadcast
  na porta 47851 (para 255.255.255.255 e para o x.y.z.255 de cada rede do
  aparelho, que é o que chega pelo roteador do celular), conversa por TCP,
  um JSON por linha. Funciona também na Fire TV.
- *Nearby* (`lib/controle/nearby.dart` + `NearbyDoControle.kt`): Bluetooth e
  Wi-Fi direto, estratégia `P2P_STAR`. Pede "Dispositivos por perto"
  quando o adulto abre o pareamento.

O tablet só anuncia se algum celular o controla. O celular do pai não fica
respondendo à rede.

**"Atualiza lá".** A mesma conversa leva um pedido de sincronizar: o campo
`sincronizar: true` dentro da mensagem de estado, sem `desejado` (então nada
de pausa ou volume muda). O tablet dispara uma rodada do Google Drive e
responde `sincronia: true`; sem o Drive ligado, `false`. Um tablet com o app
de antes desta versão ignora o campo e responde sem ele, e o celular diz
que ele precisa do app novo. O pedido sai de três lugares:
- sozinho, depois de cada rodada do Drive do celular que enviou alguma
  coisa (o pai aprovou vídeos, mudou categoria), para todos os tablets
  pareados;
- no atalho "Atualizar aparelhos" da área dos pais, que sincroniza o Drive
  daqui e avisa todos;
- no botão "Atualizar vídeos" de cada tablet, na tela do controle por perto.

Só funciona se os dois aparelhos estiverem ligados ao mesmo Google Drive: o
controle por perto não leva o catálogo, só avisa o tablet de buscar.

## 3. Onde está

- `lib/controle/mensagens.dart`: o estado, os tipos de mensagem, a assinatura.
- `lib/controle/pareamento.dart`: X25519, a chave e o código.
- `lib/controle/guarda.dart`, `memoria.dart`: o que o aparelho lembra
  (`controle_por_perto.json`, fora do banco, fora da troca e do Drive).
- `lib/controle/meio.dart`: a interface dos meios.
- `lib/controle/receptor.dart`: o lado do tablet.
- `lib/controle/controle_do_pai.dart`: o lado do celular.
- `lib/controle/pausa_dos_pais.dart`: aplica a pausa e o volume.
- `lib/controle/controle_por_perto.dart`: liga tudo ao abrir o app.
- `lib/ui/tela_de_pausa.dart`: o que a criança vê (na camada da trava).
- `lib/telas/controle_por_perto.dart`: a tela dos ajustes, os dois lados.
- `test/controle_por_perto_test.dart`: dois aparelhos na mesma máquina, por
  sockets de verdade (inclui o pedido de sincronizar).

## 4. Limites e o que falta conferir

- **Rede local**: os dois no mesmo Wi-Fi, ou o tablet no roteador do
  celular do pai. Wi-Fi de visitante e de hotel costumam isolar os aparelhos
  ("isolamento de clientes"); aí só o Nearby.
- **Conferido no emulador (18/12)**, com o Mac fazendo o celular
  (`tool/controle/celular_de_teste_test.dart`, roteiro no topo do arquivo):
  pareamento com o mesmo código nos dois lados, a tela de pausa, o volume
  indo para 30% e voltando para 60%, a liberação. Foi ali que apareceu uma
  corrida: a pergunta de permissão do Android devolvia o app para a frente,
  e o "religar ao voltar" derrubava o anúncio do pareamento. Agora ligar e
  desligar passam por uma fila (`ReceptorDoControle._enfileirar`), com
  teste.
- **Ainda não testado em aparelho de verdade**: a busca pelo roteador do
  celular, o Nearby (o emulador não tem Bluetooth), a tela do lado do
  celular (a lista de tablets com os botões) e o "atualiza lá" com o Drive
  de verdade nos dois. Precisa de dois aparelhos.
- **Criança dentro de um jogo liberado** (Burrow como tela inicial): a pausa
  chega e fica gravada, mas só aparece quando ela volta ao Burrow. Trazer o
  Burrow para a frente sozinho esbarra no limite do Android 10+ para abrir
  tela em segundo plano.
- **App fechado ou em segundo plano**: sem o Burrow aberto o tablet não
  responde. Como tela inicial, ele está quase sempre aberto.
- **Bluetooth na política de Famílias**: a página da política
  (support.google.com/googleplay/android-developer/answer/9893335) limita a
  proibição de localização a apps "solely target children", e o Burrow não
  pede localização em versão nenhuma. Já a exigência do Companion Device
  Manager para Bluetooth está nas práticas de dados gerais, sem esse
  limite: pela redação, vale também para público misto (crianças e pais).
  O Nearby não passa pelo CDM. Risco na revisão; se a Play reclamar, o
  Nearby sai e fica a rede local, que não usa Bluetooth.
- **Volume**: aparelho de volume fixo (TV por HDMI) aceita o teto, mas o som
  não muda.
- **iOS**: o lado Dart funciona, mas o iOS não deixa app mudar o volume, e a
  rede local pede a permissão "Rede local". Não feito.
