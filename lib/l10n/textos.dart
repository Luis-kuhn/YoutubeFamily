import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'textos_ar.dart';
import 'textos_en.dart';
import 'textos_es.dart';
import 'textos_hi.dart';
import 'textos_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Textos
/// returned by `Textos.of(context)`.
///
/// Applications need to include `Textos.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/textos.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Textos.localizationsDelegates,
///   supportedLocales: Textos.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Textos.supportedLocales
/// property.
abstract class Textos {
  Textos(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Textos? of(BuildContext context) {
    return Localizations.of<Textos>(context, Textos);
  }

  static const LocalizationsDelegate<Textos> delegate = _TextosDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
    Locale('en', 'US'),
    Locale('es'),
    Locale('hi'),
    Locale('pt'),
  ];

  /// No description provided for @comumSair.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get comumSair;

  /// No description provided for @comumPronto.
  ///
  /// In pt, this message translates to:
  /// **'Pronto'**
  String get comumPronto;

  /// No description provided for @comumDesligado.
  ///
  /// In pt, this message translates to:
  /// **'Desligado'**
  String get comumDesligado;

  /// No description provided for @paisTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Área dos pais'**
  String get paisTitulo;

  /// No description provided for @paisAbaVideos.
  ///
  /// In pt, this message translates to:
  /// **'Vídeos'**
  String get paisAbaVideos;

  /// No description provided for @paisAbaCriancas.
  ///
  /// In pt, this message translates to:
  /// **'Crianças'**
  String get paisAbaCriancas;

  /// No description provided for @paisAbaControle.
  ///
  /// In pt, this message translates to:
  /// **'Controle'**
  String get paisAbaControle;

  /// No description provided for @paisAbaSincronizar.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizar'**
  String get paisAbaSincronizar;

  /// No description provided for @paisAbaAjustes.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes'**
  String get paisAbaAjustes;

  /// No description provided for @paisAbaVideosDescricao.
  ///
  /// In pt, this message translates to:
  /// **'O que as crianças podem assistir'**
  String get paisAbaVideosDescricao;

  /// No description provided for @paisAbaCriancasDescricao.
  ///
  /// In pt, this message translates to:
  /// **'O histórico, o tempo de tela e os apps de cada criança'**
  String get paisAbaCriancasDescricao;

  /// No description provided for @paisAbaControleDescricao.
  ///
  /// In pt, this message translates to:
  /// **'Os tablets da família, daqui do celular'**
  String get paisAbaControleDescricao;

  /// No description provided for @paisAbaSincronizarDescricao.
  ///
  /// In pt, this message translates to:
  /// **'O mesmo catálogo em todos os aparelhos da família'**
  String get paisAbaSincronizarDescricao;

  /// No description provided for @paisAbaAjustesDescricao.
  ///
  /// In pt, this message translates to:
  /// **'A língua do app, o PIN e o passo a passo'**
  String get paisAbaAjustesDescricao;

  /// No description provided for @paisAndroidNaoAbriuLoja.
  ///
  /// In pt, this message translates to:
  /// **'O Android não abriu a Play Store.'**
  String get paisAndroidNaoAbriuLoja;

  /// No description provided for @paisAndroidNaoAbriuAjustes.
  ///
  /// In pt, this message translates to:
  /// **'O Android não abriu os ajustes.'**
  String get paisAndroidNaoAbriuAjustes;

  /// No description provided for @paisLendoLinks.
  ///
  /// In pt, this message translates to:
  /// **'Lendo os links…'**
  String get paisLendoLinks;

  /// No description provided for @paisLendoLinksContagem.
  ///
  /// In pt, this message translates to:
  /// **'Lendo os links… ({lidos})'**
  String paisLendoLinksContagem(Object lidos);

  /// No description provided for @paisSeguindoFonte.
  ///
  /// In pt, this message translates to:
  /// **'Seguindo canal ou playlist…'**
  String get paisSeguindoFonte;

  /// No description provided for @paisLinksAdicionados.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 link adicionado.} other{{n} links adicionados.}}'**
  String paisLinksAdicionados(int n);

  /// No description provided for @paisLinksRecusados.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 não deu certo.} other{{n} não deram certo.}}'**
  String paisLinksRecusados(int n);

  /// No description provided for @paisFontesSeguidas.
  ///
  /// In pt, this message translates to:
  /// **'{seguidos, plural, =1{1 canal ou playlist seguido} other{{seguidos} canais ou playlists seguidos}} — {novos, plural, =0{nenhum vídeo esperando você em \"Novos dos canais\".} =1{1 vídeo esperando você em \"Novos dos canais\".} other{{novos} vídeos esperando você em \"Novos dos canais\".}}'**
  String paisFontesSeguidas(int seguidos, int novos);

  /// No description provided for @paisLiberadosSozinhosContagem.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 vídeo de canal de confiança liberado sozinho.} other{{n} vídeos de canal de confiança liberados sozinhos.}}'**
  String paisLiberadosSozinhosContagem(int n);

  /// No description provided for @paisCanaisNaoEncontrados.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 canal não foi encontrado.} other{{n} canais não foram encontrados.}}'**
  String paisCanaisNaoEncontrados(int n);

  /// No description provided for @paisProcurandoNoCanal.
  ///
  /// In pt, this message translates to:
  /// **'Procurando vídeos novos no canal…'**
  String get paisProcurandoNoCanal;

  /// No description provided for @paisProcurandoNosCanais.
  ///
  /// In pt, this message translates to:
  /// **'Procurando vídeos novos nos canais ({atual} de {total})…'**
  String paisProcurandoNosCanais(Object atual, Object total);

  /// No description provided for @paisYoutubeFalhouCanais.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para falar com o YouTube agora — os canais tentam de novo da próxima vez que você abrir esta tela.'**
  String get paisYoutubeFalhouCanais;

  /// No description provided for @paisChegaramVideosNovos.
  ///
  /// In pt, this message translates to:
  /// **'Chegaram vídeos novos dos canais.'**
  String get paisChegaramVideosNovos;

  /// No description provided for @paisVerificandoContagem.
  ///
  /// In pt, this message translates to:
  /// **'Verificando {atual} de {total}…'**
  String paisVerificandoContagem(Object atual, Object total);

  /// No description provided for @paisVerificandoVideo.
  ///
  /// In pt, this message translates to:
  /// **'Verificando \"{titulo}\"…'**
  String paisVerificandoVideo(Object titulo);

  /// No description provided for @paisVideoSemEmbed.
  ///
  /// In pt, this message translates to:
  /// **'Esse vídeo não pode tocar fora do YouTube — ficou em \"Não foi possível\".'**
  String get paisVideoSemEmbed;

  /// No description provided for @paisNaoConfirmouTente.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para confirmar agora (rede ou limite do YouTube). Tente liberar de novo daqui a pouco.'**
  String get paisNaoConfirmouTente;

  /// No description provided for @paisEsteCanal.
  ///
  /// In pt, this message translates to:
  /// **'este canal'**
  String get paisEsteCanal;

  /// No description provided for @paisConfiancaLigada.
  ///
  /// In pt, this message translates to:
  /// **'O que chegar de \"{nome}\" vai direto para as crianças, depois do teste técnico. Você vê esses vídeos em \"Liberados\", marcados como \"liberado sozinho\".'**
  String paisConfiancaLigada(Object nome);

  /// No description provided for @paisConfiancaDesligada.
  ///
  /// In pt, this message translates to:
  /// **'O que chegar de \"{nome}\" volta a esperar você em \"Novos dos canais\".'**
  String paisConfiancaDesligada(Object nome);

  /// No description provided for @paisNadaCopiado.
  ///
  /// In pt, this message translates to:
  /// **'Não há nada copiado. Copie o link no YouTube e toque em Colar.'**
  String get paisNadaCopiado;

  /// No description provided for @paisNovosDosCanais.
  ///
  /// In pt, this message translates to:
  /// **'Novos dos canais'**
  String get paisNovosDosCanais;

  /// No description provided for @paisNovosDosCanaisExplicacao.
  ///
  /// In pt, this message translates to:
  /// **'Chegaram dos canais que você segue. Nada aparece para as crianças antes de você liberar.'**
  String get paisNovosDosCanaisExplicacao;

  /// No description provided for @paisLiberar.
  ///
  /// In pt, this message translates to:
  /// **'Liberar'**
  String get paisLiberar;

  /// No description provided for @paisBloquear.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear'**
  String get paisBloquear;

  /// No description provided for @paisAindaVerificando.
  ///
  /// In pt, this message translates to:
  /// **'Ainda verificando'**
  String get paisAindaVerificando;

  /// No description provided for @paisAindaVerificandoExplicacao.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para confirmar agora (rede ou limite do YouTube). Não é reprovação — dá para tentar de novo.'**
  String get paisAindaVerificandoExplicacao;

  /// No description provided for @paisVerificarDeNovo.
  ///
  /// In pt, this message translates to:
  /// **'Verificar de novo'**
  String get paisVerificarDeNovo;

  /// No description provided for @paisLiberados.
  ///
  /// In pt, this message translates to:
  /// **'Liberados'**
  String get paisLiberados;

  /// No description provided for @paisLiberadosVazio.
  ///
  /// In pt, this message translates to:
  /// **'Nada liberado ainda — cole um link aí em cima.'**
  String get paisLiberadosVazio;

  /// No description provided for @paisLiberadosExplicacao.
  ///
  /// In pt, this message translates to:
  /// **'É o que as crianças veem. Em \"Categorias\" você escolhe em que prateleira da tela delas cada vídeo aparece.'**
  String get paisLiberadosExplicacao;

  /// No description provided for @paisSeloLiberadoSozinho.
  ///
  /// In pt, this message translates to:
  /// **'Liberado sozinho'**
  String get paisSeloLiberadoSozinho;

  /// No description provided for @paisCategorias.
  ///
  /// In pt, this message translates to:
  /// **'Categorias'**
  String get paisCategorias;

  /// No description provided for @paisNaoFoiPossivel.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível'**
  String get paisNaoFoiPossivel;

  /// No description provided for @paisNaoFoiPossivelExplicacao.
  ///
  /// In pt, this message translates to:
  /// **'Estes vídeos não tocam fora do YouTube, por escolha de quem publicou. Não aparecem para as crianças.'**
  String get paisNaoFoiPossivelExplicacao;

  /// No description provided for @paisCanaisVazio.
  ///
  /// In pt, this message translates to:
  /// **'Cole o link de um canal na caixa lá em cima para seguir. Os vídeos novos chegam em \"Para aprovar\".'**
  String get paisCanaisVazio;

  /// No description provided for @paisCanaisExplicacao.
  ///
  /// In pt, this message translates to:
  /// **'Os vídeos novos chegam em \"Novos dos canais\" sempre que você abre esta tela — ou direto para as crianças, se você tocar em \"Liberar sozinho\". O YouTube só mostra os 15 mais recentes de cada um — vídeo antigo, cole o link dele.'**
  String get paisCanaisExplicacao;

  /// No description provided for @paisPlayStore.
  ///
  /// In pt, this message translates to:
  /// **'Play Store'**
  String get paisPlayStore;

  /// No description provided for @paisPlayStoreDetalhe.
  ///
  /// In pt, this message translates to:
  /// **'Baixar apps novos'**
  String get paisPlayStoreDetalhe;

  /// No description provided for @paisAjustesDoAndroid.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes do Android'**
  String get paisAjustesDoAndroid;

  /// No description provided for @paisAjustesDoAndroidDetalhe.
  ///
  /// In pt, this message translates to:
  /// **'Wi-Fi, contas, sistema'**
  String get paisAjustesDoAndroidDetalhe;

  /// No description provided for @paisTodosOsApps.
  ///
  /// In pt, this message translates to:
  /// **'Todos os apps'**
  String get paisTodosOsApps;

  /// No description provided for @paisTodosOsAppsDetalhe.
  ///
  /// In pt, this message translates to:
  /// **'Os que a criança não vê'**
  String get paisTodosOsAppsDetalhe;

  /// No description provided for @paisNadaParaControlar.
  ///
  /// In pt, this message translates to:
  /// **'Nada para controlar neste aparelho.'**
  String get paisNadaParaControlar;

  /// No description provided for @paisAppsNovos.
  ///
  /// In pt, this message translates to:
  /// **'Apps novos'**
  String get paisAppsNovos;

  /// No description provided for @paisAppsNovosExplicacao.
  ///
  /// In pt, this message translates to:
  /// **'Instalados neste aparelho desde a sua última visita. A criança só vê os que você liberar para ela.'**
  String get paisAppsNovosExplicacao;

  /// No description provided for @paisDeixarEscondido.
  ///
  /// In pt, this message translates to:
  /// **'Deixar escondido'**
  String get paisDeixarEscondido;

  /// No description provided for @paisLiberadoPara.
  ///
  /// In pt, this message translates to:
  /// **'Liberado para {nome}'**
  String paisLiberadoPara(Object nome);

  /// No description provided for @paisLiberarPara.
  ///
  /// In pt, this message translates to:
  /// **'Liberar para {nome}'**
  String paisLiberarPara(Object nome);

  /// No description provided for @paisRecebidos.
  ///
  /// In pt, this message translates to:
  /// **'Recebidos'**
  String get paisRecebidos;

  /// No description provided for @paisRecebidosExplicacao.
  ///
  /// In pt, this message translates to:
  /// **'Você mandou pelo Compartilhar. Nada aparece para as crianças antes de você liberar.'**
  String get paisRecebidosExplicacao;

  /// No description provided for @paisSeguir.
  ///
  /// In pt, this message translates to:
  /// **'Seguir'**
  String get paisSeguir;

  /// No description provided for @paisDescartar.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get paisDescartar;

  /// No description provided for @paisAdicionarVideos.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar vídeos'**
  String get paisAdicionarVideos;

  /// No description provided for @paisColeLinksTv.
  ///
  /// In pt, this message translates to:
  /// **'Cole links do YouTube — vídeo, canal ou playlist. Pode ser vários de uma vez, separados por ; ou um por linha.'**
  String get paisColeLinksTv;

  /// No description provided for @paisColeLinks.
  ///
  /// In pt, this message translates to:
  /// **'Cole links do YouTube — vídeo, canal ou playlist, vários de uma vez. Ou, no app do YouTube, toque em Compartilhar e escolha o {app}.'**
  String paisColeLinks(Object app);

  /// No description provided for @paisAdicionar.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get paisAdicionar;

  /// No description provided for @paisColar.
  ///
  /// In pt, this message translates to:
  /// **'Colar'**
  String get paisColar;

  /// No description provided for @paisPlaylist.
  ///
  /// In pt, this message translates to:
  /// **'Playlist'**
  String get paisPlaylist;

  /// No description provided for @paisCanal.
  ///
  /// In pt, this message translates to:
  /// **'Canal'**
  String get paisCanal;

  /// No description provided for @paisFonteLiberaSozinho.
  ///
  /// In pt, this message translates to:
  /// **'Libera sozinho o que chegar'**
  String get paisFonteLiberaSozinho;

  /// No description provided for @paisFonteVoceRevisa.
  ///
  /// In pt, this message translates to:
  /// **'Você revisa o que chegar'**
  String get paisFonteVoceRevisa;

  /// No description provided for @paisRevisarAntes.
  ///
  /// In pt, this message translates to:
  /// **'Revisar antes'**
  String get paisRevisarAntes;

  /// No description provided for @paisLiberarSozinho.
  ///
  /// In pt, this message translates to:
  /// **'Liberar sozinho'**
  String get paisLiberarSozinho;

  /// No description provided for @paisPararDeSeguir.
  ///
  /// In pt, this message translates to:
  /// **'Parar de seguir'**
  String get paisPararDeSeguir;

  /// No description provided for @paisAindaNaoProcurado.
  ///
  /// In pt, this message translates to:
  /// **'ainda não procurado'**
  String get paisAindaNaoProcurado;

  /// No description provided for @paisProcuradoAgora.
  ///
  /// In pt, this message translates to:
  /// **'procurado agora'**
  String get paisProcuradoAgora;

  /// No description provided for @paisProcuradoHaMinutos.
  ///
  /// In pt, this message translates to:
  /// **'procurado há {n} min'**
  String paisProcuradoHaMinutos(Object n);

  /// No description provided for @paisProcuradoHaHoras.
  ///
  /// In pt, this message translates to:
  /// **'procurado há {n} h'**
  String paisProcuradoHaHoras(Object n);

  /// No description provided for @paisProcuradoHaDias.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{procurado há 1 dia} other{procurado há {n} dias}}'**
  String paisProcuradoHaDias(int n);

  /// No description provided for @criancasPerfis.
  ///
  /// In pt, this message translates to:
  /// **'Perfis'**
  String get criancasPerfis;

  /// No description provided for @criancasTempoDeTela.
  ///
  /// In pt, this message translates to:
  /// **'Tempo de tela'**
  String get criancasTempoDeTela;

  /// No description provided for @criancasTempoDeTelaDetalhe.
  ///
  /// In pt, this message translates to:
  /// **'Limite, horário e pausas'**
  String get criancasTempoDeTelaDetalhe;

  /// No description provided for @criancasHistorico.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get criancasHistorico;

  /// No description provided for @criancasHistoricoDetalhe.
  ///
  /// In pt, this message translates to:
  /// **'O que assistiram'**
  String get criancasHistoricoDetalhe;

  /// No description provided for @criancasGaleria.
  ///
  /// In pt, this message translates to:
  /// **'Galeria nos temas'**
  String get criancasGaleria;

  /// No description provided for @criancasGaleriaLiberada.
  ///
  /// In pt, this message translates to:
  /// **'Liberada'**
  String get criancasGaleriaLiberada;

  /// No description provided for @criancasGaleriaBloqueada.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueada'**
  String get criancasGaleriaBloqueada;

  /// No description provided for @criancasGaleriaLiberadaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Na tela de temas, a criança escolhe uma foto da galeria deste aparelho para o fundo dela, sem pedir o PIN.'**
  String get criancasGaleriaLiberadaTexto;

  /// No description provided for @criancasGaleriaBloqueadaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Na tela de temas, usar uma foto da galeria pede o seu PIN. Libere para a criança escolher sozinha.'**
  String get criancasGaleriaBloqueadaTexto;

  /// No description provided for @criancasBloquearGaleria.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear a galeria'**
  String get criancasBloquearGaleria;

  /// No description provided for @criancasLiberarGaleria.
  ///
  /// In pt, this message translates to:
  /// **'Liberar a galeria'**
  String get criancasLiberarGaleria;

  /// No description provided for @sincDriveEmDia.
  ///
  /// In pt, this message translates to:
  /// **'O Google Drive está em dia.'**
  String get sincDriveEmDia;

  /// No description provided for @sincDriveNaoSincronizou.
  ///
  /// In pt, this message translates to:
  /// **'O Google Drive não sincronizou agora: veja o cartão dele, aqui embaixo.'**
  String get sincDriveNaoSincronizou;

  /// No description provided for @sincPareieNaAbaControle.
  ///
  /// In pt, this message translates to:
  /// **'Para os tablets receberem na hora, pareie-os na aba Controle.'**
  String get sincPareieNaAbaControle;

  /// No description provided for @sincAtualizarAparelhos.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar os aparelhos'**
  String get sincAtualizarAparelhos;

  /// No description provided for @sincAtualizarAparelhosTexto.
  ///
  /// In pt, this message translates to:
  /// **'Manda agora o que você mudou aqui e pede aos tablets por perto que busquem na hora. Sem isto, eles buscam sozinhos em alguns minutos.'**
  String get sincAtualizarAparelhosTexto;

  /// No description provided for @sincAtualizando.
  ///
  /// In pt, this message translates to:
  /// **'Atualizando…'**
  String get sincAtualizando;

  /// No description provided for @sincAtualizarAgora.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar agora'**
  String get sincAtualizarAgora;

  /// No description provided for @sincGoogleDrive.
  ///
  /// In pt, this message translates to:
  /// **'Google Drive'**
  String get sincGoogleDrive;

  /// No description provided for @sincIndisponivelAqui.
  ///
  /// In pt, this message translates to:
  /// **'Indisponível aqui'**
  String get sincIndisponivelAqui;

  /// No description provided for @sincSemServicosDoGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Este aparelho não tem os serviços do Google (a Fire TV, por exemplo). Para trazer o catálogo, use o arquivo de texto.'**
  String get sincSemServicosDoGoogle;

  /// No description provided for @sincArquivoDeTexto.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo de texto (.txt)'**
  String get sincArquivoDeTexto;

  /// No description provided for @sincArquivoDeTextoTexto.
  ///
  /// In pt, this message translates to:
  /// **'À mão, sem Google: o catálogo vira um texto para copiar, salvar ou mandar pelo WhatsApp, e o outro aparelho confere antes de gravar. Serve para a TV. O PIN não vai junto.'**
  String get sincArquivoDeTextoTexto;

  /// No description provided for @sincEnviar.
  ///
  /// In pt, this message translates to:
  /// **'Enviar'**
  String get sincEnviar;

  /// No description provided for @sincReceber.
  ///
  /// In pt, this message translates to:
  /// **'Receber'**
  String get sincReceber;

  /// No description provided for @senhaTrocada.
  ///
  /// In pt, this message translates to:
  /// **'Senha trocada. Use a nova da próxima vez.'**
  String get senhaTrocada;

  /// No description provided for @senhaContinua.
  ///
  /// In pt, this message translates to:
  /// **'A senha continua a mesma.'**
  String get senhaContinua;

  /// No description provided for @ajustesLingua.
  ///
  /// In pt, this message translates to:
  /// **'Língua'**
  String get ajustesLingua;

  /// No description provided for @ajustesLinguaTexto.
  ///
  /// In pt, this message translates to:
  /// **'O app inteiro muda na hora, nesta tela e nas da criança. Vale só para este aparelho.'**
  String get ajustesLinguaTexto;

  /// No description provided for @senhaDosPais.
  ///
  /// In pt, this message translates to:
  /// **'Senha dos pais (PIN)'**
  String get senhaDosPais;

  /// No description provided for @senhaDosPaisTexto.
  ///
  /// In pt, this message translates to:
  /// **'É ela que tranca esta área e libera mais tempo de tela. Se alguém viu você digitar, troque.'**
  String get senhaDosPaisTexto;

  /// No description provided for @senhaTrocar.
  ///
  /// In pt, this message translates to:
  /// **'Trocar a senha'**
  String get senhaTrocar;

  /// No description provided for @senhaComoFunciona.
  ///
  /// In pt, this message translates to:
  /// **'Como funciona'**
  String get senhaComoFunciona;

  /// No description provided for @senhaComoFuncionaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Onde fica a porta dos pais, como adicionar vídeos e como mandar um vídeo do YouTube direto para cá.'**
  String get senhaComoFuncionaTexto;

  /// No description provided for @senhaVerPassoAPasso.
  ///
  /// In pt, this message translates to:
  /// **'Ver o passo a passo'**
  String get senhaVerPassoAPasso;

  /// No description provided for @senhaSobreOApp.
  ///
  /// In pt, this message translates to:
  /// **'Só os vídeos que você escolheu. O catálogo fica neste aparelho e, se você ligar a sincronização, no seu próprio Google Drive: não tem conta do {app}, nem servidor, nem anúncio. O {app} é um app independente, sem vínculo com o YouTube ou o Google.'**
  String senhaSobreOApp(Object app);

  /// No description provided for @controleNaoAchou.
  ///
  /// In pt, this message translates to:
  /// **'Não achei o tablet. Ele precisa estar perto, com o {app} aberto e no mesmo Wi-Fi (ou no roteador deste celular).'**
  String controleNaoAchou(Object app);

  /// No description provided for @controleSemResposta.
  ///
  /// In pt, this message translates to:
  /// **'O tablet não respondeu. Chegue mais perto e tente de novo.'**
  String get controleSemResposta;

  /// No description provided for @controleDesconhecido.
  ///
  /// In pt, this message translates to:
  /// **'O tablet não reconhece mais este celular. Pareie de novo.'**
  String get controleDesconhecido;

  /// No description provided for @controleRecusado.
  ///
  /// In pt, this message translates to:
  /// **'O tablet recusou o pedido. Se continuar, pareie de novo.'**
  String get controleRecusado;

  /// No description provided for @controleAvisoNaoAchou.
  ///
  /// In pt, this message translates to:
  /// **'Não achei \"{nome}\" por perto (precisa estar com o {app} aberto).'**
  String controleAvisoNaoAchou(Object nome, Object app);

  /// No description provided for @controleAvisoNaoRespondeu.
  ///
  /// In pt, this message translates to:
  /// **'\"{nome}\" não respondeu.'**
  String controleAvisoNaoRespondeu(Object nome);

  /// No description provided for @controleAvisoAtualizando.
  ///
  /// In pt, this message translates to:
  /// **'\"{nome}\" está atualizando.'**
  String controleAvisoAtualizando(Object nome);

  /// No description provided for @controleAvisoSemDrive.
  ///
  /// In pt, this message translates to:
  /// **'\"{nome}\" não está ligado ao Google Drive: ligue na aba Sincronizar da área dos pais dele.'**
  String controleAvisoSemDrive(Object nome);

  /// No description provided for @controleAvisoVersaoVelha.
  ///
  /// In pt, this message translates to:
  /// **'\"{nome}\" precisa da versão nova do {app}.'**
  String controleAvisoVersaoVelha(Object nome, Object app);

  /// No description provided for @controleNenhumTablet.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum ainda. Pareie o tablet da criança uma vez e o botão de pausar aparece aqui.'**
  String get controleNenhumTablet;

  /// No description provided for @controleParearTablet.
  ///
  /// In pt, this message translates to:
  /// **'Parear um tablet'**
  String get controleParearTablet;

  /// No description provided for @controleQuemControla.
  ///
  /// In pt, this message translates to:
  /// **'Quem controla este aparelho'**
  String get controleQuemControla;

  /// No description provided for @controleCelularPode.
  ///
  /// In pt, this message translates to:
  /// **'Pode pausar e mudar o volume máximo deste aparelho.'**
  String get controleCelularPode;

  /// No description provided for @controleEsquecer.
  ///
  /// In pt, this message translates to:
  /// **'Esquecer'**
  String get controleEsquecer;

  /// No description provided for @controleNinguem.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém. Faça isto no tablet da criança, com o seu celular do lado.'**
  String get controleNinguem;

  /// No description provided for @controleDeixarCelularControlar.
  ///
  /// In pt, this message translates to:
  /// **'Deixar um celular controlar este aparelho'**
  String get controleDeixarCelularControlar;

  /// No description provided for @controleProcurandoTablet.
  ///
  /// In pt, this message translates to:
  /// **'Procurando o tablet…'**
  String get controleProcurandoTablet;

  /// No description provided for @controleSemNoticias.
  ///
  /// In pt, this message translates to:
  /// **'Sem notícias.'**
  String get controleSemNoticias;

  /// No description provided for @controlePausado.
  ///
  /// In pt, this message translates to:
  /// **'Pausado'**
  String get controlePausado;

  /// No description provided for @controleLiberado.
  ///
  /// In pt, this message translates to:
  /// **'Liberado'**
  String get controleLiberado;

  /// No description provided for @controleVolumeSemLimite.
  ///
  /// In pt, this message translates to:
  /// **'volume sem limite'**
  String get controleVolumeSemLimite;

  /// No description provided for @controleVolumeAte.
  ///
  /// In pt, this message translates to:
  /// **'volume até {volume}%'**
  String controleVolumeAte(Object volume);

  /// No description provided for @controleProcurar.
  ///
  /// In pt, this message translates to:
  /// **'Procurar'**
  String get controleProcurar;

  /// No description provided for @controlePausar.
  ///
  /// In pt, this message translates to:
  /// **'Pausar'**
  String get controlePausar;

  /// No description provided for @controleSemLimite.
  ///
  /// In pt, this message translates to:
  /// **'Sem limite'**
  String get controleSemLimite;

  /// No description provided for @controleLimitar.
  ///
  /// In pt, this message translates to:
  /// **'Limitar'**
  String get controleLimitar;

  /// No description provided for @controleTirarLimite.
  ///
  /// In pt, this message translates to:
  /// **'Tirar o limite'**
  String get controleTirarLimite;

  /// No description provided for @controleAtualizarVideos.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar vídeos'**
  String get controleAtualizarVideos;

  /// No description provided for @controlePareamentoNaoConfirmado.
  ///
  /// In pt, this message translates to:
  /// **'O pareamento não foi confirmado no tablet.'**
  String get controlePareamentoNaoConfirmado;

  /// No description provided for @controleConfiraNumero.
  ///
  /// In pt, this message translates to:
  /// **'Confira se o tablet mostra este mesmo número e toque em \"Os números batem\" lá no tablet.'**
  String get controleConfiraNumero;

  /// No description provided for @controleNumeroOutro.
  ///
  /// In pt, this message translates to:
  /// **'Se o número for outro, toque em \"Não batem\" no tablet: alguém pode estar no meio da conversa.'**
  String get controleNumeroOutro;

  /// No description provided for @controleNoTabletAbra.
  ///
  /// In pt, this message translates to:
  /// **'No tablet da criança, abra a área dos pais → Controle → \"Deixar um celular controlar este aparelho\". Ele aparece aqui.'**
  String get controleNoTabletAbra;

  /// No description provided for @controleProcurando.
  ///
  /// In pt, this message translates to:
  /// **'Procurando…'**
  String get controleProcurando;

  /// No description provided for @controleNenhumEsperando.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum tablet esperando por perto.'**
  String get controleNenhumEsperando;

  /// No description provided for @controleProcurarDeNovo.
  ///
  /// In pt, this message translates to:
  /// **'Procurar de novo'**
  String get controleProcurarDeNovo;

  /// No description provided for @controleDeixarCelular.
  ///
  /// In pt, this message translates to:
  /// **'Deixar um celular controlar'**
  String get controleDeixarCelular;

  /// No description provided for @controleObedece.
  ///
  /// In pt, this message translates to:
  /// **'Pronto! Este aparelho agora obedece ao celular pareado.'**
  String get controleObedece;

  /// No description provided for @controleNenhumPareou.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum celular pareou a tempo.'**
  String get controleNenhumPareou;

  /// No description provided for @controleEsperarDeNovo.
  ///
  /// In pt, this message translates to:
  /// **'Esperar de novo'**
  String get controleEsperarDeNovo;

  /// No description provided for @controleNoCelularAbra.
  ///
  /// In pt, this message translates to:
  /// **'No seu celular, abra a área dos pais → Controle → \"Parear um tablet\" e escolha este aparelho. Os dois precisam estar perto, no mesmo Wi-Fi ou com este aparelho no roteador do celular.'**
  String get controleNoCelularAbra;

  /// No description provided for @controleEsperandoCelular.
  ///
  /// In pt, this message translates to:
  /// **'Esperando o celular…'**
  String get controleEsperandoCelular;

  /// No description provided for @controleQuerControlar.
  ///
  /// In pt, this message translates to:
  /// **'\"{nome}\" quer controlar este aparelho. O número abaixo é o mesmo que aparece no celular?'**
  String controleQuerControlar(Object nome);

  /// No description provided for @controleNumerosBatem.
  ///
  /// In pt, this message translates to:
  /// **'Os números batem'**
  String get controleNumerosBatem;

  /// No description provided for @controleNaoBatem.
  ///
  /// In pt, this message translates to:
  /// **'Não batem'**
  String get controleNaoBatem;

  /// No description provided for @protecaoVoltouTelaInicial.
  ///
  /// In pt, this message translates to:
  /// **'O aparelho voltou para a tela inicial de antes.'**
  String get protecaoVoltouTelaInicial;

  /// No description provided for @protecaoTelaInicialRecusada.
  ///
  /// In pt, this message translates to:
  /// **'A tela inicial continua a de antes. Para usar o {app}, toque de novo e confirme na pergunta do Android.'**
  String protecaoTelaInicialRecusada(Object app);

  /// No description provided for @protecaoTelaInicialAjustes.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o {app} na lista de telas iniciais do Android e volte para cá.'**
  String protecaoTelaInicialAjustes(Object app);

  /// No description provided for @protecaoTelaInicialTravado.
  ///
  /// In pt, this message translates to:
  /// **'Com o {app} travado na tela, o Android não deixa trocar a tela inicial. Desligue a trava antes.'**
  String protecaoTelaInicialTravado(Object app);

  /// No description provided for @protecaoTelaInicialIndisponivel.
  ///
  /// In pt, this message translates to:
  /// **'Este aparelho não deixou trocar a tela inicial.'**
  String get protecaoTelaInicialIndisponivel;

  /// No description provided for @protecaoTravarAgora.
  ///
  /// In pt, this message translates to:
  /// **'Travar agora'**
  String get protecaoTravarAgora;

  /// No description provided for @protecaoSemSenhaDeTela.
  ///
  /// In pt, this message translates to:
  /// **'Atenção: este aparelho não tem senha de tela, então qualquer um solta a trava segurando Voltar e Visão geral (ou deslizando de baixo para cima e segurando). Crie uma senha de tela nos ajustes do Android.'**
  String get protecaoSemSenhaDeTela;

  /// No description provided for @protecaoPedeSenhaParaSoltar.
  ///
  /// In pt, this message translates to:
  /// **'Para soltar, o Android pede a senha de tela do aparelho — inclusive ao desligar a trava aqui.'**
  String get protecaoPedeSenhaParaSoltar;

  /// No description provided for @protecaoFaltaUmPasso.
  ///
  /// In pt, this message translates to:
  /// **'Falta um passo: nos ajustes do Android, procure \"Fixação de app\" e ligue a opção de pedir o PIN para liberar. Sem ela, segurar Voltar e Visão geral solta a trava sem senha.'**
  String get protecaoFaltaUmPasso;

  /// No description provided for @protecaoConfiraFixacao.
  ///
  /// In pt, this message translates to:
  /// **'Confira nos ajustes do Android, em \"Fixação de app\", se a opção de pedir o PIN para liberar está ligada. É ela que impede a criança de soltar sozinha.'**
  String get protecaoConfiraFixacao;

  /// No description provided for @protecaoLigada.
  ///
  /// In pt, this message translates to:
  /// **'Ligada'**
  String get protecaoLigada;

  /// No description provided for @protecaoDesligada.
  ///
  /// In pt, this message translates to:
  /// **'Desligada'**
  String get protecaoDesligada;

  /// No description provided for @protecaoPararDeUsar.
  ///
  /// In pt, this message translates to:
  /// **'Parar de usar'**
  String get protecaoPararDeUsar;

  /// No description provided for @protecaoUsarComoTelaInicial.
  ///
  /// In pt, this message translates to:
  /// **'Usar como tela inicial'**
  String get protecaoUsarComoTelaInicial;

  /// No description provided for @protecaoAppsBarrados.
  ///
  /// In pt, this message translates to:
  /// **'Os apps que você não liberou ficam barrados: se a criança chegar a um deles — a Play Store aberta por um anúncio, os ajustes pela cortina de notificações —, o {app} volta na hora. A Play Store só abre pela área dos pais.'**
  String protecaoAppsBarrados(Object app);

  /// No description provided for @protecaoFaltaAcessoAoUso.
  ///
  /// In pt, this message translates to:
  /// **'Falta um passo para barrar os apps que você não liberou, como a Play Store aberta por um anúncio: o {app} precisa ver qual app está na tela. Toque em Permitir e ligue o {app} na lista que abrir.'**
  String protecaoFaltaAcessoAoUso(Object app);

  /// No description provided for @protecaoPermitir.
  ///
  /// In pt, this message translates to:
  /// **'Permitir'**
  String get protecaoPermitir;

  /// No description provided for @protecaoFaltaPermitir.
  ///
  /// In pt, this message translates to:
  /// **'Falta permitir'**
  String get protecaoFaltaPermitir;

  /// No description provided for @protecaoAntesDeLigar.
  ///
  /// In pt, this message translates to:
  /// **'No aparelho da criança, não no seu. Antes de ligar: desligue o assistente de voz nos ajustes do Android, que abre apps falando, e peça senha para compras na Play Store.'**
  String get protecaoAntesDeLigar;

  /// No description provided for @protecaoOuvidos.
  ///
  /// In pt, this message translates to:
  /// **'Ouvidos protegidos'**
  String get protecaoOuvidos;

  /// No description provided for @protecaoAte.
  ///
  /// In pt, this message translates to:
  /// **'Até {limite}%'**
  String protecaoAte(Object limite);

  /// No description provided for @protecaoVolumeSemLimiteTexto.
  ///
  /// In pt, this message translates to:
  /// **'Escolha até onde o volume vai nos vídeos. Os botões de volume param ali, por mais que a criança aperte, e o limite fica guardado neste aparelho.'**
  String get protecaoVolumeSemLimiteTexto;

  /// No description provided for @protecaoVolumeComLimiteTexto.
  ///
  /// In pt, this message translates to:
  /// **'Nos vídeos, os botões de volume param no limite marcado, por mais que a criança aperte. Toque numa barra para mudar.'**
  String get protecaoVolumeComLimiteTexto;

  /// No description provided for @protecaoLimitarVolume.
  ///
  /// In pt, this message translates to:
  /// **'Limitar o volume'**
  String get protecaoLimitarVolume;

  /// No description provided for @protecaoSemSair.
  ///
  /// In pt, this message translates to:
  /// **'Sem sair do {app}'**
  String protecaoSemSair(Object app);

  /// No description provided for @protecaoTravadoAgora.
  ///
  /// In pt, this message translates to:
  /// **'Travado agora'**
  String get protecaoTravadoAgora;

  /// No description provided for @protecaoSoltoAgora.
  ///
  /// In pt, this message translates to:
  /// **'Solto agora'**
  String get protecaoSoltoAgora;

  /// No description provided for @protecaoTravaDesligadaTexto.
  ///
  /// In pt, this message translates to:
  /// **'A criança não sai do app sozinha: o botão de início e o de apps recentes param de funcionar. Toda vez que o {app} abrir, o Android pergunta se pode fixar a tela, e um adulto confirma.'**
  String protecaoTravaDesligadaTexto(Object app);

  /// No description provided for @protecaoTravaTravadaTexto.
  ///
  /// In pt, this message translates to:
  /// **'A criança não sai do app sozinha. Toda vez que o {app} abrir, o Android pergunta se pode fixar a tela: confirme antes de entregar o aparelho.'**
  String protecaoTravaTravadaTexto(Object app);

  /// No description provided for @protecaoTravaSoltaTexto.
  ///
  /// In pt, this message translates to:
  /// **'A trava está ligada, mas o app está solto agora. Ele pede para fixar na próxima vez que abrir.'**
  String get protecaoTravaSoltaTexto;

  /// No description provided for @protecaoDesligarTrava.
  ///
  /// In pt, this message translates to:
  /// **'Desligar a trava'**
  String get protecaoDesligarTrava;

  /// No description provided for @protecaoLigarTrava.
  ///
  /// In pt, this message translates to:
  /// **'Ligar a trava'**
  String get protecaoLigarTrava;

  /// No description provided for @protecaoTravaRapida.
  ///
  /// In pt, this message translates to:
  /// **'Trava rápida'**
  String get protecaoTravaRapida;

  /// No description provided for @protecaoTravaRapidaLigadaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Na tela \"Quem vai assistir hoje?\", segure o cadeado dos Pais por 1 segundo: um anel se enche em volta dele e o {app} trava na hora. Travado, o mesmo gesto pede o PIN e destrava.'**
  String protecaoTravaRapidaLigadaTexto(Object app);

  /// No description provided for @protecaoTravaRapidaDesligadaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Trave o {app} sem abrir os ajustes: segure o cadeado dos Pais por 1 segundo. Para destravar, o mesmo gesto e o PIN.'**
  String protecaoTravaRapidaDesligadaTexto(Object app);

  /// No description provided for @protecaoDesligarAtalho.
  ///
  /// In pt, this message translates to:
  /// **'Desligar o atalho'**
  String get protecaoDesligarAtalho;

  /// No description provided for @protecaoLigarAtalho.
  ///
  /// In pt, this message translates to:
  /// **'Ligar o atalho'**
  String get protecaoLigarAtalho;

  /// No description provided for @protecaoMesmaTrava.
  ///
  /// In pt, this message translates to:
  /// **'É a mesma trava do \"Sem sair do {app}\". O Android ainda pergunta se pode fixar a tela: confirme antes de entregar o aparelho.'**
  String protecaoMesmaTrava(Object app);

  /// No description provided for @protecaoAppsDaCrianca.
  ///
  /// In pt, this message translates to:
  /// **'Apps da criança'**
  String get protecaoAppsDaCrianca;

  /// No description provided for @protecaoBarra.
  ///
  /// In pt, this message translates to:
  /// **'Barra do Android'**
  String get protecaoBarra;

  /// No description provided for @protecaoBarraEscondidaTexto.
  ///
  /// In pt, this message translates to:
  /// **'A barra do Android fica escondida no app inteiro. Deslize da borda da tela para ela aparecer por um instante.'**
  String get protecaoBarraEscondidaTexto;

  /// No description provided for @protecaoBarraVisivelTexto.
  ///
  /// In pt, this message translates to:
  /// **'A barra do Android aparece em cima e embaixo, menos durante os vídeos.'**
  String get protecaoBarraVisivelTexto;

  /// No description provided for @protecaoMostrarBarra.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar a barra do Android'**
  String get protecaoMostrarBarra;

  /// No description provided for @protecaoEsconderBarra.
  ///
  /// In pt, this message translates to:
  /// **'Esconder a barra do Android'**
  String get protecaoEsconderBarra;

  /// No description provided for @protecaoLimiteDoVolume.
  ///
  /// In pt, this message translates to:
  /// **'Limite do volume: {limite}%'**
  String protecaoLimiteDoVolume(Object limite);

  /// No description provided for @protecaoFoneDeOuvido.
  ///
  /// In pt, this message translates to:
  /// **'Com fone de ouvido, vale um limite mais baixo.'**
  String get protecaoFoneDeOuvido;

  /// No description provided for @comumCancelar.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get comumCancelar;

  /// No description provided for @comumListaDe2.
  ///
  /// In pt, this message translates to:
  /// **'{a} e {b}'**
  String comumListaDe2(Object a, Object b);

  /// No description provided for @comumListaDe3.
  ///
  /// In pt, this message translates to:
  /// **'{a}, {b} e {c}'**
  String comumListaDe3(Object a, Object b, Object c);

  /// No description provided for @protecaoNomeTelaInicial.
  ///
  /// In pt, this message translates to:
  /// **'tela inicial'**
  String get protecaoNomeTelaInicial;

  /// No description provided for @protecaoNomeTrava.
  ///
  /// In pt, this message translates to:
  /// **'trava'**
  String get protecaoNomeTrava;

  /// No description provided for @protecaoNomeVolume.
  ///
  /// In pt, this message translates to:
  /// **'volume'**
  String get protecaoNomeVolume;

  /// No description provided for @protecaoTudoLigado.
  ///
  /// In pt, this message translates to:
  /// **'Tudo ligado'**
  String get protecaoTudoLigado;

  /// No description provided for @protecaoLigadasDe.
  ///
  /// In pt, this message translates to:
  /// **'{ligadas} de {total} ligadas'**
  String protecaoLigadasDe(Object ligadas, Object total);

  /// No description provided for @protecaoSubtituloNenhuma.
  ///
  /// In pt, this message translates to:
  /// **'Para o aparelho que fica com a criança'**
  String get protecaoSubtituloNenhuma;

  /// No description provided for @protecaoSubtituloTodas.
  ///
  /// In pt, this message translates to:
  /// **'Tudo ligado neste aparelho'**
  String get protecaoSubtituloTodas;

  /// No description provided for @protecaoSubtituloAlgumas.
  ///
  /// In pt, this message translates to:
  /// **'{ligadas} de {total} proteções ligadas'**
  String protecaoSubtituloAlgumas(Object ligadas, Object total);

  /// No description provided for @trocaCopiado.
  ///
  /// In pt, this message translates to:
  /// **'Copiado. Cole na área de pais do outro aparelho.'**
  String get trocaCopiado;

  /// No description provided for @trocaParteCopiada.
  ///
  /// In pt, this message translates to:
  /// **'Parte {parte} copiada. Cole ela lá antes de vir buscar a próxima.'**
  String trocaParteCopiada(Object parte);

  /// No description provided for @trocaNaoSalvou.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para salvar o arquivo ({erro}). Copiar e colar continua funcionando.'**
  String trocaNaoSalvou(Object erro);

  /// No description provided for @trocaSalvo.
  ///
  /// In pt, this message translates to:
  /// **'Salvo: {arquivo}. No outro aparelho, abra Receber e escolha o arquivo. Pelo computador: adb pull {caminho}'**
  String trocaSalvo(Object arquivo, Object caminho);

  /// No description provided for @trocaParteRecebida.
  ///
  /// In pt, this message translates to:
  /// **'Parte {parte} de {total} recebida. Falta colar: {faltando}.'**
  String trocaParteRecebida(Object parte, Object total, Object faltando);

  /// No description provided for @trocaParteRecebidaRepetida.
  ///
  /// In pt, this message translates to:
  /// **'Parte {parte} de {total} recebida (essa já tinha vindo). Falta colar: {faltando}.'**
  String trocaParteRecebidaRepetida(
    Object parte,
    Object total,
    Object faltando,
  );

  /// No description provided for @trocaArquivoEhParte.
  ///
  /// In pt, this message translates to:
  /// **'{arquivo} é só a parte {parte} de {total} — partes são para colar na TV. Use o arquivo que o \"Salvar arquivo\" gera, que vem inteiro.'**
  String trocaArquivoEhParte(Object arquivo, Object parte, Object total);

  /// No description provided for @trocaArquivoDescartado.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo descartado. Nada foi gravado.'**
  String get trocaArquivoDescartado;

  /// No description provided for @trocaColagemDescartada.
  ///
  /// In pt, this message translates to:
  /// **'Colagem descartada. Nada foi gravado.'**
  String get trocaColagemDescartada;

  /// No description provided for @trocaNadaMudou.
  ///
  /// In pt, this message translates to:
  /// **'Nada mudou: este aparelho já estava em dia com esse arquivo.'**
  String get trocaNadaMudou;

  /// No description provided for @trocaItensEntraram.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{Pronto. 1 item entrou no catálogo deste aparelho.} other{Pronto. {n} itens entraram no catálogo deste aparelho.}}'**
  String trocaItensEntraram(int n);

  /// No description provided for @trocaEnviarParaOutro.
  ///
  /// In pt, this message translates to:
  /// **'Enviar para outro aparelho'**
  String get trocaEnviarParaOutro;

  /// No description provided for @trocaVaiNesteTexto.
  ///
  /// In pt, this message translates to:
  /// **'Vai neste texto'**
  String get trocaVaiNesteTexto;

  /// No description provided for @trocaCopieECole.
  ///
  /// In pt, this message translates to:
  /// **'Copie o texto e cole na área de pais do outro aparelho.'**
  String get trocaCopieECole;

  /// No description provided for @trocaCatalogoGrande.
  ///
  /// In pt, this message translates to:
  /// **'O catálogo é grande, então saiu em {n} partes. Copie e cole UMA de cada vez — o outro aparelho vai dizendo o que falta.'**
  String trocaCatalogoGrande(Object n);

  /// No description provided for @trocaCopiarTexto.
  ///
  /// In pt, this message translates to:
  /// **'Copiar o texto'**
  String get trocaCopiarTexto;

  /// No description provided for @trocaCopiarParte.
  ///
  /// In pt, this message translates to:
  /// **'Copiar a parte {parte} de {total}'**
  String trocaCopiarParte(Object parte, Object total);

  /// No description provided for @trocaProximaParte.
  ///
  /// In pt, this message translates to:
  /// **'Próxima parte'**
  String get trocaProximaParte;

  /// No description provided for @trocaSalvarArquivo.
  ///
  /// In pt, this message translates to:
  /// **'Salvar arquivo'**
  String get trocaSalvarArquivo;

  /// No description provided for @trocaReceberDeOutro.
  ///
  /// In pt, this message translates to:
  /// **'Receber de outro aparelho'**
  String get trocaReceberDeOutro;

  /// No description provided for @trocaColeAqui.
  ///
  /// In pt, this message translates to:
  /// **'Cole aqui o texto que o outro aparelho gerou. Na TV, abra o campo e leia o QR com o celular: dá para colar de lá.'**
  String get trocaColeAqui;

  /// No description provided for @trocaColarCatalogo.
  ///
  /// In pt, this message translates to:
  /// **'Colar o catálogo'**
  String get trocaColarCatalogo;

  /// No description provided for @trocaConferir.
  ///
  /// In pt, this message translates to:
  /// **'Conferir'**
  String get trocaConferir;

  /// No description provided for @trocaImportar.
  ///
  /// In pt, this message translates to:
  /// **'Importar'**
  String get trocaImportar;

  /// No description provided for @trocaIstoVaiEntrar.
  ///
  /// In pt, this message translates to:
  /// **'Isto é o que vai entrar neste aparelho'**
  String get trocaIstoVaiEntrar;

  /// No description provided for @trocaLinhasDeFora.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 linha ficou de fora:} other{{n} linhas ficaram de fora:}}'**
  String trocaLinhasDeFora(int n);

  /// No description provided for @trocaEMais.
  ///
  /// In pt, this message translates to:
  /// **'e mais {n}…'**
  String trocaEMais(Object n);

  /// No description provided for @trocaOuAbraArquivo.
  ///
  /// In pt, this message translates to:
  /// **'Ou abra um arquivo deste aparelho'**
  String get trocaOuAbraArquivo;

  /// No description provided for @trocaNenhumArquivo.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum arquivo ainda. Pelo computador: adb push burrow-AAAA-MM-DD.txt {pasta}/'**
  String trocaNenhumArquivo(Object pasta);

  /// No description provided for @trocaBytes.
  ///
  /// In pt, this message translates to:
  /// **'{n} bytes'**
  String trocaBytes(Object n);

  /// No description provided for @trocaArquivoDeTexto.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo de texto'**
  String get trocaArquivoDeTexto;

  /// No description provided for @trocaNadaAinda.
  ///
  /// In pt, this message translates to:
  /// **'Nada ainda.'**
  String get trocaNadaAinda;

  /// No description provided for @comumAgoraNao.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get comumAgoraNao;

  /// No description provided for @driveNadaMudou.
  ///
  /// In pt, this message translates to:
  /// **'Nada mudou: este aparelho continua sem sincronizar.'**
  String get driveNadaMudou;

  /// No description provided for @driveDesconectado.
  ///
  /// In pt, this message translates to:
  /// **'Desconectado. O catálogo deste aparelho e o do Drive continuam como estavam; os outros aparelhos seguem sincronizando.'**
  String get driveDesconectado;

  /// No description provided for @driveExplicacao.
  ///
  /// In pt, this message translates to:
  /// **'Sincroniza sozinho: o que você libera no seu celular aparece no tablet da criança em poucos minutos. Fica numa pasta escondida do seu Google Drive, que só o {app} abre. O PIN não vai junto.'**
  String driveExplicacao(Object app);

  /// No description provided for @driveConectando.
  ///
  /// In pt, this message translates to:
  /// **'Conectando…'**
  String get driveConectando;

  /// No description provided for @driveConectar.
  ///
  /// In pt, this message translates to:
  /// **'Conectar ao Google'**
  String get driveConectar;

  /// No description provided for @drivePrecisaDeVoce.
  ///
  /// In pt, this message translates to:
  /// **'Precisa de você'**
  String get drivePrecisaDeVoce;

  /// No description provided for @driveLigado.
  ///
  /// In pt, this message translates to:
  /// **'Ligado'**
  String get driveLigado;

  /// No description provided for @driveComProblema.
  ///
  /// In pt, this message translates to:
  /// **'Com problema'**
  String get driveComProblema;

  /// No description provided for @driveConectarDeNovo.
  ///
  /// In pt, this message translates to:
  /// **'Conectar de novo'**
  String get driveConectarDeNovo;

  /// No description provided for @driveDesconectar.
  ///
  /// In pt, this message translates to:
  /// **'Desconectar'**
  String get driveDesconectar;

  /// No description provided for @driveConecteOsOutros.
  ///
  /// In pt, this message translates to:
  /// **'Conecte os outros aparelhos com a mesma conta. A Fire TV não tem os serviços do Google: para ela, use o arquivo de texto, aqui embaixo.'**
  String get driveConecteOsOutros;

  /// No description provided for @driveJaTemCatalogo.
  ///
  /// In pt, this message translates to:
  /// **'Já tem um catálogo no Drive'**
  String get driveJaTemCatalogo;

  /// No description provided for @driveJuntarPergunta.
  ///
  /// In pt, this message translates to:
  /// **'A conta {email} já guarda um catálogo do {app}. Juntar com o deste aparelho? O que só existe aqui sobe para o Drive, o que só existe lá chega aqui, e nada é apagado.'**
  String driveJuntarPergunta(Object email, Object app);

  /// No description provided for @driveJuntarPerguntaGravado.
  ///
  /// In pt, this message translates to:
  /// **'A conta {email} já guarda um catálogo do {app}, gravado {quando}. Juntar com o deste aparelho? O que só existe aqui sobe para o Drive, o que só existe lá chega aqui, e nada é apagado.'**
  String driveJuntarPerguntaGravado(Object email, Object app, Object quando);

  /// No description provided for @driveJuntar.
  ///
  /// In pt, this message translates to:
  /// **'Juntar'**
  String get driveJuntar;

  /// No description provided for @driveConectadoComo.
  ///
  /// In pt, this message translates to:
  /// **'Conectado como {email}.'**
  String driveConectadoComo(Object email);

  /// No description provided for @driveSincronizando.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizando…'**
  String get driveSincronizando;

  /// No description provided for @driveEmDia.
  ///
  /// In pt, this message translates to:
  /// **'Em dia {quando}.'**
  String driveEmDia(Object quando);

  /// No description provided for @driveSemInternet.
  ///
  /// In pt, this message translates to:
  /// **'Sem internet agora; o {app} tenta de novo sozinho.'**
  String driveSemInternet(Object app);

  /// No description provided for @driveReconectar.
  ///
  /// In pt, this message translates to:
  /// **'O Google pediu para conectar de novo. Até lá, este aparelho não recebe nem envia mudanças.'**
  String get driveReconectar;

  /// No description provided for @driveContaDiferente.
  ///
  /// In pt, this message translates to:
  /// **'O Google respondeu com outra conta, e não com {email}. Conecte de novo escolhendo essa conta.'**
  String driveContaDiferente(Object email);

  /// No description provided for @driveCheio.
  ///
  /// In pt, this message translates to:
  /// **'O seu Google Drive está sem espaço. Libere espaço e toque em \"Atualizar agora\".'**
  String get driveCheio;

  /// No description provided for @driveLimite.
  ///
  /// In pt, this message translates to:
  /// **'O Google pediu uma pausa; o {app} tenta de novo em alguns minutos.'**
  String driveLimite(Object app);

  /// No description provided for @driveAtualizarApp.
  ///
  /// In pt, this message translates to:
  /// **'Outro aparelho usa uma versão mais nova do {app}. Atualize o app neste aparelho para continuar sincronizando.'**
  String driveAtualizarApp(Object app);

  /// No description provided for @driveFalha.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para sincronizar agora. O {app} tenta de novo em alguns minutos.'**
  String driveFalha(Object app);

  /// No description provided for @driveFalhaDetalhe.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para sincronizar agora ({detalhe}). O {app} tenta de novo em alguns minutos.'**
  String driveFalhaDetalhe(Object detalhe, Object app);

  /// No description provided for @driveRecusouApp.
  ///
  /// In pt, this message translates to:
  /// **'O Google recusou este app (falta a configuração do {app} no Google Cloud). Nada foi enviado.'**
  String driveRecusouApp(Object app);

  /// No description provided for @driveConexaoNaoTerminou.
  ///
  /// In pt, this message translates to:
  /// **'A conexão com o Google não terminou, e nada foi enviado. Toque em \"Conectar ao Google\" para tentar de novo.'**
  String get driveConexaoNaoTerminou;

  /// No description provided for @driveSemInternetTente.
  ///
  /// In pt, this message translates to:
  /// **'Sem internet agora. Conecte o aparelho e tente de novo.'**
  String get driveSemInternetTente;

  /// No description provided for @driveCatalogoMaisNovo.
  ///
  /// In pt, this message translates to:
  /// **'O catálogo do seu Drive veio de uma versão mais nova do {app}. Atualize o app e tente de novo.'**
  String driveCatalogoMaisNovo(Object app);

  /// No description provided for @driveCheioTente.
  ///
  /// In pt, this message translates to:
  /// **'O seu Google Drive está sem espaço. Libere espaço e tente de novo.'**
  String get driveCheioTente;

  /// No description provided for @driveNaoDeuParaFalar.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para falar com o Google Drive agora. Tente de novo.'**
  String get driveNaoDeuParaFalar;

  /// No description provided for @driveQuandoHoje.
  ///
  /// In pt, this message translates to:
  /// **'às {hora}'**
  String driveQuandoHoje(Object hora);

  /// No description provided for @driveQuandoOutroDia.
  ///
  /// In pt, this message translates to:
  /// **'em {dia}/{mes} às {hora}'**
  String driveQuandoOutroDia(Object dia, Object mes, Object hora);

  /// No description provided for @comumVoltar.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get comumVoltar;

  /// No description provided for @comumDiaEMes.
  ///
  /// In pt, this message translates to:
  /// **'{dia}/{mes}'**
  String comumDiaEMes(Object dia, Object mes);

  /// No description provided for @diaDomingo.
  ///
  /// In pt, this message translates to:
  /// **'domingo'**
  String get diaDomingo;

  /// No description provided for @diaSegunda.
  ///
  /// In pt, this message translates to:
  /// **'segunda'**
  String get diaSegunda;

  /// No description provided for @diaTerca.
  ///
  /// In pt, this message translates to:
  /// **'terça'**
  String get diaTerca;

  /// No description provided for @diaQuarta.
  ///
  /// In pt, this message translates to:
  /// **'quarta'**
  String get diaQuarta;

  /// No description provided for @diaQuinta.
  ///
  /// In pt, this message translates to:
  /// **'quinta'**
  String get diaQuinta;

  /// No description provided for @diaSexta.
  ///
  /// In pt, this message translates to:
  /// **'sexta'**
  String get diaSexta;

  /// No description provided for @diaSabado.
  ///
  /// In pt, this message translates to:
  /// **'sábado'**
  String get diaSabado;

  /// No description provided for @diaSiglaDomingo.
  ///
  /// In pt, this message translates to:
  /// **'dom'**
  String get diaSiglaDomingo;

  /// No description provided for @diaSiglaSegunda.
  ///
  /// In pt, this message translates to:
  /// **'seg'**
  String get diaSiglaSegunda;

  /// No description provided for @diaSiglaTerca.
  ///
  /// In pt, this message translates to:
  /// **'ter'**
  String get diaSiglaTerca;

  /// No description provided for @diaSiglaQuarta.
  ///
  /// In pt, this message translates to:
  /// **'qua'**
  String get diaSiglaQuarta;

  /// No description provided for @diaSiglaQuinta.
  ///
  /// In pt, this message translates to:
  /// **'qui'**
  String get diaSiglaQuinta;

  /// No description provided for @diaSiglaSexta.
  ///
  /// In pt, this message translates to:
  /// **'sex'**
  String get diaSiglaSexta;

  /// No description provided for @diaSiglaSabado.
  ///
  /// In pt, this message translates to:
  /// **'sáb'**
  String get diaSiglaSabado;

  /// No description provided for @homeSeloVoltou.
  ///
  /// In pt, this message translates to:
  /// **'Voltou!'**
  String get homeSeloVoltou;

  /// No description provided for @rodizioPrateleiraTrocada.
  ///
  /// In pt, this message translates to:
  /// **'Prateleira trocada.'**
  String get rodizioPrateleiraTrocada;

  /// No description provided for @rodizioTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Rodízio — {categoria}'**
  String rodizioTitulo(Object categoria);

  /// No description provided for @rodizioExplicacao.
  ///
  /// In pt, this message translates to:
  /// **'Poucos vídeos à vista por vez. Os outros descansam e voltam semanas depois, com a etiqueta \"{etiqueta}\" — como no rodízio de brinquedos.'**
  String rodizioExplicacao(Object etiqueta);

  /// No description provided for @rodizioMostrarPoucos.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar poucos de cada vez'**
  String get rodizioMostrarPoucos;

  /// No description provided for @rodizioQuantosAVista.
  ///
  /// In pt, this message translates to:
  /// **'Quantos à vista'**
  String get rodizioQuantosAVista;

  /// No description provided for @rodizioTrocarToda.
  ///
  /// In pt, this message translates to:
  /// **'Trocar toda'**
  String get rodizioTrocarToda;

  /// No description provided for @rodizioResumoGirando.
  ///
  /// In pt, this message translates to:
  /// **'{aVista} na prateleira esta semana · {guardados} guardados · próxima troca {dia}, {data}'**
  String rodizioResumoGirando(
    Object aVista,
    Object guardados,
    Object dia,
    Object data,
  );

  /// No description provided for @rodizioResumoParado.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{Tem 1 vídeo liberado — o rodízio começa quando passar de {porVez}.} other{Tem {n} vídeos liberados — o rodízio começa quando passar de {porVez}.}}'**
  String rodizioResumoParado(int n, Object porVez);

  /// No description provided for @rodizioTrocarAgora.
  ///
  /// In pt, this message translates to:
  /// **'Trocar agora'**
  String get rodizioTrocarAgora;

  /// No description provided for @rodizioCategoriaVazia.
  ///
  /// In pt, this message translates to:
  /// **'Esta categoria ainda não tem vídeos.'**
  String get rodizioCategoriaVazia;

  /// No description provided for @rodizioNaoLiberado.
  ///
  /// In pt, this message translates to:
  /// **'não liberado — fora do rodízio'**
  String get rodizioNaoLiberado;

  /// No description provided for @rodizioAVista.
  ///
  /// In pt, this message translates to:
  /// **'à vista'**
  String get rodizioAVista;

  /// No description provided for @rodizioVoltouEstaSemana.
  ///
  /// In pt, this message translates to:
  /// **'voltou esta semana'**
  String get rodizioVoltouEstaSemana;

  /// No description provided for @rodizioNovo.
  ///
  /// In pt, this message translates to:
  /// **'novo, à vista por uns dias'**
  String get rodizioNovo;

  /// No description provided for @rodizioGuardadoProximaTroca.
  ///
  /// In pt, this message translates to:
  /// **'guardado — volta na próxima troca'**
  String get rodizioGuardadoProximaTroca;

  /// No description provided for @rodizioGuardadoSemanas.
  ///
  /// In pt, this message translates to:
  /// **'guardado — volta em {semanas} semanas'**
  String rodizioGuardadoSemanas(Object semanas);

  /// No description provided for @rodizioGuardado.
  ///
  /// In pt, this message translates to:
  /// **'guardado'**
  String get rodizioGuardado;

  /// No description provided for @tempoNenhumPerfil.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum perfil ainda. Crie um em Perfis para poder combinar o tempo dele.'**
  String get tempoNenhumPerfil;

  /// No description provided for @tempoExplicacao.
  ///
  /// In pt, this message translates to:
  /// **'O tempo conta enquanto o vídeo está rodando de verdade — pausa e menu não contam. Dois minutos antes de acabar aparece um aviso por cima do vídeo; quando acaba, ele para na hora e só volta com o PIN. A pausa depois de alguns vídeos não tranca nada: só encerra a sequência e devolve a criança à tela inicial.'**
  String get tempoExplicacao;

  /// No description provided for @tempoPorDia.
  ///
  /// In pt, this message translates to:
  /// **'Por dia'**
  String get tempoPorDia;

  /// No description provided for @tempoMinutos.
  ///
  /// In pt, this message translates to:
  /// **'{n} min'**
  String tempoMinutos(Object n);

  /// No description provided for @tempoHorario.
  ///
  /// In pt, this message translates to:
  /// **'Horário'**
  String get tempoHorario;

  /// No description provided for @tempoTirarHorario.
  ///
  /// In pt, this message translates to:
  /// **'Tirar horário'**
  String get tempoTirarHorario;

  /// No description provided for @tempoPorHorario.
  ///
  /// In pt, this message translates to:
  /// **'Pôr horário'**
  String get tempoPorHorario;

  /// No description provided for @tempoComeca.
  ///
  /// In pt, this message translates to:
  /// **'Começa'**
  String get tempoComeca;

  /// No description provided for @tempoTermina.
  ///
  /// In pt, this message translates to:
  /// **'Termina'**
  String get tempoTermina;

  /// No description provided for @tempoHora.
  ///
  /// In pt, this message translates to:
  /// **'{hora}h'**
  String tempoHora(Object hora);

  /// No description provided for @tempoAtravessaMeiaNoite.
  ///
  /// In pt, this message translates to:
  /// **'Essa faixa atravessa a meia-noite: vale das {inicio}h até as {fim}h do dia seguinte.'**
  String tempoAtravessaMeiaNoite(Object inicio, Object fim);

  /// No description provided for @tempoPausaApos.
  ///
  /// In pt, this message translates to:
  /// **'Pausa após'**
  String get tempoPausaApos;

  /// No description provided for @tempoVideos.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 vídeo} other{{n} vídeos}}'**
  String tempoVideos(int n);

  /// No description provided for @tempoAssistiuHoje.
  ///
  /// In pt, this message translates to:
  /// **'assistiu {usados} min hoje'**
  String tempoAssistiuHoje(Object usados);

  /// No description provided for @tempoUsouHoje.
  ///
  /// In pt, this message translates to:
  /// **'usou {usados} min hoje'**
  String tempoUsouHoje(Object usados);

  /// No description provided for @tempoAssistiuDeHoje.
  ///
  /// In pt, this message translates to:
  /// **'assistiu {usados} de {total} min hoje'**
  String tempoAssistiuDeHoje(Object usados, Object total);

  /// No description provided for @tempoUsouDeHoje.
  ///
  /// In pt, this message translates to:
  /// **'usou {usados} de {total} min hoje'**
  String tempoUsouDeHoje(Object usados, Object total);

  /// No description provided for @tempoEmJogos.
  ///
  /// In pt, this message translates to:
  /// **'({n} em jogos)'**
  String tempoEmJogos(Object n);

  /// No description provided for @tempoExtrasLiberados.
  ///
  /// In pt, this message translates to:
  /// **'+{n} min liberados'**
  String tempoExtrasLiberados(Object n);

  /// No description provided for @historicoNenhumPerfil.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum perfil ainda. Crie um em Perfis.'**
  String get historicoNenhumPerfil;

  /// No description provided for @historicoNadaAssistido.
  ///
  /// In pt, this message translates to:
  /// **'Nada assistido neste aparelho nos últimos 7 dias.'**
  String get historicoNadaAssistido;

  /// No description provided for @historicoSoNesteAparelho.
  ///
  /// In pt, this message translates to:
  /// **'Mostra só o que foi assistido neste aparelho. O histórico não vai junto no arquivo de texto.'**
  String get historicoSoNesteAparelho;

  /// No description provided for @historicoHoje.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get historicoHoje;

  /// No description provided for @historicoOntem.
  ///
  /// In pt, this message translates to:
  /// **'Ontem'**
  String get historicoOntem;

  /// No description provided for @historicoDiaDaSemana.
  ///
  /// In pt, this message translates to:
  /// **'{dia}, {data}'**
  String historicoDiaDaSemana(Object dia, Object data);

  /// No description provided for @historicoMenosDeUmMinuto.
  ///
  /// In pt, this message translates to:
  /// **'menos de 1 min'**
  String get historicoMenosDeUmMinuto;

  /// No description provided for @historicoHorasEMinutos.
  ///
  /// In pt, this message translates to:
  /// **'{h}h{m}'**
  String historicoHorasEMinutos(Object h, Object m);

  /// No description provided for @historicoAteOFim.
  ///
  /// In pt, this message translates to:
  /// **'até o fim'**
  String get historicoAteOFim;

  /// No description provided for @historicoBloqueadoDepois.
  ///
  /// In pt, this message translates to:
  /// **'bloqueado depois'**
  String get historicoBloqueadoDepois;

  /// No description provided for @seletorBotaoPais.
  ///
  /// In pt, this message translates to:
  /// **'Pais'**
  String get seletorBotaoPais;

  /// No description provided for @tutorialPinCriado.
  ///
  /// In pt, this message translates to:
  /// **'PIN criado!'**
  String get tutorialPinCriado;

  /// No description provided for @tutorialPinCriadoTexto.
  ///
  /// In pt, this message translates to:
  /// **'É com ele que você volta aqui. Sem o PIN, ninguém entra.'**
  String get tutorialPinCriadoTexto;

  /// No description provided for @tutorialAreaTrancada.
  ///
  /// In pt, this message translates to:
  /// **'A área dos pais fica trancada pelo PIN. Sem ele, ninguém entra.'**
  String get tutorialAreaTrancada;

  /// No description provided for @tutorialProcurePais.
  ///
  /// In pt, this message translates to:
  /// **'Procure \"{pais}\" na tela de escolher perfil'**
  String tutorialProcurePais(Object pais);

  /// No description provided for @tutorialProcurePaisTexto.
  ///
  /// In pt, this message translates to:
  /// **'Fica ao lado dos perfis das crianças. Na TV, navegue até ele com as setas e aperte OK.'**
  String get tutorialProcurePaisTexto;

  /// No description provided for @tutorialDigiteOPinCriado.
  ///
  /// In pt, this message translates to:
  /// **'Digite o PIN que você acabou de criar'**
  String get tutorialDigiteOPinCriado;

  /// No description provided for @tutorialDigiteOPin.
  ///
  /// In pt, this message translates to:
  /// **'Digite o PIN'**
  String get tutorialDigiteOPin;

  /// No description provided for @tutorialPortaVisivel.
  ///
  /// In pt, this message translates to:
  /// **'A porta é visível de propósito, para você achá-la de longe. Quem tranca é o PIN.'**
  String get tutorialPortaVisivel;

  /// No description provided for @tutorialColeOsLinks.
  ///
  /// In pt, this message translates to:
  /// **'Lá dentro, cole os links dos vídeos'**
  String get tutorialColeOsLinks;

  /// No description provided for @tutorialColeOsLinksTexto.
  ///
  /// In pt, this message translates to:
  /// **'Pode colar vários de uma vez, separados por ponto-e-vírgula ( ; ) ou um por linha. O app confere sozinho se cada vídeo toca e libera para as crianças.'**
  String get tutorialColeOsLinksTexto;

  /// No description provided for @tutorialCompartilhe.
  ///
  /// In pt, this message translates to:
  /// **'Achou um vídeo bom no YouTube? Compartilhe'**
  String get tutorialCompartilhe;

  /// No description provided for @tutorialCompartilheTexto.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Compartilhar e escolha o {app}. O link espera em \"Recebidos\" e só aparece para as crianças quando você liberar.'**
  String tutorialCompartilheTexto(Object app);

  /// No description provided for @tutorialAProvaDeCrianca.
  ///
  /// In pt, this message translates to:
  /// **'Deixe o aparelho à prova de criança'**
  String get tutorialAProvaDeCrianca;

  /// No description provided for @tutorialAProvaDeCriancaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Na área dos pais, aba Este aparelho: o {app} vira a tela inicial, tranca a saída do app e segura o volume. Vale para o aparelho que fica com a criança, não para o seu.'**
  String tutorialAProvaDeCriancaTexto(Object app);

  /// No description provided for @tutorialEntendi.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get tutorialEntendi;

  /// No description provided for @categoriasDesteVideo.
  ///
  /// In pt, this message translates to:
  /// **'Categorias deste vídeo'**
  String get categoriasDesteVideo;

  /// No description provided for @categoriasNenhuma.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma categoria ainda. Crie a primeira aí em cima.'**
  String get categoriasNenhuma;

  /// No description provided for @categoriasNova.
  ///
  /// In pt, this message translates to:
  /// **'Nova categoria'**
  String get categoriasNova;

  /// No description provided for @categoriasNomeDica.
  ///
  /// In pt, this message translates to:
  /// **'Nome (ex.: Música)'**
  String get categoriasNomeDica;

  /// No description provided for @categoriasCriar.
  ///
  /// In pt, this message translates to:
  /// **'Criar'**
  String get categoriasCriar;

  /// No description provided for @categoriasVazia.
  ///
  /// In pt, this message translates to:
  /// **'Vazia'**
  String get categoriasVazia;

  /// No description provided for @categoriasRodizioPorVez.
  ///
  /// In pt, this message translates to:
  /// **'rodízio de {n} por vez'**
  String categoriasRodizioPorVez(Object n);

  /// No description provided for @categoriasTirar.
  ///
  /// In pt, this message translates to:
  /// **'Tirar'**
  String get categoriasTirar;

  /// No description provided for @categoriasPorAqui.
  ///
  /// In pt, this message translates to:
  /// **'Pôr aqui'**
  String get categoriasPorAqui;

  /// No description provided for @categoriasRodizio.
  ///
  /// In pt, this message translates to:
  /// **'Rodízio'**
  String get categoriasRodizio;

  /// No description provided for @categoriasRemover.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get categoriasRemover;

  /// No description provided for @perfisEscrevaONome.
  ///
  /// In pt, this message translates to:
  /// **'Escreva o nome da criança antes de criar.'**
  String get perfisEscrevaONome;

  /// No description provided for @perfisNenhum.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum perfil ainda. Crie o primeiro aí em cima.'**
  String get perfisNenhum;

  /// No description provided for @perfisRemoverExplicacao.
  ///
  /// In pt, this message translates to:
  /// **'Remover tira o perfil da tela de escolha. Os vídeos liberados continuam valendo para os outros perfis.'**
  String get perfisRemoverExplicacao;

  /// No description provided for @perfisNovo.
  ///
  /// In pt, this message translates to:
  /// **'Novo perfil'**
  String get perfisNovo;

  /// No description provided for @perfisNomeDaCrianca.
  ///
  /// In pt, this message translates to:
  /// **'Nome da criança'**
  String get perfisNomeDaCrianca;

  /// No description provided for @perfisCor.
  ///
  /// In pt, this message translates to:
  /// **'Cor'**
  String get perfisCor;

  /// No description provided for @perfisTemCerteza.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza?'**
  String get perfisTemCerteza;

  /// No description provided for @perfisSimRemover.
  ///
  /// In pt, this message translates to:
  /// **'Sim, remover'**
  String get perfisSimRemover;

  /// No description provided for @seletorPinMaisTempo.
  ///
  /// In pt, this message translates to:
  /// **'PIN para liberar mais tempo'**
  String get seletorPinMaisTempo;

  /// No description provided for @seletorNenhumPerfil.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum perfil cadastrado ainda'**
  String get seletorNenhumPerfil;

  /// No description provided for @seletorQuemVaiAssistir.
  ///
  /// In pt, this message translates to:
  /// **'Quem vai assistir hoje?'**
  String get seletorQuemVaiAssistir;

  /// No description provided for @seletorResponsavel.
  ///
  /// In pt, this message translates to:
  /// **'Responsável: toque no cadeado ({pais}) para adicionar vídeos e criar os perfis. Você vai criar um PIN na primeira vez.'**
  String seletorResponsavel(Object pais);

  /// No description provided for @bloqueioForaDoDia.
  ///
  /// In pt, this message translates to:
  /// **'Hoje não é dia de assistir'**
  String get bloqueioForaDoDia;

  /// No description provided for @bloqueioForaDaJanela.
  ///
  /// In pt, this message translates to:
  /// **'Agora não é hora de assistir'**
  String get bloqueioForaDaJanela;

  /// No description provided for @bloqueioAcabouOTempo.
  ///
  /// In pt, this message translates to:
  /// **'Acabou o tempo de hoje'**
  String get bloqueioAcabouOTempo;

  /// No description provided for @bloqueioVoltaNoDia.
  ///
  /// In pt, this message translates to:
  /// **'{nome} pode voltar no dia combinado.'**
  String bloqueioVoltaNoDia(Object nome);

  /// No description provided for @bloqueioVoltaNoHorario.
  ///
  /// In pt, this message translates to:
  /// **'{nome} pode voltar no horário combinado.'**
  String bloqueioVoltaNoHorario(Object nome);

  /// No description provided for @bloqueioJaAssistiuTudo.
  ///
  /// In pt, this message translates to:
  /// **'{nome} já assistiu tudo o que dava hoje.'**
  String bloqueioJaAssistiuTudo(Object nome);

  /// No description provided for @bloqueioMaisTempo.
  ///
  /// In pt, this message translates to:
  /// **'Mais tempo'**
  String get bloqueioMaisTempo;

  /// No description provided for @homeJogos.
  ///
  /// In pt, this message translates to:
  /// **'Jogos'**
  String get homeJogos;

  /// No description provided for @homeCameraEFotos.
  ///
  /// In pt, this message translates to:
  /// **'Câmera e fotos'**
  String get homeCameraEFotos;

  /// No description provided for @homeBuscar.
  ///
  /// In pt, this message translates to:
  /// **'Buscar'**
  String get homeBuscar;

  /// No description provided for @homeTemas.
  ///
  /// In pt, this message translates to:
  /// **'Temas'**
  String get homeTemas;

  /// No description provided for @homeProcurarDica.
  ///
  /// In pt, this message translates to:
  /// **'Procurar desenhos, músicas...'**
  String get homeProcurarDica;

  /// No description provided for @homeFecharBusca.
  ///
  /// In pt, this message translates to:
  /// **'Fechar a busca'**
  String get homeFecharBusca;

  /// No description provided for @homeNadaEncontrado.
  ///
  /// In pt, this message translates to:
  /// **'Nada encontrado — tenta procurar outra coisa!'**
  String get homeNadaEncontrado;

  /// No description provided for @homeResultados.
  ///
  /// In pt, this message translates to:
  /// **'Resultados'**
  String get homeResultados;

  /// No description provided for @homeContinuarAssistindo.
  ///
  /// In pt, this message translates to:
  /// **'Continuar assistindo'**
  String get homeContinuarAssistindo;

  /// No description provided for @homeEscolhidosPraVoce.
  ///
  /// In pt, this message translates to:
  /// **'Escolhidos pra você'**
  String get homeEscolhidosPraVoce;

  /// No description provided for @homeSemVideo.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não tem vídeo aqui.'**
  String get homeSemVideo;

  /// No description provided for @homePecaAdicionar.
  ///
  /// In pt, this message translates to:
  /// **'Peça pra um responsável adicionar!'**
  String get homePecaAdicionar;

  /// No description provided for @homeFotos.
  ///
  /// In pt, this message translates to:
  /// **'Fotos'**
  String get homeFotos;

  /// No description provided for @appsExplicacao.
  ///
  /// In pt, this message translates to:
  /// **'Os apps marcados aparecem na home da criança: a câmera e a galeria em \"{fotos}\", o resto em \"{jogos}\". Eles abrem por cima do {app}, e o botão de início traz a criança de volta. A escolha vale só para este aparelho.'**
  String appsExplicacao(Object fotos, Object jogos, Object app);

  /// No description provided for @appsTravaLigada.
  ///
  /// In pt, this message translates to:
  /// **'A trava no {app} está ligada: com ela, o Android não deixa outro app abrir, e os apps ficam escondidos da criança até você desligar a trava nos ajustes.'**
  String appsTravaLigada(Object app);

  /// No description provided for @appsNenhumPerfil.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum perfil ainda. Crie um em Perfis para escolher os apps dele.'**
  String get appsNenhumPerfil;

  /// No description provided for @appsNenhumApp.
  ///
  /// In pt, this message translates to:
  /// **'Não achei apps neste aparelho além dos que só os pais usam, como a Play Store e os ajustes do Android.'**
  String get appsNenhumApp;

  /// No description provided for @appsEm.
  ///
  /// In pt, this message translates to:
  /// **'Em {secao}'**
  String appsEm(Object secao);

  /// No description provided for @appsEscondido.
  ///
  /// In pt, this message translates to:
  /// **'Escondido'**
  String get appsEscondido;

  /// No description provided for @temaArcoIris.
  ///
  /// In pt, this message translates to:
  /// **'Arco-íris'**
  String get temaArcoIris;

  /// No description provided for @temaGatinhos.
  ///
  /// In pt, this message translates to:
  /// **'Gatinhos'**
  String get temaGatinhos;

  /// No description provided for @temaCachorrinhos.
  ///
  /// In pt, this message translates to:
  /// **'Cachorrinhos'**
  String get temaCachorrinhos;

  /// No description provided for @temaBosque.
  ///
  /// In pt, this message translates to:
  /// **'Bosque'**
  String get temaBosque;

  /// No description provided for @temaFundoDoMar.
  ///
  /// In pt, this message translates to:
  /// **'Fundo do mar'**
  String get temaFundoDoMar;

  /// No description provided for @temaEspaco.
  ///
  /// In pt, this message translates to:
  /// **'Espaço'**
  String get temaEspaco;

  /// No description provided for @temaDinossauros.
  ///
  /// In pt, this message translates to:
  /// **'Dinossauros'**
  String get temaDinossauros;

  /// No description provided for @temaMonsterTrucks.
  ///
  /// In pt, this message translates to:
  /// **'Monster trucks'**
  String get temaMonsterTrucks;

  /// No description provided for @temaObras.
  ///
  /// In pt, this message translates to:
  /// **'Obras'**
  String get temaObras;

  /// No description provided for @temaTrenzinho.
  ///
  /// In pt, this message translates to:
  /// **'Trenzinho'**
  String get temaTrenzinho;

  /// No description provided for @temaCorrida.
  ///
  /// In pt, this message translates to:
  /// **'Corrida'**
  String get temaCorrida;

  /// No description provided for @temaDoces.
  ///
  /// In pt, this message translates to:
  /// **'Terra dos doces'**
  String get temaDoces;

  /// No description provided for @temaBale.
  ///
  /// In pt, this message translates to:
  /// **'Balé'**
  String get temaBale;

  /// No description provided for @temaCasaNaArvore.
  ///
  /// In pt, this message translates to:
  /// **'Casa na árvore'**
  String get temaCasaNaArvore;

  /// No description provided for @temaAurora.
  ///
  /// In pt, this message translates to:
  /// **'Neve'**
  String get temaAurora;

  /// No description provided for @temaSavana.
  ///
  /// In pt, this message translates to:
  /// **'Savana'**
  String get temaSavana;

  /// No description provided for @temaCidade.
  ///
  /// In pt, this message translates to:
  /// **'Cidade'**
  String get temaCidade;

  /// No description provided for @temaBorboletas.
  ///
  /// In pt, this message translates to:
  /// **'Borboletas'**
  String get temaBorboletas;

  /// No description provided for @temaCampo.
  ///
  /// In pt, this message translates to:
  /// **'Campo'**
  String get temaCampo;

  /// No description provided for @temaEstradinha.
  ///
  /// In pt, this message translates to:
  /// **'Estradinha'**
  String get temaEstradinha;

  /// No description provided for @temaAmanhecer.
  ///
  /// In pt, this message translates to:
  /// **'Amanhecer'**
  String get temaAmanhecer;

  /// No description provided for @temaCeuDeBolinhas.
  ///
  /// In pt, this message translates to:
  /// **'Céu de bolinhas'**
  String get temaCeuDeBolinhas;

  /// No description provided for @temaJardim.
  ///
  /// In pt, this message translates to:
  /// **'Jardim'**
  String get temaJardim;

  /// No description provided for @temaOficina.
  ///
  /// In pt, this message translates to:
  /// **'Oficina'**
  String get temaOficina;

  /// No description provided for @temaJanela.
  ///
  /// In pt, this message translates to:
  /// **'Noite na janela'**
  String get temaJanela;

  /// No description provided for @temaNeon.
  ///
  /// In pt, this message translates to:
  /// **'Neon'**
  String get temaNeon;

  /// No description provided for @temaOndasRosa.
  ///
  /// In pt, this message translates to:
  /// **'Ondas rosa'**
  String get temaOndasRosa;

  /// No description provided for @temaOndasAzuis.
  ///
  /// In pt, this message translates to:
  /// **'Ondas azuis'**
  String get temaOndasAzuis;

  /// No description provided for @temasPinParaFoto.
  ///
  /// In pt, this message translates to:
  /// **'PIN para usar uma foto'**
  String get temasPinParaFoto;

  /// No description provided for @temasEscolhaOFundo.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o seu fundo'**
  String get temasEscolhaOFundo;

  /// No description provided for @temasMinhaFoto.
  ///
  /// In pt, this message translates to:
  /// **'Minha foto'**
  String get temasMinhaFoto;

  /// No description provided for @temasFoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get temasFoto;

  /// No description provided for @temasOutraFoto.
  ///
  /// In pt, this message translates to:
  /// **'Outra foto'**
  String get temasOutraFoto;

  /// No description provided for @pinMuitasTentativas.
  ///
  /// In pt, this message translates to:
  /// **'Muitas tentativas. Espere {segundos}s.'**
  String pinMuitasTentativas(Object segundos);

  /// No description provided for @pinIncorreto.
  ///
  /// In pt, this message translates to:
  /// **'PIN incorreto.'**
  String get pinIncorreto;

  /// No description provided for @pinEsqueci.
  ///
  /// In pt, this message translates to:
  /// **'Esqueci o PIN'**
  String get pinEsqueci;

  /// No description provided for @todosAppsNaoAbriu.
  ///
  /// In pt, this message translates to:
  /// **'O Android não abriu {app}. Ele pode ter sido desinstalado.'**
  String todosAppsNaoAbriu(Object app);

  /// No description provided for @todosAppsExplicacao.
  ///
  /// In pt, this message translates to:
  /// **'Os apps abrem por cima do {app} e não ficam nos apps recentes, para a criança não achar depois. Para voltar, use o botão de início.'**
  String todosAppsExplicacao(Object app);

  /// No description provided for @todosAppsNenhum.
  ///
  /// In pt, this message translates to:
  /// **'Não achei outros apps neste aparelho.'**
  String get todosAppsNenhum;

  /// No description provided for @todosAppsNesteAparelho.
  ///
  /// In pt, this message translates to:
  /// **'Neste aparelho'**
  String get todosAppsNesteAparelho;

  /// No description provided for @playerFaltamMinutos.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{Falta 1 minutinho} other{Faltam {n} minutinhos}}'**
  String playerFaltamMinutos(int n);

  /// No description provided for @playerHoraDeUmaPausa.
  ///
  /// In pt, this message translates to:
  /// **'Hora de uma pausa'**
  String get playerHoraDeUmaPausa;

  /// No description provided for @pinCrie.
  ///
  /// In pt, this message translates to:
  /// **'Crie um PIN de 4 dígitos'**
  String get pinCrie;

  /// No description provided for @pinConfirme.
  ///
  /// In pt, this message translates to:
  /// **'Digite de novo para confirmar'**
  String get pinConfirme;

  /// No description provided for @pinQuantoE.
  ///
  /// In pt, this message translates to:
  /// **'Só pra confirmar: quanto é {a} + {b}?'**
  String pinQuantoE(Object a, Object b);

  /// No description provided for @pinNaoFoiEssa.
  ///
  /// In pt, this message translates to:
  /// **'Não foi essa — tenta de novo.'**
  String get pinNaoFoiEssa;

  /// No description provided for @adicionarA.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar a {categoria}'**
  String adicionarA(Object categoria);

  /// No description provided for @adicionarSemCategoria.
  ///
  /// In pt, this message translates to:
  /// **'Vídeos que ainda não estão em nenhuma categoria'**
  String get adicionarSemCategoria;

  /// No description provided for @adicionarDesmarcarTodos.
  ///
  /// In pt, this message translates to:
  /// **'Desmarcar todos'**
  String get adicionarDesmarcarTodos;

  /// No description provided for @adicionarMarcarTodos.
  ///
  /// In pt, this message translates to:
  /// **'Marcar todos'**
  String get adicionarMarcarTodos;

  /// No description provided for @adicionarContagem.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar ({n})'**
  String adicionarContagem(Object n);

  /// No description provided for @adicionarTodosJaEstao.
  ///
  /// In pt, this message translates to:
  /// **'Todos os vídeos aprovados já estão em alguma categoria.'**
  String get adicionarTodosJaEstao;

  /// No description provided for @marcaSlogan.
  ///
  /// In pt, this message translates to:
  /// **'Só os vídeos que você escolheu.'**
  String get marcaSlogan;

  /// No description provided for @pausaPinParaTirar.
  ///
  /// In pt, this message translates to:
  /// **'PIN para tirar a pausa'**
  String get pausaPinParaTirar;

  /// No description provided for @pausaHora.
  ///
  /// In pt, this message translates to:
  /// **'Hora de uma pausa!'**
  String get pausaHora;

  /// No description provided for @pausaOsPaisPediram.
  ///
  /// In pt, this message translates to:
  /// **'Os pais pediram uma pausinha.'**
  String get pausaOsPaisPediram;

  /// No description provided for @pausaSegureParaTirar.
  ///
  /// In pt, this message translates to:
  /// **'{pais}: segure para tirar a pausa com o PIN'**
  String pausaSegureParaTirar(Object pais);

  /// No description provided for @travaTravando.
  ///
  /// In pt, this message translates to:
  /// **'Travando…'**
  String get travaTravando;

  /// No description provided for @travaConfirmeNoAndroid.
  ///
  /// In pt, this message translates to:
  /// **'Confirme na pergunta do Android'**
  String get travaConfirmeNoAndroid;

  /// No description provided for @travaTravadoNo.
  ///
  /// In pt, this message translates to:
  /// **'Travado no {app}!'**
  String travaTravadoNo(Object app);

  /// No description provided for @travaParaDestravar.
  ///
  /// In pt, this message translates to:
  /// **'Para destravar: o mesmo gesto e o PIN'**
  String get travaParaDestravar;

  /// No description provided for @travaDestravado.
  ///
  /// In pt, this message translates to:
  /// **'Destravado!'**
  String get travaDestravado;

  /// No description provided for @travaSenhaDeTela.
  ///
  /// In pt, this message translates to:
  /// **'Se o Android pedir, digite a senha de tela'**
  String get travaSenhaDeTela;

  /// No description provided for @travaPinParaDestravar.
  ///
  /// In pt, this message translates to:
  /// **'PIN para destravar'**
  String get travaPinParaDestravar;

  /// No description provided for @preVooOk.
  ///
  /// In pt, this message translates to:
  /// **'Carregou em cue e aceita incorporação.'**
  String get preVooOk;

  /// No description provided for @preVooNaoConfirmou.
  ///
  /// In pt, this message translates to:
  /// **'Não confirmou em {segundos}s. Costuma ser restrição de idade, que não dispara erro — o player apenas fica parado.'**
  String preVooNaoConfirmou(Object segundos);

  /// No description provided for @preVooNaoComecou.
  ///
  /// In pt, this message translates to:
  /// **'Não começou a tocar em {segundos}s. Costuma ser restrição de idade ou rede lenta.'**
  String preVooNaoComecou(Object segundos);

  /// No description provided for @preVooErro2.
  ///
  /// In pt, this message translates to:
  /// **'Parâmetro inválido (2): o id não tem 11 caracteres válidos.'**
  String get preVooErro2;

  /// No description provided for @preVooErro5.
  ///
  /// In pt, this message translates to:
  /// **'Erro do player HTML5 (5). Inconclusivo — vale um retry.'**
  String get preVooErro5;

  /// No description provided for @preVooErro100.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo inexistente ou privado (100).'**
  String get preVooErro100;

  /// No description provided for @preVooErro105.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo não encontrado (105).'**
  String get preVooErro105;

  /// No description provided for @preVooErro101.
  ///
  /// In pt, this message translates to:
  /// **'O dono desativou a incorporação (101).'**
  String get preVooErro101;

  /// No description provided for @preVooErro150.
  ///
  /// In pt, this message translates to:
  /// **'Incorporação recusada (150). Pode ser bloqueio do dono ou id inexistente — confira o resultado do oEmbed.'**
  String get preVooErro150;

  /// No description provided for @preVooErro152.
  ///
  /// In pt, this message translates to:
  /// **'O dono desativou a incorporação (152).'**
  String get preVooErro152;

  /// No description provided for @preVooErroDesconhecido.
  ///
  /// In pt, this message translates to:
  /// **'Código de erro não reconhecido. Inconclusivo.'**
  String get preVooErroDesconhecido;

  /// No description provided for @aptidaoOk.
  ///
  /// In pt, this message translates to:
  /// **'Toca'**
  String get aptidaoOk;

  /// No description provided for @aptidaoSemEmbed.
  ///
  /// In pt, this message translates to:
  /// **'Só no YouTube'**
  String get aptidaoSemEmbed;

  /// No description provided for @aptidaoIndisponivel.
  ///
  /// In pt, this message translates to:
  /// **'Indisponível'**
  String get aptidaoIndisponivel;

  /// No description provided for @aptidaoNaoVerificado.
  ///
  /// In pt, this message translates to:
  /// **'Não verificado'**
  String get aptidaoNaoVerificado;

  /// No description provided for @playerPecaAdulto.
  ///
  /// In pt, this message translates to:
  /// **'Peça para um adulto apertar OK'**
  String get playerPecaAdulto;

  /// No description provided for @playerIndisponivel.
  ///
  /// In pt, this message translates to:
  /// **'Esse vídeo não está disponível'**
  String get playerIndisponivel;

  /// No description provided for @playerASeguir.
  ///
  /// In pt, this message translates to:
  /// **'A seguir'**
  String get playerASeguir;

  /// No description provided for @playerSemMaisVideos.
  ///
  /// In pt, this message translates to:
  /// **'Não há mais vídeos por aqui'**
  String get playerSemMaisVideos;

  /// No description provided for @playerCortadoEm.
  ///
  /// In pt, this message translates to:
  /// **'cortado em {ponto} de {duracao} — a grade do YouTube nunca foi desenhada'**
  String playerCortadoEm(Object ponto, Object duracao);

  /// No description provided for @playerVerDeNovo.
  ///
  /// In pt, this message translates to:
  /// **'Ver de novo'**
  String get playerVerDeNovo;

  /// No description provided for @playerTocar.
  ///
  /// In pt, this message translates to:
  /// **'Tocar'**
  String get playerTocar;

  /// No description provided for @resumoPerfis.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 perfil} other{{n} perfis}}'**
  String resumoPerfis(int n);

  /// No description provided for @resumoCategorias.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 categoria} other{{n} categorias}}'**
  String resumoCategorias(int n);

  /// No description provided for @resumoAprovados.
  ///
  /// In pt, this message translates to:
  /// **'{n} aprovados'**
  String resumoAprovados(Object n);

  /// No description provided for @resumoBloqueados.
  ///
  /// In pt, this message translates to:
  /// **'{n} bloqueados'**
  String resumoBloqueados(Object n);

  /// No description provided for @resumoEsperandoRevisao.
  ///
  /// In pt, this message translates to:
  /// **'{n} esperando revisão'**
  String resumoEsperandoRevisao(Object n);

  /// No description provided for @resumoFontes.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 canal ou playlist cadastrado} other{{n} canais e playlists cadastrados}}'**
  String resumoFontes(int n);

  /// No description provided for @resumoRemocoes.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 remoção — coisas retiradas no outro aparelho, que vão sumir também aqui} other{{n} remoções — coisas retiradas no outro aparelho, que vão sumir também aqui}}'**
  String resumoRemocoes(int n);

  /// No description provided for @resumoSemLimite.
  ///
  /// In pt, this message translates to:
  /// **'sem limite de tempo'**
  String get resumoSemLimite;

  /// No description provided for @resumoMinutosPorDia.
  ///
  /// In pt, this message translates to:
  /// **'{n} min/dia'**
  String resumoMinutosPorDia(Object n);

  /// No description provided for @resumoDasAs.
  ///
  /// In pt, this message translates to:
  /// **'das {inicio}h às {fim}h'**
  String resumoDasAs(Object inicio, Object fim);

  /// No description provided for @trocaRecusaLinha.
  ///
  /// In pt, this message translates to:
  /// **'linha {linha} — {motivo}'**
  String trocaRecusaLinha(Object linha, Object motivo);

  /// No description provided for @trocaTextoGrandeDemais.
  ///
  /// In pt, this message translates to:
  /// **'texto grande demais'**
  String get trocaTextoGrandeDemais;

  /// No description provided for @trocaNaoVeioNada.
  ///
  /// In pt, this message translates to:
  /// **'não veio nada'**
  String get trocaNaoVeioNada;

  /// No description provided for @trocaLinhasDemais.
  ///
  /// In pt, this message translates to:
  /// **'linhas demais'**
  String get trocaLinhasDemais;

  /// No description provided for @trocaParteIncompleta.
  ///
  /// In pt, this message translates to:
  /// **'a parte {parte} chegou incompleta ou alterada. Cole ela de novo, do começo ao fim.'**
  String trocaParteIncompleta(Object parte);

  /// No description provided for @trocaParteDeOutraExportacao.
  ///
  /// In pt, this message translates to:
  /// **'esta parte é de outra exportação. Use as partes de uma exportação só, ou comece de novo.'**
  String get trocaParteDeOutraExportacao;

  /// No description provided for @trocaParteNaoCombina.
  ///
  /// In pt, this message translates to:
  /// **'esta parte não combina com as que já foram coladas.'**
  String get trocaParteNaoCombina;

  /// No description provided for @trocaAindaFaltamPartes.
  ///
  /// In pt, this message translates to:
  /// **'ainda faltam partes'**
  String get trocaAindaFaltamPartes;

  /// No description provided for @trocaRegistrosNaoBatem.
  ///
  /// In pt, this message translates to:
  /// **'o arquivo diz ter {registros} registros e chegaram {chegaram}. Recomece a colagem.'**
  String trocaRegistrosNaoBatem(Object registros, Object chegaram);

  /// No description provided for @trocaConjuntoNaoConfere.
  ///
  /// In pt, this message translates to:
  /// **'o conjunto não confere. Recomece a colagem, ou exporte de novo.'**
  String get trocaConjuntoNaoConfere;

  /// No description provided for @trocaArquivoGrandeDemais.
  ///
  /// In pt, this message translates to:
  /// **'o arquivo é grande demais para um catálogo'**
  String get trocaArquivoGrandeDemais;

  /// No description provided for @trocaArquivoNaoETexto.
  ///
  /// In pt, this message translates to:
  /// **'o arquivo não é texto. Ele foi salvo por este app?'**
  String get trocaArquivoNaoETexto;

  /// No description provided for @trocaArquivoNaoAbriu.
  ///
  /// In pt, this message translates to:
  /// **'não deu para abrir o arquivo. Ele ainda está na pasta?'**
  String get trocaArquivoNaoAbriu;

  /// No description provided for @trocaLinhaApontaPara.
  ///
  /// In pt, this message translates to:
  /// **'{tipo, select, video{uma linha aponta para vídeo que não veio no arquivo nem existe aqui} categoria{uma linha aponta para categoria que não veio no arquivo nem existe aqui} fonte{uma linha aponta para fonte que não veio no arquivo nem existe aqui} perfil{uma linha aponta para perfil que não veio no arquivo nem existe aqui} other{uma linha aponta para algo que não veio no arquivo nem existe aqui}}'**
  String trocaLinhaApontaPara(String tipo);

  /// No description provided for @trocaOrigemNaoExiste.
  ///
  /// In pt, this message translates to:
  /// **'um vídeo veio marcado com uma origem que não existe aqui; ele entra sem a origem'**
  String get trocaOrigemNaoExiste;

  /// No description provided for @driveMuitasMudancas.
  ///
  /// In pt, this message translates to:
  /// **'Muitas mudanças ao mesmo tempo em outro aparelho. Tentando de novo daqui a pouco.'**
  String get driveMuitasMudancas;

  /// No description provided for @formatoLinhaLonga.
  ///
  /// In pt, this message translates to:
  /// **'linha longa demais ({n} caracteres)'**
  String formatoLinhaLonga(Object n);

  /// No description provided for @formatoJsonInvalido.
  ///
  /// In pt, this message translates to:
  /// **'não é JSON válido: {erro}'**
  String formatoJsonInvalido(Object erro);

  /// No description provided for @formatoEsperavaObjeto.
  ///
  /// In pt, this message translates to:
  /// **'esperava um objeto JSON'**
  String get formatoEsperavaObjeto;

  /// No description provided for @formatoFaltaTipo.
  ///
  /// In pt, this message translates to:
  /// **'falta o campo \"t\" dizendo o tipo da linha'**
  String get formatoFaltaTipo;

  /// No description provided for @formatoTipoDesconhecido.
  ///
  /// In pt, this message translates to:
  /// **'tipo de linha desconhecido: \"{tipo}\"'**
  String formatoTipoDesconhecido(Object tipo);

  /// No description provided for @formatoCabecalhoLongo.
  ///
  /// In pt, this message translates to:
  /// **'cabeçalho longo demais'**
  String get formatoCabecalhoLongo;

  /// No description provided for @formatoPrimeiraLinhaNaoEJson.
  ///
  /// In pt, this message translates to:
  /// **'a primeira linha não é JSON. O texto começou no lugar certo?'**
  String get formatoPrimeiraLinhaNaoEJson;

  /// No description provided for @formatoCabecalhoNaoEObjeto.
  ///
  /// In pt, this message translates to:
  /// **'o cabeçalho não é um objeto JSON'**
  String get formatoCabecalhoNaoEObjeto;

  /// No description provided for @formatoDesconhecido.
  ///
  /// In pt, this message translates to:
  /// **'formato desconhecido: {formato}'**
  String formatoDesconhecido(Object formato);

  /// No description provided for @formatoCabecalhoSem.
  ///
  /// In pt, this message translates to:
  /// **'cabeçalho sem \"{campo}\" válido'**
  String formatoCabecalhoSem(Object campo);

  /// No description provided for @formatoVersaoMaisNova.
  ///
  /// In pt, this message translates to:
  /// **'arquivo de uma versão mais nova do app (esquema {esquema}, este aparelho lê até {local}). Atualize o app.'**
  String formatoVersaoMaisNova(Object esquema, Object local);

  /// No description provided for @formatoNumeracaoInvalida.
  ///
  /// In pt, this message translates to:
  /// **'numeração de partes inválida'**
  String get formatoNumeracaoInvalida;

  /// No description provided for @formatoParteSemLote.
  ///
  /// In pt, this message translates to:
  /// **'parte sem \"lote\": não dá para saber de qual exportação ela veio'**
  String get formatoParteSemLote;

  /// No description provided for @formatoParteSem.
  ///
  /// In pt, this message translates to:
  /// **'parte sem \"{campo}\"'**
  String formatoParteSem(Object campo);

  /// No description provided for @validadorIdDeFonte.
  ///
  /// In pt, this message translates to:
  /// **'\"{id}\" não é um id válido para fonte do tipo {tipo}'**
  String validadorIdDeFonte(Object id, Object tipo);

  /// No description provided for @validadorCampo.
  ///
  /// In pt, this message translates to:
  /// **'campo \"{campo}\": {problema}'**
  String validadorCampo(Object campo, Object problema);

  /// No description provided for @validadorFaltando.
  ///
  /// In pt, this message translates to:
  /// **'faltando'**
  String get validadorFaltando;

  /// No description provided for @validadorEsperavaTexto.
  ///
  /// In pt, this message translates to:
  /// **'esperava texto'**
  String get validadorEsperavaTexto;

  /// No description provided for @validadorVazio.
  ///
  /// In pt, this message translates to:
  /// **'vazio'**
  String get validadorVazio;

  /// No description provided for @validadorPassaDe.
  ///
  /// In pt, this message translates to:
  /// **'passa de {max} caracteres'**
  String validadorPassaDe(Object max);

  /// No description provided for @validadorNaoParece.
  ///
  /// In pt, this message translates to:
  /// **'não parece {oQueEra}: \"{valor}\"'**
  String validadorNaoParece(Object oQueEra, Object valor);

  /// No description provided for @validadorIdDeVideo.
  ///
  /// In pt, this message translates to:
  /// **'um id de vídeo do YouTube'**
  String get validadorIdDeVideo;

  /// No description provided for @validadorIdDeCanal.
  ///
  /// In pt, this message translates to:
  /// **'id de canal'**
  String get validadorIdDeCanal;

  /// No description provided for @validadorUmTema.
  ///
  /// In pt, this message translates to:
  /// **'um tema'**
  String get validadorUmTema;

  /// No description provided for @validadorNomeDeFoto.
  ///
  /// In pt, this message translates to:
  /// **'o nome de uma foto'**
  String get validadorNomeDeFoto;

  /// No description provided for @validadorEsperavaInteiro.
  ///
  /// In pt, this message translates to:
  /// **'esperava um número inteiro'**
  String get validadorEsperavaInteiro;

  /// No description provided for @validadorForaDaFaixa.
  ///
  /// In pt, this message translates to:
  /// **'fora da faixa {min}…{max}'**
  String validadorForaDaFaixa(Object min, Object max);

  /// No description provided for @validadorEsperavaBooleano.
  ///
  /// In pt, this message translates to:
  /// **'esperava true ou false'**
  String get validadorEsperavaBooleano;

  /// No description provided for @validadorValorDesconhecido.
  ///
  /// In pt, this message translates to:
  /// **'valor desconhecido \"{valor}\"'**
  String validadorValorDesconhecido(Object valor);

  /// No description provided for @validadorEsperavaData.
  ///
  /// In pt, this message translates to:
  /// **'esperava uma data em texto'**
  String get validadorEsperavaData;

  /// No description provided for @validadorDataIlegivel.
  ///
  /// In pt, this message translates to:
  /// **'data ilegível \"{valor}\"'**
  String validadorDataIlegivel(Object valor);

  /// No description provided for @validadorDataVelha.
  ///
  /// In pt, this message translates to:
  /// **'data velha demais ({valor})'**
  String validadorDataVelha(Object valor);

  /// No description provided for @validadorDataNoFuturo.
  ///
  /// In pt, this message translates to:
  /// **'data no futuro ({valor})'**
  String validadorDataNoFuturo(Object valor);

  /// No description provided for @validadorNaoEUrlDoYoutube.
  ///
  /// In pt, this message translates to:
  /// **'não é um endereço https do YouTube'**
  String get validadorNaoEUrlDoYoutube;

  /// No description provided for @validadorEsperavaDias.
  ///
  /// In pt, this message translates to:
  /// **'esperava uma lista de dias'**
  String get validadorEsperavaDias;

  /// No description provided for @validadorDiaInvalido.
  ///
  /// In pt, this message translates to:
  /// **'dia inválido \"{dia}\" (0 = domingo, 6 = sábado)'**
  String validadorDiaInvalido(Object dia);

  /// No description provided for @validadorDiasVazio.
  ///
  /// In pt, this message translates to:
  /// **'lista de dias vazia'**
  String get validadorDiasVazio;

  /// No description provided for @ingestaoSemConexao.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível falar com o YouTube agora.'**
  String get ingestaoSemConexao;

  /// No description provided for @ingestaoExistePublico.
  ///
  /// In pt, this message translates to:
  /// **'Existe e é público. Falta o pré-voo confirmar o embed.'**
  String get ingestaoExistePublico;

  /// No description provided for @ingestaoSemTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Sem título'**
  String get ingestaoSemTitulo;

  /// No description provided for @ingestaoRespostaIlegivel.
  ///
  /// In pt, this message translates to:
  /// **'O YouTube respondeu algo que não deu para ler.'**
  String get ingestaoRespostaIlegivel;

  /// No description provided for @ingestaoEmbedDesativado.
  ///
  /// In pt, this message translates to:
  /// **'O dono desativou a incorporação deste vídeo.'**
  String get ingestaoEmbedDesativado;

  /// No description provided for @ingestaoPrivadoOuApagado.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo privado ou apagado.'**
  String get ingestaoPrivadoOuApagado;

  /// No description provided for @ingestaoInconclusivo.
  ///
  /// In pt, this message translates to:
  /// **'O YouTube respondeu {status}. Inconclusivo — vale tentar de novo mais tarde.'**
  String ingestaoInconclusivo(Object status);

  /// No description provided for @ingestaoNaoEraFeed.
  ///
  /// In pt, this message translates to:
  /// **'A resposta não era um feed. O canal ou a playlist pode não existir mais.'**
  String get ingestaoNaoEraFeed;

  /// No description provided for @ingestaoNaoEraFeedDoYoutube.
  ///
  /// In pt, this message translates to:
  /// **'A resposta não era um feed do YouTube.'**
  String get ingestaoNaoEraFeedDoYoutube;

  /// No description provided for @ingestaoFeedVazio.
  ///
  /// In pt, this message translates to:
  /// **'O feed veio vazio — canal sem vídeos públicos, ou playlist sem itens.'**
  String get ingestaoFeedVazio;

  /// No description provided for @ingestaoEhFonte.
  ///
  /// In pt, this message translates to:
  /// **'É um canal ou playlist. Cadastre como fonte.'**
  String get ingestaoEhFonte;

  /// No description provided for @ingestaoVideoEPlaylist.
  ///
  /// In pt, this message translates to:
  /// **'Esse link tem vídeo e playlist. Qual dos dois?'**
  String get ingestaoVideoEPlaylist;

  /// No description provided for @ingestaoTituloProvisorio.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo {id}'**
  String ingestaoTituloProvisorio(Object id);

  /// No description provided for @ingestaoAoVivo.
  ///
  /// In pt, this message translates to:
  /// **'Adicionado, mas é transmissão ao vivo — a duração muda e o conteúdo não passou por revisão antes de ir ao ar.'**
  String get ingestaoAoVivo;

  /// No description provided for @linkVazio.
  ///
  /// In pt, this message translates to:
  /// **'Link vazio.'**
  String get linkVazio;

  /// No description provided for @linkNaoParece.
  ///
  /// In pt, this message translates to:
  /// **'Não parece um link.'**
  String get linkNaoParece;

  /// No description provided for @linkHostDeFora.
  ///
  /// In pt, this message translates to:
  /// **'{host} não é um endereço do YouTube.'**
  String linkHostDeFora(Object host);

  /// No description provided for @linkSemVideo.
  ///
  /// In pt, this message translates to:
  /// **'Link sem vídeo.'**
  String get linkSemVideo;

  /// No description provided for @linkSemNada.
  ///
  /// In pt, this message translates to:
  /// **'Link sem vídeo, playlist ou canal.'**
  String get linkSemNada;

  /// No description provided for @linkVideoSemId.
  ///
  /// In pt, this message translates to:
  /// **'Link de vídeo sem o id.'**
  String get linkVideoSemId;

  /// No description provided for @linkSemId.
  ///
  /// In pt, this message translates to:
  /// **'Link sem o id.'**
  String get linkSemId;

  /// No description provided for @linkPlaylistSemId.
  ///
  /// In pt, this message translates to:
  /// **'Link de playlist sem o id.'**
  String get linkPlaylistSemId;

  /// No description provided for @linkSemCanal.
  ///
  /// In pt, this message translates to:
  /// **'Link sem o canal.'**
  String get linkSemCanal;

  /// No description provided for @linkIdDeCanalInvalido.
  ///
  /// In pt, this message translates to:
  /// **'\"{id}\" não é um id de canal.'**
  String linkIdDeCanalInvalido(Object id);

  /// No description provided for @linkNaoReconhecido.
  ///
  /// In pt, this message translates to:
  /// **'Não reconheci esse endereço do YouTube.'**
  String get linkNaoReconhecido;

  /// No description provided for @linkIdDeVideoInvalido.
  ///
  /// In pt, this message translates to:
  /// **'\"{id}\" não é um id de vídeo.'**
  String linkIdDeVideoInvalido(Object id);

  /// No description provided for @linkListaRecusada.
  ///
  /// In pt, this message translates to:
  /// **'Não dá para usar {tipo, select, WL{a lista \"assistir mais tarde\", que muda sozinha} LL{a lista de vídeos curtidos, que muda sozinha} FL{a lista de favoritos, que muda sozinha} other{o mix gerado automaticamente pelo YouTube}}.'**
  String linkListaRecusada(String tipo);

  /// No description provided for @recebidoAoVivo.
  ///
  /// In pt, this message translates to:
  /// **'Transmissão ao vivo'**
  String get recebidoAoVivo;

  /// No description provided for @recebidoVideo.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo'**
  String get recebidoVideo;

  /// No description provided for @recebidoPlaylist.
  ///
  /// In pt, this message translates to:
  /// **'Playlist inteira — os vídeos novos chegam em \"{secao}\"'**
  String recebidoPlaylist(Object secao);

  /// No description provided for @recebidoCanal.
  ///
  /// In pt, this message translates to:
  /// **'Canal inteiro — os vídeos novos chegam em \"{secao}\"'**
  String recebidoCanal(Object secao);

  /// No description provided for @controleAparelhoSemNome.
  ///
  /// In pt, this message translates to:
  /// **'Aparelho'**
  String get controleAparelhoSemNome;

  /// No description provided for @historicoHoras.
  ///
  /// In pt, this message translates to:
  /// **'{h}h'**
  String historicoHoras(Object h);

  /// No description provided for @paisAbaEsteAparelho.
  ///
  /// In pt, this message translates to:
  /// **'Este aparelho'**
  String get paisAbaEsteAparelho;

  /// No description provided for @paisAbaEsteAparelhoDescricao.
  ///
  /// In pt, this message translates to:
  /// **'O que protege este aparelho quando fica com a criança'**
  String get paisAbaEsteAparelhoDescricao;

  /// No description provided for @paisListaParaAprovar.
  ///
  /// In pt, this message translates to:
  /// **'Para aprovar'**
  String get paisListaParaAprovar;

  /// No description provided for @paisListaCanais.
  ///
  /// In pt, this message translates to:
  /// **'Canais'**
  String get paisListaCanais;

  /// No description provided for @paisListaPlaylists.
  ///
  /// In pt, this message translates to:
  /// **'Playlists'**
  String get paisListaPlaylists;

  /// No description provided for @paisNadaNesteAparelho.
  ///
  /// In pt, this message translates to:
  /// **'Nada para proteger neste aparelho.'**
  String get paisNadaNesteAparelho;

  /// No description provided for @paisNadaParaAprovar.
  ///
  /// In pt, this message translates to:
  /// **'Nada esperando você. O que você compartilhar do YouTube e o que chegar dos canais aparece aqui.'**
  String get paisNadaParaAprovar;

  /// No description provided for @paisPlaylistsVazio.
  ///
  /// In pt, this message translates to:
  /// **'Cole o link de uma playlist na caixa lá em cima para seguir. Os vídeos novos chegam em \"Para aprovar\".'**
  String get paisPlaylistsVazio;

  /// No description provided for @paisAprovarTodos.
  ///
  /// In pt, this message translates to:
  /// **'Aprovar todos ({n})'**
  String paisAprovarTodos(Object n);

  /// No description provided for @paisAprovadosContagem.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 vídeo liberado.} other{{n} vídeos liberados.}}'**
  String paisAprovadosContagem(int n);

  /// No description provided for @paisNaoTocamContagem.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 não toca fora do YouTube e ficou em \"Não foi possível\".} other{{n} não tocam fora do YouTube e ficaram em \"Não foi possível\".}}'**
  String paisNaoTocamContagem(int n);

  /// No description provided for @controlePorPertoCurto.
  ///
  /// In pt, this message translates to:
  /// **'Pause ou mude o volume dos tablets daqui, sem levantar. Eles precisam estar perto: no mesmo Wi-Fi ou no roteador deste celular.'**
  String get controlePorPertoCurto;

  /// No description provided for @controleForaDeAlcance.
  ///
  /// In pt, this message translates to:
  /// **'Fora de alcance'**
  String get controleForaDeAlcance;

  /// No description provided for @controleLiberarTablet.
  ///
  /// In pt, this message translates to:
  /// **'Liberar'**
  String get controleLiberarTablet;

  /// No description provided for @controleMais.
  ///
  /// In pt, this message translates to:
  /// **'Mais'**
  String get controleMais;

  /// No description provided for @controleMenos.
  ///
  /// In pt, this message translates to:
  /// **'Menos'**
  String get controleMenos;

  /// No description provided for @controleOutroTablet.
  ///
  /// In pt, this message translates to:
  /// **'Tem outro tablet na família? Pareie também.'**
  String get controleOutroTablet;

  /// No description provided for @criancasAdicionar.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar criança'**
  String get criancasAdicionar;

  /// No description provided for @criancasApps.
  ///
  /// In pt, this message translates to:
  /// **'Apps'**
  String get criancasApps;

  /// No description provided for @criancasGerenciar.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar ou remover crianças'**
  String get criancasGerenciar;

  /// No description provided for @criancasHistoricoDaCrianca.
  ///
  /// In pt, this message translates to:
  /// **'O que assistiu'**
  String get criancasHistoricoDaCrianca;

  /// No description provided for @criancasNenhumaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma criança ainda'**
  String get criancasNenhumaTitulo;

  /// No description provided for @criancasNenhuma.
  ///
  /// In pt, this message translates to:
  /// **'Crie o perfil de cada criança: cada uma ganha a tela dela, o tempo dela e o histórico dela.'**
  String get criancasNenhuma;

  /// No description provided for @criancasAppsLiberados.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =0{Nenhum liberado} =1{1 liberado} other{{n} liberados}}'**
  String criancasAppsLiberados(int n);

  /// No description provided for @criancasTempoHoje.
  ///
  /// In pt, this message translates to:
  /// **'{minutos} de {limite} min hoje'**
  String criancasTempoHoje(Object minutos, Object limite);

  /// No description provided for @criancasTempoSemLimite.
  ///
  /// In pt, this message translates to:
  /// **'Sem limite · {minutos} min hoje'**
  String criancasTempoSemLimite(Object minutos);

  /// No description provided for @protecaoBeneficioApps.
  ///
  /// In pt, this message translates to:
  /// **'Só abrem os apps que você liberar'**
  String get protecaoBeneficioApps;

  /// No description provided for @protecaoBeneficioLoja.
  ///
  /// In pt, this message translates to:
  /// **'Play Store e ajustes só com o seu PIN'**
  String get protecaoBeneficioLoja;

  /// No description provided for @protecaoBeneficioInicio.
  ///
  /// In pt, this message translates to:
  /// **'O botão de início sempre volta para o {app}'**
  String protecaoBeneficioInicio(Object app);

  /// No description provided for @protecaoBeneficioTempo.
  ///
  /// In pt, this message translates to:
  /// **'O tempo nos jogos conta no limite do dia'**
  String get protecaoBeneficioTempo;

  /// No description provided for @protecaoEscondida.
  ///
  /// In pt, this message translates to:
  /// **'Escondida'**
  String get protecaoEscondida;

  /// No description provided for @protecaoVisivel.
  ///
  /// In pt, this message translates to:
  /// **'Visível'**
  String get protecaoVisivel;

  /// No description provided for @protecaoSoParaVoce.
  ///
  /// In pt, this message translates to:
  /// **'Só para você'**
  String get protecaoSoParaVoce;

  /// No description provided for @protecaoHeroiTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Transforme este aparelho num {app}'**
  String protecaoHeroiTitulo(Object app);

  /// No description provided for @protecaoHeroiTituloLigada.
  ///
  /// In pt, this message translates to:
  /// **'Este aparelho é um {app}'**
  String protecaoHeroiTituloLigada(Object app);

  /// No description provided for @protecaoHeroiTexto.
  ///
  /// In pt, this message translates to:
  /// **'Com o {app} como tela inicial, a criança só encontra o mundo que você montou para ela. Sair dele, só com você.'**
  String protecaoHeroiTexto(Object app);

  /// No description provided for @protecaoHeroiTextoLigada.
  ///
  /// In pt, this message translates to:
  /// **'A criança só encontra o que você liberou, e o {app} volta sozinho se ela tentar sair.'**
  String protecaoHeroiTextoLigada(Object app);

  /// No description provided for @sincEmDia.
  ///
  /// In pt, this message translates to:
  /// **'Em dia'**
  String get sincEmDia;

  /// No description provided for @sincSincronizar.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizar'**
  String get sincSincronizar;
}

class _TextosDelegate extends LocalizationsDelegate<Textos> {
  const _TextosDelegate();

  @override
  Future<Textos> load(Locale locale) {
    return SynchronousFuture<Textos>(lookupTextos(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'es', 'hi', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_TextosDelegate old) => false;
}

Textos lookupTextos(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'en':
      {
        switch (locale.countryCode) {
          case 'US':
            return TextosEnUs();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return TextosAr();
    case 'en':
      return TextosEn();
    case 'es':
      return TextosEs();
    case 'hi':
      return TextosHi();
    case 'pt':
      return TextosPt();
  }

  throw FlutterError(
    'Textos.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
