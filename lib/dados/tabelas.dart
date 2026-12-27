import 'package:drift/drift.dart';

import 'enums.dart';

/// Colunas que todo registro de catálogo carrega — §4 e §14.
///
/// `atualizadoEm` é carimbado pelo SERVIDOR no push, nunca pelo aparelho:
/// relógios desencontrados entre aparelhos estragariam a ordem do pull.
///
/// `deletadoEm` existe porque exclusão precisa VIAJAR. Um `DELETE` de verdade
/// some da tabela e o pull dos outros aparelhos nunca fica sabendo — o vídeo
/// bloqueado continuaria visível na TV da avó.
mixin ColunasDeCatalogo on Table {
  DateTimeColumn get atualizadoEm => dateTime().nullable()();
  DateTimeColumn get deletadoEm => dateTime().nullable()();
}

/// Ids são texto, não inteiro auto-incremental.
///
/// Vários aparelhos criam registros offline e só depois empurram para o
/// servidor (§14). Com auto-incremento local, dois aparelhos gerariam o id 7
/// para vídeos diferentes e o sincronismo fundiria os dois.
mixin ChavePrimariaDeTexto on Table {
  TextColumn get id => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class Familias extends Table with ChavePrimariaDeTexto, ColunasDeCatalogo {
  TextColumn get nome => text()();
  DateTimeColumn get criadaEm => dateTime()();
}

@DataClassName('Responsavel')
class Responsaveis extends Table with ChavePrimariaDeTexto, ColunasDeCatalogo {
  TextColumn get familiaId => text().references(Familias, #id)();
  TextColumn get email => text().unique()();

  /// Hash argon2 (ou bcrypt). Nunca a senha.
  ///
  /// A versão anterior do projeto criava a conta por script de seed com a
  /// senha `mudar123` escrita no código e versionada. Isto aqui só recebe
  /// valor pela tela de primeiro acesso.
  TextColumn get senhaHash => text()();

  /// PIN de 4 dígitos, conferido LOCALMENTE (§5).
  ///
  /// Reabrir a área de pais no dia a dia não pode depender de rede.
  TextColumn get pinHash => text().nullable()();

  DateTimeColumn get criadoEm => dateTime()();
}

@DataClassName('PerfilDeCrianca')
class PerfisDeCrianca extends Table
    with ChavePrimariaDeTexto, ColunasDeCatalogo {
  TextColumn get familiaId => text().references(Familias, #id)();
  TextColumn get nome => text()();
  TextColumn get avatar => text().nullable()();
  TextColumn get corTema => text().nullable()();
  BoolColumn get ativo => boolean().withDefault(const Constant(true))();
}

class Fontes extends Table with ChavePrimariaDeTexto, ColunasDeCatalogo {
  TextColumn get familiaId => text().references(Familias, #id)();
  TextColumn get tipo => textEnum<TipoDeFonte>()();

  /// Para canal é o `UC…` canônico, nunca o handle.
  ///
  /// O RSS exige o id canônico, e resolvê-lo a partir de `/@nome` só é
  /// confiável por `rel="canonical"`. A regex alternativa que lê
  /// `"channelId":"UC…"` do HTML devolve um canal IRMÃO: medido,
  /// @GalinhaPintadinha resolveu para "Galinha Pintadinha Mini" e @MundoBita
  /// para "Mundo Bita en Español". Como o resultado fica gravado para sempre,
  /// o erro é silencioso e permanente.
  TextColumn get youtubeId => text()();

  TextColumn get urlOriginal => text()();
  TextColumn get titulo => text().nullable()();
  TextColumn get thumbUrl => text().nullable()();

  /// "Canal de confiança": o pai já disse sim a tudo que vier daqui.
  ///
  /// Ligado, upload novo pula "Novos dos canais" e vai direto para o
  /// pré-voo — que continua sendo o portão técnico. O vídeo nasce
  /// PENDENTE com [VideosDaFamilia.liberadoSozinho], nunca APROVADO: um
  /// aprovado com aptidão não verificada sumiria de todas as listas.
  BoolColumn get autoAprovar => boolean().withDefault(const Constant(false))();

  BoolColumn get ativo => boolean().withDefault(const Constant(true))();
  DateTimeColumn get ultimoSyncEm => dateTime().nullable()();

  /// ETag do feed, para mandar `If-None-Match` e receber `304` (§6.2).
  TextColumn get rssEtag => text().nullable()();

  DateTimeColumn get criadoEm => dateTime()();
}

/// Catálogo de metadados. **Não guarda permissão.**
///
/// Permissão mora em [VideosDaFamilia]. Colapsar as duas tabelas faz o
/// bloqueio de uma família valer para todas.
class Videos extends Table with ChavePrimariaDeTexto, ColunasDeCatalogo {
  TextColumn get youtubeId => text().unique()();
  TextColumn get titulo => text()();

  /// Aceite `*.ytimg.com` em qualquer allowlist de host.
  ///
  /// O RSS distribui as thumbs entre subdomínios: num feed medido as imagens
  /// vieram de `i1`, `i2`, `i3` e `i4.ytimg.com`, e nenhuma de `i.ytimg.com`.
  TextColumn get thumbUrl => text()();

  /// Preenchida pelo PRÉ-VOO, no aparelho do pai.
  ///
  /// Nenhuma fonte pública informa duração, e a suposição inicial era colher
  /// do player na primeira reprodução — o que só acontece no aparelho da
  /// criança, que tem token só-leitura. Mas `getDuration()` já responde com o
  /// vídeo apenas em cue: a duração chega junto da aprovação, num aparelho
  /// que pode escrever. Medido correto em 7 de 7 vídeos.
  IntColumn get duracaoSeg => integer().nullable()();

  TextColumn get canalId => text().nullable()();
  TextColumn get canalTitulo => text().nullable()();
  DateTimeColumn get publicadoEm => dateTime().nullable()();

  TextColumn get aptidao =>
      textEnum<Aptidao>().withDefault(Constant(Aptidao.naoVerificado.name))();

  TextColumn get motivoInapto => text().nullable()();
  DateTimeColumn get ultimaCheckEm => dateTime().nullable()();
}

/// **É aqui que mora a permissão.**
@DataClassName('VideoDaFamilia')
class VideosDaFamilia extends Table
    with ChavePrimariaDeTexto, ColunasDeCatalogo {
  TextColumn get familiaId => text().references(Familias, #id)();
  TextColumn get videoId => text().references(Videos, #id)();
  TextColumn get estado => textEnum<EstadoDoVideo>()();
  TextColumn get origemFonteId => text().nullable().references(Fontes, #id)();

  /// Entrou por um canal de confiança ([Fontes.autoAprovar]), sem um "sim"
  /// do pai a este vídeo em particular.
  ///
  /// Fica gravado depois da aprovação de propósito: é o que deixa o pai
  /// rever, em "Liberados", o que chegou às crianças sem ele olhar.
  BoolColumn get liberadoSozinho =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get aprovadoEm => dateTime().nullable()();
  DateTimeColumn get criadoEm => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {familiaId, videoId},
  ];
}

/// Preserva a ordem original da playlist.
@DataClassName('VideoDaFonte')
class VideosDaFonte extends Table with ColunasDeCatalogo {
  TextColumn get fonteId => text().references(Fontes, #id)();
  TextColumn get videoId => text().references(Videos, #id)();
  IntColumn get posicao => integer()();

  @override
  Set<Column> get primaryKey => {fonteId, videoId};
}

@DataClassName('Colecao')
class Colecoes extends Table with ChavePrimariaDeTexto, ColunasDeCatalogo {
  TextColumn get familiaId => text().references(Familias, #id)();
  TextColumn get nome => text()();
  TextColumn get icone => text().nullable()();
  IntColumn get ordem => integer().withDefault(const Constant(0))();

  /// Rodízio: quantos vídeos ficam à vista por vez. `null` = sem rodízio.
  ///
  /// Só a configuração mora aqui — a prateleira da semana é CALCULADA
  /// (`lib/dados/rodizio.dart`), para todo aparelho chegar ao mesmo
  /// resultado sem sincronizar estado nenhum. É acordo da família, como
  /// [RegrasDeTempo], e viaja na troca de catálogo.
  IntColumn get rodizioPorVez => integer().nullable()();

  /// Dia da troca, 0 = domingo (mesma convenção de `diasSemana`).
  IntColumn get rodizioDia => integer().withDefault(const Constant(1))();

  /// Início do ciclo. "Trocar agora" recua uma semana daqui.
  DateTimeColumn get rodizioDesde => dateTime().nullable()();
}

@DataClassName('ItemDaColecao')
class ItensDaColecao extends Table with ColunasDeCatalogo {
  TextColumn get colecaoId => text().references(Colecoes, #id)();
  TextColumn get videoId => text().references(Videos, #id)();
  IntColumn get ordem => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {colecaoId, videoId};
}

/// Coleções liberadas para um perfil.
///
/// Perfil SEM nenhuma linha aqui vê tudo que está aprovado. É ausência de
/// restrição, não ausência de acesso.
@DataClassName('AcessoDoPerfil')
class AcessosDoPerfil extends Table with ColunasDeCatalogo {
  TextColumn get perfilId => text().references(PerfisDeCrianca, #id)();
  TextColumn get colecaoId => text().references(Colecoes, #id)();

  @override
  Set<Column> get primaryKey => {perfilId, colecaoId};
}

@DataClassName('RegraDeTempo')
class RegrasDeTempo extends Table with ChavePrimariaDeTexto, ColunasDeCatalogo {
  TextColumn get perfilId => text().unique().references(PerfisDeCrianca, #id)();
  IntColumn get minutosPorDia => integer().nullable()();
  IntColumn get horaInicio => integer().nullable()();
  IntColumn get horaFim => integer().nullable()();

  /// CSV "0,1,2,3,4,5,6", 0 = domingo. SQLite não tem tipo array.
  TextColumn get diasSemana =>
      text().withDefault(const Constant('0,1,2,3,4,5,6'))();

  /// Quantos vídeos seguidos a fila toca antes de pedir uma pausa. `null` =
  /// a fila não para sozinha.
  ///
  /// Não é limite de tempo e não passa pela `PoliticaDeTempo`: não bloqueia
  /// nada, só encerra a sessão em curso e devolve a criança à home. Existe
  /// porque a fila roda em loop, e um perfil sem limite diário assistia
  /// para sempre sem nunca ver uma pausa.
  IntColumn get videosPorSessao => integer().nullable()();
}

/// Histórico de reprodução. **Local ao aparelho — não sincroniza** (§3).
///
/// O índice não é otimização especulativa: o contador de tempo de tela soma
/// `segundosAssistidos` do dia a cada 10 segundos enquanto o vídeo roda, e
/// essa consulta filtra exatamente por `(perfilId, iniciadoEm)`. Sem ele, a
/// varredura cresce com o histórico inteiro do aparelho — que nunca é podado.
@TableIndex(
  name: 'idx_eventos_perfil_inicio',
  columns: {#perfilId, #iniciadoEm},
)
@DataClassName('EventoDeReproducao')
class EventosDeReproducao extends Table with ChavePrimariaDeTexto {
  TextColumn get perfilId => text().references(PerfisDeCrianca, #id)();
  TextColumn get videoId => text().references(Videos, #id)();
  DateTimeColumn get iniciadoEm => dateTime()();

  /// Tempo REALMENTE gasto, acumulado entre heartbeats. Alimenta o limite
  /// diário (§9).
  ///
  /// Precisa ser acumulado de tempo de parede, não lido de
  /// `getCurrentTime()`: arrastar a barra até o fim consumiria o dia inteiro
  /// de uma vez.
  IntColumn get segundosAssistidos =>
      integer().withDefault(const Constant(0))();

  /// Onde o vídeo parou. Alimenta o "Continuar assistindo" (§11.2).
  ///
  /// Campo SEPARADO de [segundosAssistidos] de propósito. São grandezas
  /// diferentes: quando a criança volta o vídeo, o tempo gasto cresce e a
  /// posição diminui. Um campo só serviria a um dos dois e quebraria o outro.
  IntColumn get posicaoSeg => integer().withDefault(const Constant(0))();

  BoolColumn get concluido => boolean().withDefault(const Constant(false))();
}

/// Tempo extra liberado pelo responsável com PIN, no momento em que o
/// limite do dia acabou — §9.
///
/// Sem `ColunasDeCatalogo` de propósito: é estado do dia NESTE aparelho,
/// irmão de [EventosDeReproducao], e não viaja na sincronização (§3). O
/// limite em si ([RegrasDeTempo]) é acordo da família e sincroniza; "hoje a
/// mãe liberou mais 15 minutos na TV da sala" não é.
///
/// Uma linha por concessão, não um contador acumulado: o pai que liberou
/// três vezes no mesmo dia precisa conseguir ver as três, senão a tela dele
/// mostra "+45 min" sem dizer que foram três cedidas seguidas.
@DataClassName('ExtraDeTempo')
class ExtrasDeTempo extends Table with ChavePrimariaDeTexto {
  TextColumn get perfilId => text().references(PerfisDeCrianca, #id)();

  /// Meia-noite local do dia a que o crédito pertence.
  ///
  /// Guardado já truncado, e não derivado de [concedidoEm] na consulta:
  /// é o mesmo recorte que a soma do consumo diário usa, e os dois PRECISAM
  /// concordar sobre onde um dia termina.
  DateTimeColumn get dia => dateTime()();

  IntColumn get minutos => integer()();
  DateTimeColumn get concedidoEm => dateTime()();
}

/// O tempo que a criança passou fora do Burrow: nos jogos, na câmera, na
/// galeria, ou onde chegou pelos apps recentes. Soma ao tempo de tela dos
/// vídeos, no mesmo limite do dia (§9) — quem conta é `ForaDoBurrow`.
///
/// Local ao aparelho, como [EventosDeReproducao]: o tempo que a criança
/// passou no tablet não é acordo da família, e não viaja.
///
/// Tabela à parte, e não linhas em [EventosDeReproducao]: lá cada linha
/// aponta para um vídeo, e alimenta o "Continuar assistindo" e o histórico.
@TableIndex(
  name: 'idx_usos_de_apps_perfil_inicio',
  columns: {#perfilId, #iniciadoEm},
)
@DataClassName('UsoDeApp')
class UsosDeApps extends Table with ChavePrimariaDeTexto {
  TextColumn get perfilId => text().references(PerfisDeCrianca, #id)();

  /// O app que o Burrow abriu. Nulo quando a criança saiu por outro caminho
  /// (os apps recentes, a cortina de notificações) e o Burrow não sabe para
  /// onde.
  TextColumn get pacote => text().nullable()();

  DateTimeColumn get iniciadoEm => dateTime()();

  /// Tempo com a tela ligada e desbloqueada, acumulado como o
  /// `segundosAssistidos` dos vídeos: incrementado em SQL a cada batida.
  IntColumn get segundos => integer().withDefault(const Constant(0))();
}

@DataClassName('RegistroDeSync')
class RegistrosDeSync extends Table with ChavePrimariaDeTexto {
  TextColumn get fonteId => text().references(Fontes, #id)();
  DateTimeColumn get iniciadoEm => dateTime()();
  DateTimeColumn get terminadoEm => dateTime().nullable()();
  IntColumn get novos => integer().withDefault(const Constant(0))();
  IntColumn get recusados => integer().withDefault(const Constant(0))();
  TextColumn get erro => text().nullable()();
}

/// Configuração local do aparelho — o PIN da área de pais.
///
/// Não é uma conta. §5 fixa a decisão: local é só PIN; e-mail e senha
/// existem exclusivamente na sincronização, para separar catálogos no
/// servidor. `id` é sempre a mesma string — no máximo uma linha, um PIN por
/// instalação.
class ConfiguracaoLocal extends Table with ChavePrimariaDeTexto {
  TextColumn get pinHash => text()();
  TextColumn get pinSalt => text()();
  DateTimeColumn get criadoEm => dateTime()();
}

/// Tentativas erradas na porta dos pais — §5.
///
/// Fica no banco, e não na memória do teclado, porque a memória do teclado
/// não protegia nada: a criança errava cinco vezes, voltava, dava os três
/// toques no coelho de novo e recebia um teclado novo, com o contador
/// zerado. Aqui o atraso sobrevive a fechar a tela e a matar o app.
///
/// Uma linha por [PortaDoPin]. Local ao aparelho, sem `ColunasDeCatalogo`:
/// errar o PIN na TV da sala não bloqueia o tablet.
@DataClassName('ContagemDeErros')
class TentativasDoPin extends Table {
  TextColumn get porta => textEnum<PortaDoPin>()();
  IntColumn get erros => integer().withDefault(const Constant(0))();

  /// Até quando a porta recusa tentativas. `null` = pode tentar agora.
  DateTimeColumn get bloqueadoAte => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {porta};
}

/// Ajustes que valem só para este aparelho, não para a família.
///
/// Esconder a barra do Android faz sentido no celular da sala e não no
/// tablet do pai: por isso fica aqui, sem `ColunasDeCatalogo`, e nunca
/// viaja na sincronização. No máximo uma linha, com id fixo.
@DataClassName('AjustesDoAparelhoData')
class AjustesDoAparelho extends Table with ChavePrimariaDeTexto {
  /// Barras de status e de navegação do Android escondidas no app inteiro.
  /// Vem ligado: a barra no meio da abertura e da home é o que motivou o
  /// ajuste. Um deslize na borda ainda traz a barra de volta por um instante.
  BoolColumn get esconderBarras =>
      boolean().withDefault(const Constant(true))();

  /// Até onde o volume de mídia pode subir enquanto um vídeo toca, em
  /// porcentagem do máximo do aparelho (10 a 90). `null` = sem limite.
  ///
  /// É do aparelho, não do perfil nem da família: 20% no alto-falante do
  /// celular e 20% na caixa de som da sala são volumes bem diferentes.
  IntColumn get volumeMaximo => integer().nullable()();

  /// Se o app se fixa na tela ao abrir, para a criança não sair dele
  /// sozinha (ver `TravaNoApp`). Vem desligado: fixar mostra uma pergunta
  /// do Android a cada abertura, e quem nunca pediu a trava não deve
  /// esbarrar nela.
  BoolColumn get travarNoApp => boolean().withDefault(const Constant(false))();

  /// Se segurar o cadeado dos Pais por um segundo trava e destrava o app
  /// na hora (ver `AtalhoDaTrava`). Vem ligado desde 19/12, a pedido do
  /// usuário: a criança não acha o gesto (um segundo inteiro no cadeado dos
  /// Pais), e destravar pede o PIN.
  ///
  /// O padrão só vale para quem instala agora: aparelhos de antes já têm
  /// `false` gravado na linha (ver `Banco.atalhoDaTrava`).
  BoolColumn get atalhoDaTrava =>
      boolean().withDefault(const Constant(true))();

  /// Se a criança pode pegar uma foto da galeria para o fundo da tela dela,
  /// na tela de temas, sem o PIN. Vem desligado: a galeria pode ter
  /// qualquer foto da família, e quem libera é o pai. Desligado, a foto
  /// continua possível, mas pede o PIN.
  ///
  /// Do aparelho, e não do perfil: a galeria é a deste aparelho.
  BoolColumn get galeriaLiberada =>
      boolean().withDefault(const Constant(false))();

  /// A língua do app neste aparelho, pelo `Lingua.codigo` ("pt", "es"...).
  /// `null` = o pai nunca escolheu, e vale a língua do aparelho.
  ///
  /// Do aparelho, e não da família: o tablet da criança pode falar inglês e
  /// o celular do pai, português.
  TextColumn get lingua => text().nullable()();
}

/// Os apps do aparelho que o pai liberou para um perfil: jogos, a câmera, a
/// galeria. Aparecem na home da criança, nas seções "Jogos" e "Fotos".
///
/// Local ao aparelho, sem `ColunasDeCatalogo`: os apps instalados no tablet
/// não são os da TV nem os do celular do pai, e um pacote liberado aqui não
/// quer dizer nada em outro aparelho. Por isso fica fora da troca de
/// catálogo e da sincronização.
///
/// Só o pacote fica guardado. Nome e ícone vêm do Android na hora de
/// mostrar, e um app desinstalado some da home sozinho.
@DataClassName('AppLiberado')
class AppsLiberados extends Table {
  TextColumn get perfilId => text().references(PerfisDeCrianca, #id)();
  TextColumn get pacote => text()();
  DateTimeColumn get liberadoEm => dateTime()();

  @override
  Set<Column> get primaryKey => {perfilId, pacote};
}

/// O fundo que a criança escolheu para a home dela: um dos temas do app
/// (`lib/kid/temas.dart`) ou uma foto da galeria. Sem linha, o cenário de
/// sempre.
///
/// Viaja, desde o esquema 15 (antes era local ao aparelho): o pai pediu o
/// mesmo fundo no celular e no tablet. É acordo do perfil, como a
/// [RegrasDeTempo], e vence a escolha mais nova. A linha leva só o NOME da
/// foto; o arquivo vai pelo Google Drive, ao lado do catálogo
/// (`lib/sincronia/rodada.dart`). Um aparelho sem o arquivo (a TV, ou antes
/// de a foto chegar) mostra o tema guardado ou o cenário de sempre.
@DataClassName('FundoDoPerfil')
class FundosDosPerfis extends Table with ColunasDeCatalogo {
  TextColumn get perfilId => text().references(PerfisDeCrianca, #id)();

  /// O id do tema escolhido. Nulo, o cenário de sempre.
  TextColumn get tema => text().nullable()();

  /// O nome do arquivo da foto da galeria, na pasta dos fundos
  /// (`FotosDeFundo`). Nulo, nenhuma foto guardada.
  ///
  /// Só o nome, nunca o caminho inteiro: no iOS a pasta do app muda de
  /// lugar a cada atualização, e um caminho gravado apontaria para o nada.
  ///
  /// Fica guardada mesmo quando a criança volta para um tema: a foto passa
  /// pelo PIN dos pais, e sem isto trocar de ideia uma vez custaria chamar
  /// um adulto de novo.
  TextColumn get foto => text().nullable()();

  /// A foto é o fundo em uso. Desligado, vale o [tema].
  BoolColumn get usaFoto => boolean().withDefault(const Constant(false))();

  DateTimeColumn get escolhidoEm => dateTime()();

  @override
  Set<Column> get primaryKey => {perfilId};
}
