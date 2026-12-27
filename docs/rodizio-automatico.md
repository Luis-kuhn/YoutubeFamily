# Rodízio automático — poucos vídeos por vez, e os guardados voltam

Plano de projeto, e o que existe hoje. **Implementado** em 2026-11-21:
o cálculo da prateleira (`lib/dados/rodizio.dart`), o filtro na regra de
visibilidade, a etiqueta "🔄 Voltou!", a tela "🔄 Rodízio" de cada categoria
e o transporte na troca de catálogo, com `schemaVersion` 8. Testes:
`rodizio_test`, `rodizio_visibilidade_test`, `rodizio_troca_test` e
`rodizio_tela_test`. **Falta**: a validação com famílias (§7) e ver no
aparelho real.

**O que mudou do plano durante a implementação:**

- **Quem conta no ciclo é congelado no início da semana (§3.2).** O plano
  dizia que um vídeo novo deslocaria a janela "em no máximo uma posição".
  O teste mostrou que não: o início da janela é `k·n mod L`, e mudar `L`
  depois de algumas voltas desloca esse início por um valor qualquer. A
  prateleira inteira trocaria só porque o pai pôs um vídeo. Agora vídeo
  posto depois da troca não entra na conta até a próxima (aparece como
  recém-chegado), e vídeo tirado continua contando até a próxima (só não
  aparece).
- **A ordem do ciclo usa o `youtubeId`, não o id interno (§3.2).** O teste
  de ida e volta da troca mostrou a TV com 3 vídeos diferentes dos do
  tablet: o importador cria ids internos novos.
- **Carimbo no futuro conta como recém-chegado.** Um item que chega pela
  troca vindo de um aparelho com o relógio adiantado não seria membro do
  ciclo nem recém-chegado, e sumiria.
- **`schemaVersion` 8, não 7.** A 7 ficou com o "canal de confiança"
  (`VideosDaFamilia.liberadoSozinho`), feito em paralelo.
- **Chaves planas na troca** (`rodizioPorVez`, `rodizioDia`,
  `rodizioDesde`), e não um objeto `rodizio`: o validador confere escalares
  campo a campo, e objeto aninhado é recusado de propósito.
- **App antigo não lê o arquivo novo**, ao contrário do que §4.2 dizia: o
  cabeçalho leva o `schemaVersion`, e quem lê até 7 recusa o arquivo com
  "Atualize o app". É o comportamento de qualquer mudança de schema.
- **Tela própria em vez de bloco na linha da categoria (§5.1)**: botão
  "🔄 Rodízio" na linha abre a tela. São quatro grupos de botões, e uma
  linha que cresce para baixo embaralharia a travessia do controle nas
  linhas seguintes.

**O que resolve.** O rodízio de brinquedos funciona porque a criança enjoa
menos do que tem à vista quando o resto descansa, e o que volta da caixa
parece novo. O roteiro 47 ensina a fazer isso à mão: mover vídeos para uma
categoria escondida e trazê-los de volta semanas depois. Ninguém mantém isso
toda semana. E, como §1 mostra, o truque manual nem sempre esconde o vídeo.

**A proposta.** Cada categoria ganha uma opção: "Mostrar 8 de cada vez,
trocar toda segunda". O app escolhe quais ficam na prateleira, troca sozinho
no dia marcado, e os que voltam chegam com a etiqueta "🔄 Voltou!".

---

## 1. Por que o truque do roteiro 47 falha

O roteiro diz que "categoria sem acesso = guardado". Pela regra de
visibilidade (`Banco.idsVisiveis`, §8), isso só vale num caso:

| Perfil | Vídeo movido para "📦 Guardados" (sem acesso) | Resultado |
|---|---|---|
| **Sem nenhuma linha** em `AcessosDoPerfil` | — | **Continua visível.** Perfil sem restrição vê tudo que está aprovado. |
| Com restrição | e o vídeo **também** está numa categoria liberada | **Continua visível**, liberado pela outra categoria. |
| Com restrição | e só está em "Guardados" | Some, como esperado. |

Para o truque funcionar, o pai precisa restringir o perfil. Só que perfil
restrito deixa de ver todo vídeo **sem categoria**: o "✨ Recomendados pra
você" esvazia. O pai que segue o roteiro ao pé da letra, com um perfil sem
restrição (o padrão), não esconde nada e não percebe.

Isso é um motivo a mais para o rodízio morar no app. **Também pede correção
no roteiro 47 antes de gravar.** Ele deve usar o rodízio automático ou avisar
"libere as categorias do perfil antes".

---

## 2. A regra que não pode quebrar

**O rodízio só tira vídeos de vista. Nunca põe.** Ele roda *depois* da regra
de visibilidade da §8, como mais um filtro, e só diminui o conjunto.

- Vídeo bloqueado, pendente, inapto ou excluído **não entra na conta do
  rodízio**. Ele não ocupa vaga na prateleira nem volta como "🔄 Voltou!".
- Um vídeo guardado no rodízio tem que sumir **de todo lugar**: home,
  "✨ Recomendados", busca, fila do próximo e "Continuar assistindo". Se
  sumisse só da linha da categoria, cairia em "Recomendados", porque
  `_semColecao` em `home_crianca.dart` pega exatamente o que nenhuma linha
  mostrou. Então o filtro mora em `idsVisiveis` e não na tela, como manda a
  §8: nenhuma tela monta consulta própria.

---

## 3. Como o app decide quem fica na prateleira

### 3.1 Sem estado: a semana define a prateleira

A prateleira da semana é **calculada**, não gravada. Ela sai de quatro
coisas: a configuração da categoria, os itens dela, a data de hoje e uma
ordem fixa por vídeo. Não existe tabela "quem está na prateleira".

Por que assim:

- **Todos os aparelhos concordam sem sincronizar nada além da
  configuração.** A TV da avó, que só recebe o catálogo pela troca, mostra os
  mesmos 8 vídeos que o tablet da sala.
- Funciona offline, e nenhum aparelho precisa "virar a semana".
- Não há estado que possa ficar velho, travar ou divergir.

### 3.2 O cálculo

Para uma categoria com `porVez = n` e dia de troca `d` (0 = domingo):

1. **Elegíveis:** os itens da categoria cujo vídeo está aprovado e `ok`
   *na família* (sem o filtro por perfil). Se a lista dependesse do perfil,
   cada filho veria uma prateleira diferente na mesma categoria.
2. **Ordem do ciclo:** os elegíveis ordenados por
   `sha1(colecaoId + youtubeId)`. Tem que ser o `youtubeId`: o id interno do
   vídeo é outro em cada aparelho, porque o importador da troca cria o seu.
   O teste de ida e volta pegou isso, com a TV montando outra prateleira. Não serve a `ordem` do item: hoje
   `porNaColecao` grava todos com `ordem` 0. Também não serve o
   `String.hashCode`, que não tem garantia de ser igual entre plataformas.
   `crypto` já é dependência, por causa da troca.
3. **Número da semana:** `k` é a quantidade de dias `d` entre o início do
   ciclo (`rodizioDesde`) e `agora`, contados no horário local.
4. **Prateleira:** as posições `[k·n, k·n + n)` da ordem do ciclo, com volta
   ao começo (módulo `L`, o total de elegíveis).
5. **Recém-chegados:** item posto na categoria nos últimos 7 dias
   (`ItensDaColecao.atualizadoEm`) **sempre aparece**, mesmo acima de `n`. O
   pai que acabou de adicionar um vídeo precisa vê-lo. Se o vídeo esperasse a
   vez dele no ciclo, o pai concluiria que não funcionou.
6. **"🔄 Voltou!":** vídeo que está na prateleira em `k`, não estava em `k−1`
   e já esteve em alguma semana anterior. Também é calculado, nada é
   gravado.

Quando `L ≤ n`, tudo aparece e o rodízio fica parado. A tela do pai mostra:
"Tem 6 vídeos — o rodízio começa quando passar de 8".

**Efeito colateral aceito.** Um vídeo novo entra no meio da ordem do ciclo,
então a janela pode deslocar uma posição: um vídeo sai e outro entra no meio
da semana. É uma troca por vídeo adicionado, e os recém-chegados do passo 5
ficam à vista de qualquer jeito.

### 3.3 Vídeo em mais de uma categoria

Um vídeo fica guardado para um perfil **só se** está descansando em pelo
menos uma categoria com rodízio **e** não está à vista em nenhuma outra
categoria que vale para esse perfil. Para um perfil restrito, valem as
categorias liberadas para ele; para um perfil sem restrição, valem todas.
Basta aparecer em uma categoria para o vídeo continuar visível. Nas linhas,
cada categoria mostra só os vídeos que estão na prateleira dela.

Vídeo sem nenhuma categoria nunca entra no rodízio.

---

## 4. Dados

### 4.1 Três colunas em `Colecoes` (schemaVersion 8)

```dart
/// Quantos vídeos ficam à vista por vez. `null` = sem rodízio.
IntColumn get rodizioPorVez => integer().nullable()();

/// Dia da troca, 0 = domingo. Padrão segunda.
IntColumn get rodizioDia => integer().withDefault(const Constant(1))();

/// Início do ciclo. É o que o "Trocar agora" mexe (§5.2).
DateTimeColumn get rodizioDesde => dateTime().nullable()();
```

A migração é `if (de < 8) { addColumn × 3 }`, no mesmo padrão da v5.

As colunas são da categoria, então sincronizam (`ColunasDeCatalogo`): o
rodízio é um acordo da família, como `RegrasDeTempo`.

### 4.2 Troca de catálogo

`RegistroDeColecao` ganha `rodizioPorVez`, `rodizioDia` e `rodizioDesde`,
só quando a categoria tem rodízio: o arquivo de quem não usa o recurso fica
igual ao de antes. Um app antigo recusa o arquivo inteiro pelo
`schemaVersion` do cabeçalho. O teste de ida e volta da troca precisa cobrir a
chave nova. Valores absurdos são recusados pelo validador, como `ordem`:
`porVez` vai de 1 a 500 e `dia` de 0 a 6.

### 4.3 Uma função pura, sem banco

```dart
// lib/dados/rodizio.dart
class Prateleira {
  final Set<String> aVista;     // videoIds
  final Set<String> voltaram;   // subconjunto de aVista
  final DateTime proximaTroca;
}

Prateleira calcularPrateleira({
  required String colecaoId,
  required List<ItemElegivel> itens, // videoId + adicionadoEm
  required int porVez,
  required int dia,
  required DateTime desde,
  required DateTime agora,           // nunca DateTime.now() aqui dentro
});
```

`agora` é **obrigatório** na função pura e entra como `{DateTime? agora}` em
todo o caminho, de `idsVisiveis` à home. É o idioma de `situacaoDeTempo`. Um
método do `Banco` que lê `DateTime.now()` por dentro, testado com relógio
fixo, passa hoje e quebra semanas depois. Isso já aconteceu neste projeto com
`definirRegraDeTempo` e a troca de catálogo.

---

## 5. Telas

### 5.1 Na categoria (área de pais, `colecoes.dart`)

Abaixo do nome da categoria aparece um bloco "🔄 Rodízio":

- Um interruptor "Mostrar poucos de cada vez".
- Quando ligado, três escolhas: "Quantos à vista: 4 · 6 · **8** · 12", com
  botões em vez de campo numérico, para funcionar no controle remoto, e
  "Trocar toda: dom … **seg** … sáb".
- Um resumo: "**8 na prateleira** esta semana · 14 guardados · próxima troca
  segunda, 24/11".
- A lista de vídeos ganha uma etiqueta discreta por item: "à vista",
  "guardado — volta em ~2 semanas" ou "novo, fica à vista até 28/11".
- O botão "Trocar agora", para o dia em que a criança enjoou na quarta-feira.

Todos os controles usam `BotaoFocavel`.

### 5.2 "Trocar agora" sem estado

Recuar `rodizioDesde` uma semana avança `k` em 1, e a prateleira seguinte
aparece na hora. Continua determinístico e sincroniza como qualquer edição
de categoria.

### 5.3 Para a criança

- A linha da categoria mostra só a prateleira. Nada indica que existem vídeos
  guardados: a criança não deve ter uma fila de "o que falta".
- Na semana da volta, o card tem a etiqueta **"🔄 Voltou!"**, no mesmo lugar
  e estilo que um "🆕" teria.
- Se a troca acontece com um vídeo tocando, ele toca até o fim. A home
  recalcula quando a criança volta, como já faz hoje em `_abrirVideo`.

### 5.4 "Continuar assistindo"

O vídeo guardado sai junto. É o mesmo princípio da §8, de que tudo filtra
contra o conjunto visível. O histórico não é apagado: quando o vídeo voltar,
o "Continuar" volta com ele, na mesma posição.

*Alternativa considerada e descartada por enquanto:* segurar à vista o vídeo
começado e não terminado. Isso abre uma exceção na regra única de
visibilidade, e o benefício é pequeno (um vídeo, uma vez por semana). Se as
famílias reclamarem na validação (§7), revemos.

---

## 6. Testes

**Função pura (`rodizio_test.dart`):**
- A prateleira tem `n` itens, e com `L ≤ n` tem todos.
- As semanas `k` e `k+1` não se repetem enquanto `L ≥ 2n`.
- Em `⌈L/n⌉` semanas, todo elegível passa pela prateleira.
- O dia da troca é respeitado: domingo 23h59 ainda é `k`, segunda 00h00 já
  é `k+1`, sempre no horário local.
- O mesmo resultado sai em duas chamadas, e para listas de entrada em ordem
  diferente.
- O recém-chegado aparece acima de `n` e deixa de ser extra depois de 7
  dias.
- "🔄 Voltou!" só marca quem já esteve na prateleira antes, nunca um vídeo
  na primeira passagem.
- "Trocar agora" (recuar `desde` 7 dias) é igual a `k+1`.

**Visibilidade (`banco` / §8):**
- Um vídeo guardado some de `idsVisiveis`, e com isso de "Recomendados", da
  busca e de "Continuar assistindo".
- Um vídeo guardado em C1 e à vista em C2 continua visível e aparece só na
  linha de C2.
- Perfil restrito: um vídeo guardado em C1 e presente em C3, não liberada
  para o perfil, fica escondido.
- Um vídeo bloqueado dentro de uma categoria com rodízio não ocupa vaga.
- **A regra-chave:** o conjunto com rodízio é sempre um subconjunto do
  conjunto sem rodízio, para qualquer `agora`. É um teste de propriedade
  sobre algumas semanas.

**Troca de catálogo:** a ida e volta preserva `rodizio`; um arquivo sem a
chave importa como sem rodízio; `porVez: 0` ou `dia: 9` é recusado com o
número da linha.

**Tela:** o interruptor liga e desliga, o resumo mostra os números certos, e
o controle remoto alcança os quatro grupos de botões, no mesmo padrão de
`foco_area_de_pais_test.dart`.

---

## 7. Validar antes de programar tudo

A ideia original sugeria testar com 3 famílias fazendo à mão. Com o defeito
da §1, o "à mão" precisa ser o jeito que funciona:

1. **Preparo (10 min por família):** um perfil restrito, todas as categorias
   liberadas menos "📦 Guardados", e vídeos sem categoria postos numa
   categoria "Diversos".
2. **Duas semanas de linha de base**, sem rodízio. **Três semanas com
   rodízio manual**: toda segunda, o pai move os vídeos seguindo uma lista
   que nós mandamos, gerada pelo cálculo da §3.2.
3. **Medir:**
   - **pedidos de "vídeo novo":** o pai anota num diário de uma linha por
     dia;
   - **repetição:** sai do histórico local (`EventosDeReproducao`, que já
     existe), como a fração das reproduções do dia que foram de um vídeo já
     visto naquela semana;
   - **o "🔄 Voltou!" funciona?** Uma pergunta ao fim: "quando um vídeo
     voltou, ela reagiu como novidade?".
4. **Critério para seguir:** queda perceptível nos pedidos em 2 das 3
   famílias, e nenhuma família desistindo do trabalho manual antes da
   terceira semana. Se desistirem, é sinal de que o automático vale ainda
   mais, mas confirme se é o trabalho que as afastou ou o efeito.

**Mais barato ainda, e já com o código:** implementar só §3 e §4.3, a função
pura e o filtro, atrás de uma constante, sem a tela da §5.1. Ligar por
categoria direto no banco de teste de uma família voluntária. É cerca de 1/3
do esforço total e responde se a criança nota a diferença.

---

## 8. Ordem de implementação

1. `lib/dados/rodizio.dart`, a função pura, e os testes dela.
2. Colunas, migração v7 e regenerar o Drift (`build_runner` com
   `--force-jit`).
3. `idsVisiveis(perfilId, {required agora})` e `colecoesComVideos` aplicando
   a prateleira, com os testes de visibilidade e o de subconjunto.
4. A etiqueta "🔄 Voltou!" no `video_card.dart`.
5. O bloco "🔄 Rodízio" em `colecoes.dart` e o teste de foco.
6. A troca de catálogo: `formato.dart`, exportador, validador e importador.
7. O roteiro 47: trocar a cena 3 pelo interruptor do rodízio.

**Esforço:** M. A parte delicada é o passo 3: mexer na regra única de
visibilidade exige os testes de subconjunto antes de qualquer tela.

## 9. Em aberto

- **"Fixar" um vídeo,** o favorito do momento que nunca sai da prateleira.
  Fica fácil depois (um booleano no item, sempre à vista e fora da conta
  `n`), mas só se a validação mostrar que o pai sente falta.
- **Relógio errado no Fire Stick:** o aparelho com a data errada calcula
  outra semana. É a mesma dependência que o limite de tempo diário já tem,
  então não piora nada, mas vale um teste no aparelho real (só com
  autorização).
- Rodízio por perfil, com um filho em 8 vídeos e outro em 12. Por ora não:
  dobra a configuração, e a categoria é o nível em que o pai já pensa.
