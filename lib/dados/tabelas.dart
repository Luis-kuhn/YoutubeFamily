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

  /// Uploads novos entram aprovados, ou como pendentes de revisão.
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
}
