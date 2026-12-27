// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'textos.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class TextosPt extends Textos {
  TextosPt([String locale = 'pt']) : super(locale);

  @override
  String get comumSair => 'Sair';

  @override
  String get comumPronto => 'Pronto';

  @override
  String get comumDesligado => 'Desligado';

  @override
  String get paisTitulo => 'Área dos pais';

  @override
  String get paisAbaVideos => 'Vídeos';

  @override
  String get paisAbaCriancas => 'Crianças';

  @override
  String get paisAbaControle => 'Controle';

  @override
  String get paisAbaSincronizar => 'Sincronizar';

  @override
  String get paisAbaAjustes => 'Ajustes';

  @override
  String get paisAbaVideosDescricao => 'O que as crianças podem assistir';

  @override
  String get paisAbaCriancasDescricao =>
      'O histórico, o tempo de tela e os apps de cada criança';

  @override
  String get paisAbaControleDescricao =>
      'Os tablets da família, daqui do celular';

  @override
  String get paisAbaSincronizarDescricao =>
      'O mesmo catálogo em todos os aparelhos da família';

  @override
  String get paisAbaAjustesDescricao =>
      'A língua do app, o PIN e o passo a passo';

  @override
  String get paisAndroidNaoAbriuLoja => 'O Android não abriu a Play Store.';

  @override
  String get paisAndroidNaoAbriuAjustes => 'O Android não abriu os ajustes.';

  @override
  String get paisLendoLinks => 'Lendo os links…';

  @override
  String paisLendoLinksContagem(Object lidos) {
    return 'Lendo os links… ($lidos)';
  }

  @override
  String get paisSeguindoFonte => 'Seguindo canal ou playlist…';

  @override
  String paisLinksAdicionados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n links adicionados.',
      one: '1 link adicionado.',
    );
    return '$_temp0';
  }

  @override
  String paisLinksRecusados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n não deram certo.',
      one: '1 não deu certo.',
    );
    return '$_temp0';
  }

  @override
  String paisFontesSeguidas(int seguidos, int novos) {
    String _temp0 = intl.Intl.pluralLogic(
      seguidos,
      locale: localeName,
      other: '$seguidos canais ou playlists seguidos',
      one: '1 canal ou playlist seguido',
    );
    String _temp1 = intl.Intl.pluralLogic(
      novos,
      locale: localeName,
      other: '$novos vídeos esperando você em \"Novos dos canais\".',
      one: '1 vídeo esperando você em \"Novos dos canais\".',
      zero: 'nenhum vídeo esperando você em \"Novos dos canais\".',
    );
    return '$_temp0 — $_temp1';
  }

  @override
  String paisLiberadosSozinhosContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n vídeos de canal de confiança liberados sozinhos.',
      one: '1 vídeo de canal de confiança liberado sozinho.',
    );
    return '$_temp0';
  }

  @override
  String paisCanaisNaoEncontrados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n canais não foram encontrados.',
      one: '1 canal não foi encontrado.',
    );
    return '$_temp0';
  }

  @override
  String get paisProcurandoNoCanal => 'Procurando vídeos novos no canal…';

  @override
  String paisProcurandoNosCanais(Object atual, Object total) {
    return 'Procurando vídeos novos nos canais ($atual de $total)…';
  }

  @override
  String get paisYoutubeFalhouCanais =>
      'Não deu para falar com o YouTube agora — os canais tentam de novo da próxima vez que você abrir esta tela.';

  @override
  String get paisChegaramVideosNovos => 'Chegaram vídeos novos dos canais.';

  @override
  String paisVerificandoContagem(Object atual, Object total) {
    return 'Verificando $atual de $total…';
  }

  @override
  String paisVerificandoVideo(Object titulo) {
    return 'Verificando \"$titulo\"…';
  }

  @override
  String get paisVideoSemEmbed =>
      'Esse vídeo não pode tocar fora do YouTube — ficou em \"Não foi possível\".';

  @override
  String get paisNaoConfirmouTente =>
      'Não deu para confirmar agora (rede ou limite do YouTube). Tente liberar de novo daqui a pouco.';

  @override
  String get paisEsteCanal => 'este canal';

  @override
  String paisConfiancaLigada(Object nome) {
    return 'O que chegar de \"$nome\" vai direto para as crianças, depois do teste técnico. Você vê esses vídeos em \"Liberados\", marcados como \"liberado sozinho\".';
  }

  @override
  String paisConfiancaDesligada(Object nome) {
    return 'O que chegar de \"$nome\" volta a esperar você em \"Novos dos canais\".';
  }

  @override
  String get paisNadaCopiado =>
      'Não há nada copiado. Copie o link no YouTube e toque em Colar.';

  @override
  String get paisNovosDosCanais => 'Novos dos canais';

  @override
  String get paisNovosDosCanaisExplicacao =>
      'Chegaram dos canais que você segue. Nada aparece para as crianças antes de você liberar.';

  @override
  String get paisLiberar => 'Liberar';

  @override
  String get paisBloquear => 'Bloquear';

  @override
  String get paisAindaVerificando => 'Ainda verificando';

  @override
  String get paisAindaVerificandoExplicacao =>
      'Não deu para confirmar agora (rede ou limite do YouTube). Não é reprovação — dá para tentar de novo.';

  @override
  String get paisVerificarDeNovo => 'Verificar de novo';

  @override
  String get paisLiberados => 'Liberados';

  @override
  String get paisLiberadosVazio =>
      'Nada liberado ainda — cole um link aí em cima.';

  @override
  String get paisLiberadosExplicacao =>
      'É o que as crianças veem. Em \"Categorias\" você escolhe em que prateleira da tela delas cada vídeo aparece.';

  @override
  String get paisSeloLiberadoSozinho => 'Liberado sozinho';

  @override
  String get paisCategorias => 'Categorias';

  @override
  String get paisNaoFoiPossivel => 'Não foi possível';

  @override
  String get paisNaoFoiPossivelExplicacao =>
      'Estes vídeos não tocam fora do YouTube, por escolha de quem publicou. Não aparecem para as crianças.';

  @override
  String get paisCanaisVazio =>
      'Cole o link de um canal na caixa lá em cima para seguir. Os vídeos novos chegam em \"Para aprovar\".';

  @override
  String get paisCanaisExplicacao =>
      'Os vídeos novos chegam em \"Novos dos canais\" sempre que você abre esta tela — ou direto para as crianças, se você tocar em \"Liberar sozinho\". O YouTube só mostra os 15 mais recentes de cada um — vídeo antigo, cole o link dele.';

  @override
  String get paisPlayStore => 'Play Store';

  @override
  String get paisPlayStoreDetalhe => 'Baixar apps novos';

  @override
  String get paisAjustesDoAndroid => 'Ajustes do Android';

  @override
  String get paisAjustesDoAndroidDetalhe => 'Wi-Fi, contas, sistema';

  @override
  String get paisTodosOsApps => 'Todos os apps';

  @override
  String get paisTodosOsAppsDetalhe => 'Os que a criança não vê';

  @override
  String get paisNadaParaControlar => 'Nada para controlar neste aparelho.';

  @override
  String get paisAppsNovos => 'Apps novos';

  @override
  String get paisAppsNovosExplicacao =>
      'Instalados neste aparelho desde a sua última visita. A criança só vê os que você liberar para ela.';

  @override
  String get paisDeixarEscondido => 'Deixar escondido';

  @override
  String paisLiberadoPara(Object nome) {
    return 'Liberado para $nome';
  }

  @override
  String paisLiberarPara(Object nome) {
    return 'Liberar para $nome';
  }

  @override
  String get paisRecebidos => 'Recebidos';

  @override
  String get paisRecebidosExplicacao =>
      'Você mandou pelo Compartilhar. Nada aparece para as crianças antes de você liberar.';

  @override
  String get paisSeguir => 'Seguir';

  @override
  String get paisDescartar => 'Descartar';

  @override
  String get paisAdicionarVideos => 'Adicionar vídeos';

  @override
  String get paisColeLinksTv =>
      'Cole links do YouTube — vídeo, canal ou playlist. Pode ser vários de uma vez, separados por ; ou um por linha.';

  @override
  String paisColeLinks(Object app) {
    return 'Cole links do YouTube — vídeo, canal ou playlist, vários de uma vez. Ou, no app do YouTube, toque em Compartilhar e escolha o $app.';
  }

  @override
  String get paisAdicionar => 'Adicionar';

  @override
  String get paisColar => 'Colar';

  @override
  String get paisPlaylist => 'Playlist';

  @override
  String get paisCanal => 'Canal';

  @override
  String get paisFonteLiberaSozinho => 'Libera sozinho o que chegar';

  @override
  String get paisFonteVoceRevisa => 'Você revisa o que chegar';

  @override
  String get paisRevisarAntes => 'Revisar antes';

  @override
  String get paisLiberarSozinho => 'Liberar sozinho';

  @override
  String get paisPararDeSeguir => 'Parar de seguir';

  @override
  String get paisAindaNaoProcurado => 'ainda não procurado';

  @override
  String get paisProcuradoAgora => 'procurado agora';

  @override
  String paisProcuradoHaMinutos(Object n) {
    return 'procurado há $n min';
  }

  @override
  String paisProcuradoHaHoras(Object n) {
    return 'procurado há $n h';
  }

  @override
  String paisProcuradoHaDias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'procurado há $n dias',
      one: 'procurado há 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get criancasPerfis => 'Perfis';

  @override
  String get criancasTempoDeTela => 'Tempo de tela';

  @override
  String get criancasTempoDeTelaDetalhe => 'Limite, horário e pausas';

  @override
  String get criancasHistorico => 'Histórico';

  @override
  String get criancasHistoricoDetalhe => 'O que assistiram';

  @override
  String get criancasGaleria => 'Galeria nos temas';

  @override
  String get criancasGaleriaLiberada => 'Liberada';

  @override
  String get criancasGaleriaBloqueada => 'Bloqueada';

  @override
  String get criancasGaleriaLiberadaTexto =>
      'Na tela de temas, a criança escolhe uma foto da galeria deste aparelho para o fundo dela, sem pedir o PIN.';

  @override
  String get criancasGaleriaBloqueadaTexto =>
      'Na tela de temas, usar uma foto da galeria pede o seu PIN. Libere para a criança escolher sozinha.';

  @override
  String get criancasBloquearGaleria => 'Bloquear a galeria';

  @override
  String get criancasLiberarGaleria => 'Liberar a galeria';

  @override
  String get sincDriveEmDia => 'O Google Drive está em dia.';

  @override
  String get sincDriveNaoSincronizou =>
      'O Google Drive não sincronizou agora: veja o cartão dele, aqui embaixo.';

  @override
  String get sincPareieNaAbaControle =>
      'Para os tablets receberem na hora, pareie-os na aba Controle.';

  @override
  String get sincAtualizarAparelhos => 'Atualizar os aparelhos';

  @override
  String get sincAtualizarAparelhosTexto =>
      'Manda agora o que você mudou aqui e pede aos tablets por perto que busquem na hora. Sem isto, eles buscam sozinhos em alguns minutos.';

  @override
  String get sincAtualizando => 'Atualizando…';

  @override
  String get sincAtualizarAgora => 'Atualizar agora';

  @override
  String get sincGoogleDrive => 'Google Drive';

  @override
  String get sincIndisponivelAqui => 'Indisponível aqui';

  @override
  String get sincSemServicosDoGoogle =>
      'Este aparelho não tem os serviços do Google (a Fire TV, por exemplo). Para trazer o catálogo, use o arquivo de texto.';

  @override
  String get sincArquivoDeTexto => 'Arquivo de texto (.txt)';

  @override
  String get sincArquivoDeTextoTexto =>
      'À mão, sem Google: o catálogo vira um texto para copiar, salvar ou mandar pelo WhatsApp, e o outro aparelho confere antes de gravar. Serve para a TV. O PIN não vai junto.';

  @override
  String get sincEnviar => 'Enviar';

  @override
  String get sincReceber => 'Receber';

  @override
  String get senhaTrocada => 'Senha trocada. Use a nova da próxima vez.';

  @override
  String get senhaContinua => 'A senha continua a mesma.';

  @override
  String get ajustesLingua => 'Língua';

  @override
  String get ajustesLinguaTexto =>
      'O app inteiro muda na hora, nesta tela e nas da criança. Vale só para este aparelho.';

  @override
  String get senhaDosPais => 'Senha dos pais (PIN)';

  @override
  String get senhaDosPaisTexto =>
      'É ela que tranca esta área e libera mais tempo de tela. Se alguém viu você digitar, troque.';

  @override
  String get senhaTrocar => 'Trocar a senha';

  @override
  String get senhaComoFunciona => 'Como funciona';

  @override
  String get senhaComoFuncionaTexto =>
      'Onde fica a porta dos pais, como adicionar vídeos e como mandar um vídeo do YouTube direto para cá.';

  @override
  String get senhaVerPassoAPasso => 'Ver o passo a passo';

  @override
  String senhaSobreOApp(Object app) {
    return 'Só os vídeos que você escolheu. O catálogo fica neste aparelho e, se você ligar a sincronização, no seu próprio Google Drive: não tem conta do $app, nem servidor, nem anúncio. O $app é um app independente, sem vínculo com o YouTube ou o Google.';
  }

  @override
  String controleNaoAchou(Object app) {
    return 'Não achei o tablet. Ele precisa estar perto, com o $app aberto e no mesmo Wi-Fi (ou no roteador deste celular).';
  }

  @override
  String get controleSemResposta =>
      'O tablet não respondeu. Chegue mais perto e tente de novo.';

  @override
  String get controleDesconhecido =>
      'O tablet não reconhece mais este celular. Pareie de novo.';

  @override
  String get controleRecusado =>
      'O tablet recusou o pedido. Se continuar, pareie de novo.';

  @override
  String controleAvisoNaoAchou(Object nome, Object app) {
    return 'Não achei \"$nome\" por perto (precisa estar com o $app aberto).';
  }

  @override
  String controleAvisoNaoRespondeu(Object nome) {
    return '\"$nome\" não respondeu.';
  }

  @override
  String controleAvisoAtualizando(Object nome) {
    return '\"$nome\" está atualizando.';
  }

  @override
  String controleAvisoSemDrive(Object nome) {
    return '\"$nome\" não está ligado ao Google Drive: ligue na aba Sincronizar da área dos pais dele.';
  }

  @override
  String controleAvisoVersaoVelha(Object nome, Object app) {
    return '\"$nome\" precisa da versão nova do $app.';
  }

  @override
  String get controleNenhumTablet =>
      'Nenhum ainda. Pareie o tablet da criança uma vez e o botão de pausar aparece aqui.';

  @override
  String get controleParearTablet => 'Parear um tablet';

  @override
  String get controleQuemControla => 'Quem controla este aparelho';

  @override
  String get controleCelularPode =>
      'Pode pausar e mudar o volume máximo deste aparelho.';

  @override
  String get controleEsquecer => 'Esquecer';

  @override
  String get controleNinguem =>
      'Ninguém. Faça isto no tablet da criança, com o seu celular do lado.';

  @override
  String get controleDeixarCelularControlar =>
      'Deixar um celular controlar este aparelho';

  @override
  String get controleProcurandoTablet => 'Procurando o tablet…';

  @override
  String get controleSemNoticias => 'Sem notícias.';

  @override
  String get controlePausado => 'Pausado';

  @override
  String get controleLiberado => 'Liberado';

  @override
  String get controleVolumeSemLimite => 'volume sem limite';

  @override
  String controleVolumeAte(Object volume) {
    return 'volume até $volume%';
  }

  @override
  String get controleProcurar => 'Procurar';

  @override
  String get controlePausar => 'Pausar';

  @override
  String get controleSemLimite => 'Sem limite';

  @override
  String get controleLimitar => 'Limitar';

  @override
  String get controleTirarLimite => 'Tirar o limite';

  @override
  String get controleAtualizarVideos => 'Atualizar vídeos';

  @override
  String get controlePareamentoNaoConfirmado =>
      'O pareamento não foi confirmado no tablet.';

  @override
  String get controleConfiraNumero =>
      'Confira se o tablet mostra este mesmo número e toque em \"Os números batem\" lá no tablet.';

  @override
  String get controleNumeroOutro =>
      'Se o número for outro, toque em \"Não batem\" no tablet: alguém pode estar no meio da conversa.';

  @override
  String get controleNoTabletAbra =>
      'No tablet da criança, abra a área dos pais → Controle → \"Deixar um celular controlar este aparelho\". Ele aparece aqui.';

  @override
  String get controleProcurando => 'Procurando…';

  @override
  String get controleNenhumEsperando => 'Nenhum tablet esperando por perto.';

  @override
  String get controleProcurarDeNovo => 'Procurar de novo';

  @override
  String get controleDeixarCelular => 'Deixar um celular controlar';

  @override
  String get controleObedece =>
      'Pronto! Este aparelho agora obedece ao celular pareado.';

  @override
  String get controleNenhumPareou => 'Nenhum celular pareou a tempo.';

  @override
  String get controleEsperarDeNovo => 'Esperar de novo';

  @override
  String get controleNoCelularAbra =>
      'No seu celular, abra a área dos pais → Controle → \"Parear um tablet\" e escolha este aparelho. Os dois precisam estar perto, no mesmo Wi-Fi ou com este aparelho no roteador do celular.';

  @override
  String get controleEsperandoCelular => 'Esperando o celular…';

  @override
  String controleQuerControlar(Object nome) {
    return '\"$nome\" quer controlar este aparelho. O número abaixo é o mesmo que aparece no celular?';
  }

  @override
  String get controleNumerosBatem => 'Os números batem';

  @override
  String get controleNaoBatem => 'Não batem';

  @override
  String get protecaoVoltouTelaInicial =>
      'O aparelho voltou para a tela inicial de antes.';

  @override
  String protecaoTelaInicialRecusada(Object app) {
    return 'A tela inicial continua a de antes. Para usar o $app, toque de novo e confirme na pergunta do Android.';
  }

  @override
  String protecaoTelaInicialAjustes(Object app) {
    return 'Escolha o $app na lista de telas iniciais do Android e volte para cá.';
  }

  @override
  String protecaoTelaInicialTravado(Object app) {
    return 'Com o $app travado na tela, o Android não deixa trocar a tela inicial. Desligue a trava antes.';
  }

  @override
  String get protecaoTelaInicialIndisponivel =>
      'Este aparelho não deixou trocar a tela inicial.';

  @override
  String get protecaoTravarAgora => 'Travar agora';

  @override
  String get protecaoSemSenhaDeTela =>
      'Atenção: este aparelho não tem senha de tela, então qualquer um solta a trava segurando Voltar e Visão geral (ou deslizando de baixo para cima e segurando). Crie uma senha de tela nos ajustes do Android.';

  @override
  String get protecaoPedeSenhaParaSoltar =>
      'Para soltar, o Android pede a senha de tela do aparelho — inclusive ao desligar a trava aqui.';

  @override
  String get protecaoFaltaUmPasso =>
      'Falta um passo: nos ajustes do Android, procure \"Fixação de app\" e ligue a opção de pedir o PIN para liberar. Sem ela, segurar Voltar e Visão geral solta a trava sem senha.';

  @override
  String get protecaoConfiraFixacao =>
      'Confira nos ajustes do Android, em \"Fixação de app\", se a opção de pedir o PIN para liberar está ligada. É ela que impede a criança de soltar sozinha.';

  @override
  String get protecaoLigada => 'Ligada';

  @override
  String get protecaoDesligada => 'Desligada';

  @override
  String get protecaoPararDeUsar => 'Parar de usar';

  @override
  String get protecaoUsarComoTelaInicial => 'Usar como tela inicial';

  @override
  String protecaoAppsBarrados(Object app) {
    return 'Os apps que você não liberou ficam barrados: se a criança chegar a um deles — a Play Store aberta por um anúncio, os ajustes pela cortina de notificações —, o $app volta na hora. A Play Store só abre pela área dos pais.';
  }

  @override
  String protecaoFaltaAcessoAoUso(Object app) {
    return 'Falta um passo para barrar os apps que você não liberou, como a Play Store aberta por um anúncio: o $app precisa ver qual app está na tela. Toque em Permitir e ligue o $app na lista que abrir.';
  }

  @override
  String get protecaoPermitir => 'Permitir';

  @override
  String get protecaoFaltaPermitir => 'Falta permitir';

  @override
  String get protecaoAntesDeLigar =>
      'No aparelho da criança, não no seu. Antes de ligar: desligue o assistente de voz nos ajustes do Android, que abre apps falando, e peça senha para compras na Play Store.';

  @override
  String get protecaoOuvidos => 'Ouvidos protegidos';

  @override
  String protecaoAte(Object limite) {
    return 'Até $limite%';
  }

  @override
  String get protecaoVolumeSemLimiteTexto =>
      'Escolha até onde o volume vai nos vídeos. Os botões de volume param ali, por mais que a criança aperte, e o limite fica guardado neste aparelho.';

  @override
  String get protecaoVolumeComLimiteTexto =>
      'Nos vídeos, os botões de volume param no limite marcado, por mais que a criança aperte. Toque numa barra para mudar.';

  @override
  String get protecaoLimitarVolume => 'Limitar o volume';

  @override
  String protecaoSemSair(Object app) {
    return 'Sem sair do $app';
  }

  @override
  String get protecaoTravadoAgora => 'Travado agora';

  @override
  String get protecaoSoltoAgora => 'Solto agora';

  @override
  String protecaoTravaDesligadaTexto(Object app) {
    return 'A criança não sai do app sozinha: o botão de início e o de apps recentes param de funcionar. Toda vez que o $app abrir, o Android pergunta se pode fixar a tela, e um adulto confirma.';
  }

  @override
  String protecaoTravaTravadaTexto(Object app) {
    return 'A criança não sai do app sozinha. Toda vez que o $app abrir, o Android pergunta se pode fixar a tela: confirme antes de entregar o aparelho.';
  }

  @override
  String get protecaoTravaSoltaTexto =>
      'A trava está ligada, mas o app está solto agora. Ele pede para fixar na próxima vez que abrir.';

  @override
  String get protecaoDesligarTrava => 'Desligar a trava';

  @override
  String get protecaoLigarTrava => 'Ligar a trava';

  @override
  String get protecaoTravaRapida => 'Trava rápida';

  @override
  String protecaoTravaRapidaLigadaTexto(Object app) {
    return 'Na tela \"Quem vai assistir hoje?\", segure o cadeado dos Pais por 1 segundo: um anel se enche em volta dele e o $app trava na hora. Travado, o mesmo gesto pede o PIN e destrava.';
  }

  @override
  String protecaoTravaRapidaDesligadaTexto(Object app) {
    return 'Trave o $app sem abrir os ajustes: segure o cadeado dos Pais por 1 segundo. Para destravar, o mesmo gesto e o PIN.';
  }

  @override
  String get protecaoDesligarAtalho => 'Desligar o atalho';

  @override
  String get protecaoLigarAtalho => 'Ligar o atalho';

  @override
  String protecaoMesmaTrava(Object app) {
    return 'É a mesma trava do \"Sem sair do $app\". O Android ainda pergunta se pode fixar a tela: confirme antes de entregar o aparelho.';
  }

  @override
  String get protecaoAppsDaCrianca => 'Apps da criança';

  @override
  String get protecaoBarra => 'Barra do Android';

  @override
  String get protecaoBarraEscondidaTexto =>
      'A barra do Android fica escondida no app inteiro. Deslize da borda da tela para ela aparecer por um instante.';

  @override
  String get protecaoBarraVisivelTexto =>
      'A barra do Android aparece em cima e embaixo, menos durante os vídeos.';

  @override
  String get protecaoMostrarBarra => 'Mostrar a barra do Android';

  @override
  String get protecaoEsconderBarra => 'Esconder a barra do Android';

  @override
  String protecaoLimiteDoVolume(Object limite) {
    return 'Limite do volume: $limite%';
  }

  @override
  String get protecaoFoneDeOuvido =>
      'Com fone de ouvido, vale um limite mais baixo.';

  @override
  String get comumCancelar => 'Cancelar';

  @override
  String comumListaDe2(Object a, Object b) {
    return '$a e $b';
  }

  @override
  String comumListaDe3(Object a, Object b, Object c) {
    return '$a, $b e $c';
  }

  @override
  String get protecaoNomeTelaInicial => 'tela inicial';

  @override
  String get protecaoNomeTrava => 'trava';

  @override
  String get protecaoNomeVolume => 'volume';

  @override
  String get protecaoTudoLigado => 'Tudo ligado';

  @override
  String protecaoLigadasDe(Object ligadas, Object total) {
    return '$ligadas de $total ligadas';
  }

  @override
  String get protecaoSubtituloNenhuma =>
      'Para o aparelho que fica com a criança';

  @override
  String get protecaoSubtituloTodas => 'Tudo ligado neste aparelho';

  @override
  String protecaoSubtituloAlgumas(Object ligadas, Object total) {
    return '$ligadas de $total proteções ligadas';
  }

  @override
  String get trocaCopiado => 'Copiado. Cole na área de pais do outro aparelho.';

  @override
  String trocaParteCopiada(Object parte) {
    return 'Parte $parte copiada. Cole ela lá antes de vir buscar a próxima.';
  }

  @override
  String trocaNaoSalvou(Object erro) {
    return 'Não deu para salvar o arquivo ($erro). Copiar e colar continua funcionando.';
  }

  @override
  String trocaSalvo(Object arquivo, Object caminho) {
    return 'Salvo: $arquivo. No outro aparelho, abra Receber e escolha o arquivo. Pelo computador: adb pull $caminho';
  }

  @override
  String trocaParteRecebida(Object parte, Object total, Object faltando) {
    return 'Parte $parte de $total recebida. Falta colar: $faltando.';
  }

  @override
  String trocaParteRecebidaRepetida(
    Object parte,
    Object total,
    Object faltando,
  ) {
    return 'Parte $parte de $total recebida (essa já tinha vindo). Falta colar: $faltando.';
  }

  @override
  String trocaArquivoEhParte(Object arquivo, Object parte, Object total) {
    return '$arquivo é só a parte $parte de $total — partes são para colar na TV. Use o arquivo que o \"Salvar arquivo\" gera, que vem inteiro.';
  }

  @override
  String get trocaArquivoDescartado => 'Arquivo descartado. Nada foi gravado.';

  @override
  String get trocaColagemDescartada => 'Colagem descartada. Nada foi gravado.';

  @override
  String get trocaNadaMudou =>
      'Nada mudou: este aparelho já estava em dia com esse arquivo.';

  @override
  String trocaItensEntraram(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Pronto. $n itens entraram no catálogo deste aparelho.',
      one: 'Pronto. 1 item entrou no catálogo deste aparelho.',
    );
    return '$_temp0';
  }

  @override
  String get trocaEnviarParaOutro => 'Enviar para outro aparelho';

  @override
  String get trocaVaiNesteTexto => 'Vai neste texto';

  @override
  String get trocaCopieECole =>
      'Copie o texto e cole na área de pais do outro aparelho.';

  @override
  String trocaCatalogoGrande(Object n) {
    return 'O catálogo é grande, então saiu em $n partes. Copie e cole UMA de cada vez — o outro aparelho vai dizendo o que falta.';
  }

  @override
  String get trocaCopiarTexto => 'Copiar o texto';

  @override
  String trocaCopiarParte(Object parte, Object total) {
    return 'Copiar a parte $parte de $total';
  }

  @override
  String get trocaProximaParte => 'Próxima parte';

  @override
  String get trocaSalvarArquivo => 'Salvar arquivo';

  @override
  String get trocaReceberDeOutro => 'Receber de outro aparelho';

  @override
  String get trocaColeAqui =>
      'Cole aqui o texto que o outro aparelho gerou. Na TV, abra o campo e leia o QR com o celular: dá para colar de lá.';

  @override
  String get trocaColarCatalogo => 'Colar o catálogo';

  @override
  String get trocaConferir => 'Conferir';

  @override
  String get trocaImportar => 'Importar';

  @override
  String get trocaIstoVaiEntrar => 'Isto é o que vai entrar neste aparelho';

  @override
  String trocaLinhasDeFora(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n linhas ficaram de fora:',
      one: '1 linha ficou de fora:',
    );
    return '$_temp0';
  }

  @override
  String trocaEMais(Object n) {
    return 'e mais $n…';
  }

  @override
  String get trocaOuAbraArquivo => 'Ou abra um arquivo deste aparelho';

  @override
  String trocaNenhumArquivo(Object pasta) {
    return 'Nenhum arquivo ainda. Pelo computador: adb push burrow-AAAA-MM-DD.txt $pasta/';
  }

  @override
  String trocaBytes(Object n) {
    return '$n bytes';
  }

  @override
  String get trocaArquivoDeTexto => 'Arquivo de texto';

  @override
  String get trocaNadaAinda => 'Nada ainda.';

  @override
  String get comumAgoraNao => 'Agora não';

  @override
  String get driveNadaMudou =>
      'Nada mudou: este aparelho continua sem sincronizar.';

  @override
  String get driveDesconectado =>
      'Desconectado. O catálogo deste aparelho e o do Drive continuam como estavam; os outros aparelhos seguem sincronizando.';

  @override
  String driveExplicacao(Object app) {
    return 'Sincroniza sozinho: o que você libera no seu celular aparece no tablet da criança em poucos minutos. Fica numa pasta escondida do seu Google Drive, que só o $app abre. O PIN não vai junto.';
  }

  @override
  String get driveConectando => 'Conectando…';

  @override
  String get driveConectar => 'Conectar ao Google';

  @override
  String get drivePrecisaDeVoce => 'Precisa de você';

  @override
  String get driveLigado => 'Ligado';

  @override
  String get driveComProblema => 'Com problema';

  @override
  String get driveConectarDeNovo => 'Conectar de novo';

  @override
  String get driveDesconectar => 'Desconectar';

  @override
  String get driveConecteOsOutros =>
      'Conecte os outros aparelhos com a mesma conta. A Fire TV não tem os serviços do Google: para ela, use o arquivo de texto, aqui embaixo.';

  @override
  String get driveJaTemCatalogo => 'Já tem um catálogo no Drive';

  @override
  String driveJuntarPergunta(Object email, Object app) {
    return 'A conta $email já guarda um catálogo do $app. Juntar com o deste aparelho? O que só existe aqui sobe para o Drive, o que só existe lá chega aqui, e nada é apagado.';
  }

  @override
  String driveJuntarPerguntaGravado(Object email, Object app, Object quando) {
    return 'A conta $email já guarda um catálogo do $app, gravado $quando. Juntar com o deste aparelho? O que só existe aqui sobe para o Drive, o que só existe lá chega aqui, e nada é apagado.';
  }

  @override
  String get driveJuntar => 'Juntar';

  @override
  String driveConectadoComo(Object email) {
    return 'Conectado como $email.';
  }

  @override
  String get driveSincronizando => 'Sincronizando…';

  @override
  String driveEmDia(Object quando) {
    return 'Em dia $quando.';
  }

  @override
  String driveSemInternet(Object app) {
    return 'Sem internet agora; o $app tenta de novo sozinho.';
  }

  @override
  String get driveReconectar =>
      'O Google pediu para conectar de novo. Até lá, este aparelho não recebe nem envia mudanças.';

  @override
  String driveContaDiferente(Object email) {
    return 'O Google respondeu com outra conta, e não com $email. Conecte de novo escolhendo essa conta.';
  }

  @override
  String get driveCheio =>
      'O seu Google Drive está sem espaço. Libere espaço e toque em \"Atualizar agora\".';

  @override
  String driveLimite(Object app) {
    return 'O Google pediu uma pausa; o $app tenta de novo em alguns minutos.';
  }

  @override
  String driveAtualizarApp(Object app) {
    return 'Outro aparelho usa uma versão mais nova do $app. Atualize o app neste aparelho para continuar sincronizando.';
  }

  @override
  String driveFalha(Object app) {
    return 'Não deu para sincronizar agora. O $app tenta de novo em alguns minutos.';
  }

  @override
  String driveFalhaDetalhe(Object detalhe, Object app) {
    return 'Não deu para sincronizar agora ($detalhe). O $app tenta de novo em alguns minutos.';
  }

  @override
  String driveRecusouApp(Object app) {
    return 'O Google recusou este app (falta a configuração do $app no Google Cloud). Nada foi enviado.';
  }

  @override
  String get driveConexaoNaoTerminou =>
      'A conexão com o Google não terminou, e nada foi enviado. Toque em \"Conectar ao Google\" para tentar de novo.';

  @override
  String get driveSemInternetTente =>
      'Sem internet agora. Conecte o aparelho e tente de novo.';

  @override
  String driveCatalogoMaisNovo(Object app) {
    return 'O catálogo do seu Drive veio de uma versão mais nova do $app. Atualize o app e tente de novo.';
  }

  @override
  String get driveCheioTente =>
      'O seu Google Drive está sem espaço. Libere espaço e tente de novo.';

  @override
  String get driveNaoDeuParaFalar =>
      'Não deu para falar com o Google Drive agora. Tente de novo.';

  @override
  String driveQuandoHoje(Object hora) {
    return 'às $hora';
  }

  @override
  String driveQuandoOutroDia(Object dia, Object mes, Object hora) {
    return 'em $dia/$mes às $hora';
  }

  @override
  String get comumVoltar => 'Voltar';

  @override
  String comumDiaEMes(Object dia, Object mes) {
    return '$dia/$mes';
  }

  @override
  String get diaDomingo => 'domingo';

  @override
  String get diaSegunda => 'segunda';

  @override
  String get diaTerca => 'terça';

  @override
  String get diaQuarta => 'quarta';

  @override
  String get diaQuinta => 'quinta';

  @override
  String get diaSexta => 'sexta';

  @override
  String get diaSabado => 'sábado';

  @override
  String get diaSiglaDomingo => 'dom';

  @override
  String get diaSiglaSegunda => 'seg';

  @override
  String get diaSiglaTerca => 'ter';

  @override
  String get diaSiglaQuarta => 'qua';

  @override
  String get diaSiglaQuinta => 'qui';

  @override
  String get diaSiglaSexta => 'sex';

  @override
  String get diaSiglaSabado => 'sáb';

  @override
  String get homeSeloVoltou => 'Voltou!';

  @override
  String get rodizioPrateleiraTrocada => 'Prateleira trocada.';

  @override
  String rodizioTitulo(Object categoria) {
    return 'Rodízio — $categoria';
  }

  @override
  String rodizioExplicacao(Object etiqueta) {
    return 'Poucos vídeos à vista por vez. Os outros descansam e voltam semanas depois, com a etiqueta \"$etiqueta\" — como no rodízio de brinquedos.';
  }

  @override
  String get rodizioMostrarPoucos => 'Mostrar poucos de cada vez';

  @override
  String get rodizioQuantosAVista => 'Quantos à vista';

  @override
  String get rodizioTrocarToda => 'Trocar toda';

  @override
  String rodizioResumoGirando(
    Object aVista,
    Object guardados,
    Object dia,
    Object data,
  ) {
    return '$aVista na prateleira esta semana · $guardados guardados · próxima troca $dia, $data';
  }

  @override
  String rodizioResumoParado(int n, Object porVez) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Tem $n vídeos liberados — o rodízio começa quando passar de $porVez.',
      one: 'Tem 1 vídeo liberado — o rodízio começa quando passar de $porVez.',
    );
    return '$_temp0';
  }

  @override
  String get rodizioTrocarAgora => 'Trocar agora';

  @override
  String get rodizioCategoriaVazia => 'Esta categoria ainda não tem vídeos.';

  @override
  String get rodizioNaoLiberado => 'não liberado — fora do rodízio';

  @override
  String get rodizioAVista => 'à vista';

  @override
  String get rodizioVoltouEstaSemana => 'voltou esta semana';

  @override
  String get rodizioNovo => 'novo, à vista por uns dias';

  @override
  String get rodizioGuardadoProximaTroca => 'guardado — volta na próxima troca';

  @override
  String rodizioGuardadoSemanas(Object semanas) {
    return 'guardado — volta em $semanas semanas';
  }

  @override
  String get rodizioGuardado => 'guardado';

  @override
  String get tempoNenhumPerfil =>
      'Nenhum perfil ainda. Crie um em Perfis para poder combinar o tempo dele.';

  @override
  String get tempoExplicacao =>
      'O tempo conta enquanto o vídeo está rodando de verdade — pausa e menu não contam. Dois minutos antes de acabar aparece um aviso por cima do vídeo; quando acaba, ele para na hora e só volta com o PIN. A pausa depois de alguns vídeos não tranca nada: só encerra a sequência e devolve a criança à tela inicial.';

  @override
  String get tempoPorDia => 'Por dia';

  @override
  String tempoMinutos(Object n) {
    return '$n min';
  }

  @override
  String get tempoHorario => 'Horário';

  @override
  String get tempoTirarHorario => 'Tirar horário';

  @override
  String get tempoPorHorario => 'Pôr horário';

  @override
  String get tempoComeca => 'Começa';

  @override
  String get tempoTermina => 'Termina';

  @override
  String tempoHora(Object hora) {
    return '${hora}h';
  }

  @override
  String tempoAtravessaMeiaNoite(Object inicio, Object fim) {
    return 'Essa faixa atravessa a meia-noite: vale das ${inicio}h até as ${fim}h do dia seguinte.';
  }

  @override
  String get tempoPausaApos => 'Pausa após';

  @override
  String tempoVideos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n vídeos',
      one: '1 vídeo',
    );
    return '$_temp0';
  }

  @override
  String tempoAssistiuHoje(Object usados) {
    return 'assistiu $usados min hoje';
  }

  @override
  String tempoUsouHoje(Object usados) {
    return 'usou $usados min hoje';
  }

  @override
  String tempoAssistiuDeHoje(Object usados, Object total) {
    return 'assistiu $usados de $total min hoje';
  }

  @override
  String tempoUsouDeHoje(Object usados, Object total) {
    return 'usou $usados de $total min hoje';
  }

  @override
  String tempoEmJogos(Object n) {
    return '($n em jogos)';
  }

  @override
  String tempoExtrasLiberados(Object n) {
    return '+$n min liberados';
  }

  @override
  String get historicoNenhumPerfil => 'Nenhum perfil ainda. Crie um em Perfis.';

  @override
  String get historicoNadaAssistido =>
      'Nada assistido neste aparelho nos últimos 7 dias.';

  @override
  String get historicoSoNesteAparelho =>
      'Mostra só o que foi assistido neste aparelho. O histórico não vai junto no arquivo de texto.';

  @override
  String get historicoHoje => 'Hoje';

  @override
  String get historicoOntem => 'Ontem';

  @override
  String historicoDiaDaSemana(Object dia, Object data) {
    return '$dia, $data';
  }

  @override
  String get historicoMenosDeUmMinuto => 'menos de 1 min';

  @override
  String historicoHorasEMinutos(Object h, Object m) {
    return '${h}h$m';
  }

  @override
  String get historicoAteOFim => 'até o fim';

  @override
  String get historicoBloqueadoDepois => 'bloqueado depois';

  @override
  String get seletorBotaoPais => 'Pais';

  @override
  String get tutorialPinCriado => 'PIN criado!';

  @override
  String get tutorialPinCriadoTexto =>
      'É com ele que você volta aqui. Sem o PIN, ninguém entra.';

  @override
  String get tutorialAreaTrancada =>
      'A área dos pais fica trancada pelo PIN. Sem ele, ninguém entra.';

  @override
  String tutorialProcurePais(Object pais) {
    return 'Procure \"$pais\" na tela de escolher perfil';
  }

  @override
  String get tutorialProcurePaisTexto =>
      'Fica ao lado dos perfis das crianças. Na TV, navegue até ele com as setas e aperte OK.';

  @override
  String get tutorialDigiteOPinCriado =>
      'Digite o PIN que você acabou de criar';

  @override
  String get tutorialDigiteOPin => 'Digite o PIN';

  @override
  String get tutorialPortaVisivel =>
      'A porta é visível de propósito, para você achá-la de longe. Quem tranca é o PIN.';

  @override
  String get tutorialColeOsLinks => 'Lá dentro, cole os links dos vídeos';

  @override
  String get tutorialColeOsLinksTexto =>
      'Pode colar vários de uma vez, separados por ponto-e-vírgula ( ; ) ou um por linha. O app confere sozinho se cada vídeo toca e libera para as crianças.';

  @override
  String get tutorialCompartilhe =>
      'Achou um vídeo bom no YouTube? Compartilhe';

  @override
  String tutorialCompartilheTexto(Object app) {
    return 'Toque em Compartilhar e escolha o $app. O link espera em \"Recebidos\" e só aparece para as crianças quando você liberar.';
  }

  @override
  String get tutorialAProvaDeCrianca => 'Deixe o aparelho à prova de criança';

  @override
  String tutorialAProvaDeCriancaTexto(Object app) {
    return 'Na área dos pais, aba Este aparelho: o $app vira a tela inicial, tranca a saída do app e segura o volume. Vale para o aparelho que fica com a criança, não para o seu.';
  }

  @override
  String get tutorialEntendi => 'Entendi';

  @override
  String get categoriasDesteVideo => 'Categorias deste vídeo';

  @override
  String get categoriasNenhuma =>
      'Nenhuma categoria ainda. Crie a primeira aí em cima.';

  @override
  String get categoriasNova => 'Nova categoria';

  @override
  String get categoriasNomeDica => 'Nome (ex.: Música)';

  @override
  String get categoriasCriar => 'Criar';

  @override
  String get categoriasVazia => 'Vazia';

  @override
  String categoriasRodizioPorVez(Object n) {
    return 'rodízio de $n por vez';
  }

  @override
  String get categoriasTirar => 'Tirar';

  @override
  String get categoriasPorAqui => 'Pôr aqui';

  @override
  String get categoriasRodizio => 'Rodízio';

  @override
  String get categoriasRemover => 'Remover';

  @override
  String get perfisEscrevaONome => 'Escreva o nome da criança antes de criar.';

  @override
  String get perfisNenhum => 'Nenhum perfil ainda. Crie o primeiro aí em cima.';

  @override
  String get perfisRemoverExplicacao =>
      'Remover tira o perfil da tela de escolha. Os vídeos liberados continuam valendo para os outros perfis.';

  @override
  String get perfisNovo => 'Novo perfil';

  @override
  String get perfisNomeDaCrianca => 'Nome da criança';

  @override
  String get perfisCor => 'Cor';

  @override
  String get perfisTemCerteza => 'Tem certeza?';

  @override
  String get perfisSimRemover => 'Sim, remover';

  @override
  String get seletorPinMaisTempo => 'PIN para liberar mais tempo';

  @override
  String get seletorNenhumPerfil => 'Nenhum perfil cadastrado ainda';

  @override
  String get seletorQuemVaiAssistir => 'Quem vai assistir hoje?';

  @override
  String seletorResponsavel(Object pais) {
    return 'Responsável: toque no cadeado ($pais) para adicionar vídeos e criar os perfis. Você vai criar um PIN na primeira vez.';
  }

  @override
  String get bloqueioForaDoDia => 'Hoje não é dia de assistir';

  @override
  String get bloqueioForaDaJanela => 'Agora não é hora de assistir';

  @override
  String get bloqueioAcabouOTempo => 'Acabou o tempo de hoje';

  @override
  String bloqueioVoltaNoDia(Object nome) {
    return '$nome pode voltar no dia combinado.';
  }

  @override
  String bloqueioVoltaNoHorario(Object nome) {
    return '$nome pode voltar no horário combinado.';
  }

  @override
  String bloqueioJaAssistiuTudo(Object nome) {
    return '$nome já assistiu tudo o que dava hoje.';
  }

  @override
  String get bloqueioMaisTempo => 'Mais tempo';

  @override
  String get homeJogos => 'Jogos';

  @override
  String get homeCameraEFotos => 'Câmera e fotos';

  @override
  String get homeBuscar => 'Buscar';

  @override
  String get homeTemas => 'Temas';

  @override
  String get homeProcurarDica => 'Procurar desenhos, músicas...';

  @override
  String get homeFecharBusca => 'Fechar a busca';

  @override
  String get homeNadaEncontrado =>
      'Nada encontrado — tenta procurar outra coisa!';

  @override
  String get homeResultados => 'Resultados';

  @override
  String get homeContinuarAssistindo => 'Continuar assistindo';

  @override
  String get homeEscolhidosPraVoce => 'Escolhidos pra você';

  @override
  String get homeSemVideo => 'Ainda não tem vídeo aqui.';

  @override
  String get homePecaAdicionar => 'Peça pra um responsável adicionar!';

  @override
  String get homeFotos => 'Fotos';

  @override
  String appsExplicacao(Object fotos, Object jogos, Object app) {
    return 'Os apps marcados aparecem na home da criança: a câmera e a galeria em \"$fotos\", o resto em \"$jogos\". Eles abrem por cima do $app, e o botão de início traz a criança de volta. A escolha vale só para este aparelho.';
  }

  @override
  String appsTravaLigada(Object app) {
    return 'A trava no $app está ligada: com ela, o Android não deixa outro app abrir, e os apps ficam escondidos da criança até você desligar a trava nos ajustes.';
  }

  @override
  String get appsNenhumPerfil =>
      'Nenhum perfil ainda. Crie um em Perfis para escolher os apps dele.';

  @override
  String get appsNenhumApp =>
      'Não achei apps neste aparelho além dos que só os pais usam, como a Play Store e os ajustes do Android.';

  @override
  String appsEm(Object secao) {
    return 'Em $secao';
  }

  @override
  String get appsEscondido => 'Escondido';

  @override
  String get temaArcoIris => 'Arco-íris';

  @override
  String get temaGatinhos => 'Gatinhos';

  @override
  String get temaCachorrinhos => 'Cachorrinhos';

  @override
  String get temaBosque => 'Bosque';

  @override
  String get temaFundoDoMar => 'Fundo do mar';

  @override
  String get temaEspaco => 'Espaço';

  @override
  String get temaDinossauros => 'Dinossauros';

  @override
  String get temaMonsterTrucks => 'Monster trucks';

  @override
  String get temaObras => 'Obras';

  @override
  String get temaTrenzinho => 'Trenzinho';

  @override
  String get temaCorrida => 'Corrida';

  @override
  String get temaDoces => 'Terra dos doces';

  @override
  String get temaBale => 'Balé';

  @override
  String get temaCasaNaArvore => 'Casa na árvore';

  @override
  String get temaAurora => 'Neve';

  @override
  String get temaSavana => 'Savana';

  @override
  String get temaCidade => 'Cidade';

  @override
  String get temaBorboletas => 'Borboletas';

  @override
  String get temaCampo => 'Campo';

  @override
  String get temaEstradinha => 'Estradinha';

  @override
  String get temaAmanhecer => 'Amanhecer';

  @override
  String get temaCeuDeBolinhas => 'Céu de bolinhas';

  @override
  String get temaJardim => 'Jardim';

  @override
  String get temaOficina => 'Oficina';

  @override
  String get temaJanela => 'Noite na janela';

  @override
  String get temaNeon => 'Neon';

  @override
  String get temaOndasRosa => 'Ondas rosa';

  @override
  String get temaOndasAzuis => 'Ondas azuis';

  @override
  String get temasPinParaFoto => 'PIN para usar uma foto';

  @override
  String get temasEscolhaOFundo => 'Escolha o seu fundo';

  @override
  String get temasMinhaFoto => 'Minha foto';

  @override
  String get temasFoto => 'Foto';

  @override
  String get temasOutraFoto => 'Outra foto';

  @override
  String pinMuitasTentativas(Object segundos) {
    return 'Muitas tentativas. Espere ${segundos}s.';
  }

  @override
  String get pinIncorreto => 'PIN incorreto.';

  @override
  String get pinEsqueci => 'Esqueci o PIN';

  @override
  String todosAppsNaoAbriu(Object app) {
    return 'O Android não abriu $app. Ele pode ter sido desinstalado.';
  }

  @override
  String todosAppsExplicacao(Object app) {
    return 'Os apps abrem por cima do $app e não ficam nos apps recentes, para a criança não achar depois. Para voltar, use o botão de início.';
  }

  @override
  String get todosAppsNenhum => 'Não achei outros apps neste aparelho.';

  @override
  String get todosAppsNesteAparelho => 'Neste aparelho';

  @override
  String playerFaltamMinutos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Faltam $n minutinhos',
      one: 'Falta 1 minutinho',
    );
    return '$_temp0';
  }

  @override
  String get playerHoraDeUmaPausa => 'Hora de uma pausa';

  @override
  String get pinCrie => 'Crie um PIN de 4 dígitos';

  @override
  String get pinConfirme => 'Digite de novo para confirmar';

  @override
  String pinQuantoE(Object a, Object b) {
    return 'Só pra confirmar: quanto é $a + $b?';
  }

  @override
  String get pinNaoFoiEssa => 'Não foi essa — tenta de novo.';

  @override
  String adicionarA(Object categoria) {
    return 'Adicionar a $categoria';
  }

  @override
  String get adicionarSemCategoria =>
      'Vídeos que ainda não estão em nenhuma categoria';

  @override
  String get adicionarDesmarcarTodos => 'Desmarcar todos';

  @override
  String get adicionarMarcarTodos => 'Marcar todos';

  @override
  String adicionarContagem(Object n) {
    return 'Adicionar ($n)';
  }

  @override
  String get adicionarTodosJaEstao =>
      'Todos os vídeos aprovados já estão em alguma categoria.';

  @override
  String get marcaSlogan => 'Só os vídeos que você escolheu.';

  @override
  String get pausaPinParaTirar => 'PIN para tirar a pausa';

  @override
  String get pausaHora => 'Hora de uma pausa!';

  @override
  String get pausaOsPaisPediram => 'Os pais pediram uma pausinha.';

  @override
  String pausaSegureParaTirar(Object pais) {
    return '$pais: segure para tirar a pausa com o PIN';
  }

  @override
  String get travaTravando => 'Travando…';

  @override
  String get travaConfirmeNoAndroid => 'Confirme na pergunta do Android';

  @override
  String travaTravadoNo(Object app) {
    return 'Travado no $app!';
  }

  @override
  String get travaParaDestravar => 'Para destravar: o mesmo gesto e o PIN';

  @override
  String get travaDestravado => 'Destravado!';

  @override
  String get travaSenhaDeTela => 'Se o Android pedir, digite a senha de tela';

  @override
  String get travaPinParaDestravar => 'PIN para destravar';

  @override
  String get preVooOk => 'Carregou em cue e aceita incorporação.';

  @override
  String preVooNaoConfirmou(Object segundos) {
    return 'Não confirmou em ${segundos}s. Costuma ser restrição de idade, que não dispara erro — o player apenas fica parado.';
  }

  @override
  String preVooNaoComecou(Object segundos) {
    return 'Não começou a tocar em ${segundos}s. Costuma ser restrição de idade ou rede lenta.';
  }

  @override
  String get preVooErro2 =>
      'Parâmetro inválido (2): o id não tem 11 caracteres válidos.';

  @override
  String get preVooErro5 =>
      'Erro do player HTML5 (5). Inconclusivo — vale um retry.';

  @override
  String get preVooErro100 => 'Vídeo inexistente ou privado (100).';

  @override
  String get preVooErro105 => 'Vídeo não encontrado (105).';

  @override
  String get preVooErro101 => 'O dono desativou a incorporação (101).';

  @override
  String get preVooErro150 =>
      'Incorporação recusada (150). Pode ser bloqueio do dono ou id inexistente — confira o resultado do oEmbed.';

  @override
  String get preVooErro152 => 'O dono desativou a incorporação (152).';

  @override
  String get preVooErroDesconhecido =>
      'Código de erro não reconhecido. Inconclusivo.';

  @override
  String get aptidaoOk => 'Toca';

  @override
  String get aptidaoSemEmbed => 'Só no YouTube';

  @override
  String get aptidaoIndisponivel => 'Indisponível';

  @override
  String get aptidaoNaoVerificado => 'Não verificado';

  @override
  String get playerPecaAdulto => 'Peça para um adulto apertar OK';

  @override
  String get playerIndisponivel => 'Esse vídeo não está disponível';

  @override
  String get playerASeguir => 'A seguir';

  @override
  String get playerSemMaisVideos => 'Não há mais vídeos por aqui';

  @override
  String playerCortadoEm(Object ponto, Object duracao) {
    return 'cortado em $ponto de $duracao — a grade do YouTube nunca foi desenhada';
  }

  @override
  String get playerVerDeNovo => 'Ver de novo';

  @override
  String get playerTocar => 'Tocar';

  @override
  String resumoPerfis(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n perfis',
      one: '1 perfil',
    );
    return '$_temp0';
  }

  @override
  String resumoCategorias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n categorias',
      one: '1 categoria',
    );
    return '$_temp0';
  }

  @override
  String resumoAprovados(Object n) {
    return '$n aprovados';
  }

  @override
  String resumoBloqueados(Object n) {
    return '$n bloqueados';
  }

  @override
  String resumoEsperandoRevisao(Object n) {
    return '$n esperando revisão';
  }

  @override
  String resumoFontes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n canais e playlists cadastrados',
      one: '1 canal ou playlist cadastrado',
    );
    return '$_temp0';
  }

  @override
  String resumoRemocoes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n remoções — coisas retiradas no outro aparelho, que vão sumir também aqui',
      one: '1 remoção — coisas retiradas no outro aparelho, que vão sumir também aqui',
    );
    return '$_temp0';
  }

  @override
  String get resumoSemLimite => 'sem limite de tempo';

  @override
  String resumoMinutosPorDia(Object n) {
    return '$n min/dia';
  }

  @override
  String resumoDasAs(Object inicio, Object fim) {
    return 'das ${inicio}h às ${fim}h';
  }

  @override
  String trocaRecusaLinha(Object linha, Object motivo) {
    return 'linha $linha — $motivo';
  }

  @override
  String get trocaTextoGrandeDemais => 'texto grande demais';

  @override
  String get trocaNaoVeioNada => 'não veio nada';

  @override
  String get trocaLinhasDemais => 'linhas demais';

  @override
  String trocaParteIncompleta(Object parte) {
    return 'a parte $parte chegou incompleta ou alterada. Cole ela de novo, do começo ao fim.';
  }

  @override
  String get trocaParteDeOutraExportacao =>
      'esta parte é de outra exportação. Use as partes de uma exportação só, ou comece de novo.';

  @override
  String get trocaParteNaoCombina =>
      'esta parte não combina com as que já foram coladas.';

  @override
  String get trocaAindaFaltamPartes => 'ainda faltam partes';

  @override
  String trocaRegistrosNaoBatem(Object registros, Object chegaram) {
    return 'o arquivo diz ter $registros registros e chegaram $chegaram. Recomece a colagem.';
  }

  @override
  String get trocaConjuntoNaoConfere =>
      'o conjunto não confere. Recomece a colagem, ou exporte de novo.';

  @override
  String get trocaArquivoGrandeDemais =>
      'o arquivo é grande demais para um catálogo';

  @override
  String get trocaArquivoNaoETexto =>
      'o arquivo não é texto. Ele foi salvo por este app?';

  @override
  String get trocaArquivoNaoAbriu =>
      'não deu para abrir o arquivo. Ele ainda está na pasta?';

  @override
  String trocaLinhaApontaPara(String tipo) {
    String _temp0 = intl.Intl.selectLogic(tipo, {
      'video':
          'uma linha aponta para vídeo que não veio no arquivo nem existe aqui',
      'categoria': 'uma linha aponta para categoria que não veio no arquivo nem existe aqui',
      'fonte':
          'uma linha aponta para fonte que não veio no arquivo nem existe aqui',
      'perfil': 'uma linha aponta para perfil que não veio no arquivo nem existe aqui',
      'other':
          'uma linha aponta para algo que não veio no arquivo nem existe aqui',
    });
    return '$_temp0';
  }

  @override
  String get trocaOrigemNaoExiste =>
      'um vídeo veio marcado com uma origem que não existe aqui; ele entra sem a origem';

  @override
  String get driveMuitasMudancas =>
      'Muitas mudanças ao mesmo tempo em outro aparelho. Tentando de novo daqui a pouco.';

  @override
  String formatoLinhaLonga(Object n) {
    return 'linha longa demais ($n caracteres)';
  }

  @override
  String formatoJsonInvalido(Object erro) {
    return 'não é JSON válido: $erro';
  }

  @override
  String get formatoEsperavaObjeto => 'esperava um objeto JSON';

  @override
  String get formatoFaltaTipo => 'falta o campo \"t\" dizendo o tipo da linha';

  @override
  String formatoTipoDesconhecido(Object tipo) {
    return 'tipo de linha desconhecido: \"$tipo\"';
  }

  @override
  String get formatoCabecalhoLongo => 'cabeçalho longo demais';

  @override
  String get formatoPrimeiraLinhaNaoEJson =>
      'a primeira linha não é JSON. O texto começou no lugar certo?';

  @override
  String get formatoCabecalhoNaoEObjeto => 'o cabeçalho não é um objeto JSON';

  @override
  String formatoDesconhecido(Object formato) {
    return 'formato desconhecido: $formato';
  }

  @override
  String formatoCabecalhoSem(Object campo) {
    return 'cabeçalho sem \"$campo\" válido';
  }

  @override
  String formatoVersaoMaisNova(Object esquema, Object local) {
    return 'arquivo de uma versão mais nova do app (esquema $esquema, este aparelho lê até $local). Atualize o app.';
  }

  @override
  String get formatoNumeracaoInvalida => 'numeração de partes inválida';

  @override
  String get formatoParteSemLote =>
      'parte sem \"lote\": não dá para saber de qual exportação ela veio';

  @override
  String formatoParteSem(Object campo) {
    return 'parte sem \"$campo\"';
  }

  @override
  String validadorIdDeFonte(Object id, Object tipo) {
    return '\"$id\" não é um id válido para fonte do tipo $tipo';
  }

  @override
  String validadorCampo(Object campo, Object problema) {
    return 'campo \"$campo\": $problema';
  }

  @override
  String get validadorFaltando => 'faltando';

  @override
  String get validadorEsperavaTexto => 'esperava texto';

  @override
  String get validadorVazio => 'vazio';

  @override
  String validadorPassaDe(Object max) {
    return 'passa de $max caracteres';
  }

  @override
  String validadorNaoParece(Object oQueEra, Object valor) {
    return 'não parece $oQueEra: \"$valor\"';
  }

  @override
  String get validadorIdDeVideo => 'um id de vídeo do YouTube';

  @override
  String get validadorIdDeCanal => 'id de canal';

  @override
  String get validadorUmTema => 'um tema';

  @override
  String get validadorNomeDeFoto => 'o nome de uma foto';

  @override
  String get validadorEsperavaInteiro => 'esperava um número inteiro';

  @override
  String validadorForaDaFaixa(Object min, Object max) {
    return 'fora da faixa $min…$max';
  }

  @override
  String get validadorEsperavaBooleano => 'esperava true ou false';

  @override
  String validadorValorDesconhecido(Object valor) {
    return 'valor desconhecido \"$valor\"';
  }

  @override
  String get validadorEsperavaData => 'esperava uma data em texto';

  @override
  String validadorDataIlegivel(Object valor) {
    return 'data ilegível \"$valor\"';
  }

  @override
  String validadorDataVelha(Object valor) {
    return 'data velha demais ($valor)';
  }

  @override
  String validadorDataNoFuturo(Object valor) {
    return 'data no futuro ($valor)';
  }

  @override
  String get validadorNaoEUrlDoYoutube => 'não é um endereço https do YouTube';

  @override
  String get validadorEsperavaDias => 'esperava uma lista de dias';

  @override
  String validadorDiaInvalido(Object dia) {
    return 'dia inválido \"$dia\" (0 = domingo, 6 = sábado)';
  }

  @override
  String get validadorDiasVazio => 'lista de dias vazia';

  @override
  String get ingestaoSemConexao =>
      'Não foi possível falar com o YouTube agora.';

  @override
  String get ingestaoExistePublico =>
      'Existe e é público. Falta o pré-voo confirmar o embed.';

  @override
  String get ingestaoSemTitulo => 'Sem título';

  @override
  String get ingestaoRespostaIlegivel =>
      'O YouTube respondeu algo que não deu para ler.';

  @override
  String get ingestaoEmbedDesativado =>
      'O dono desativou a incorporação deste vídeo.';

  @override
  String get ingestaoPrivadoOuApagado => 'Vídeo privado ou apagado.';

  @override
  String ingestaoInconclusivo(Object status) {
    return 'O YouTube respondeu $status. Inconclusivo — vale tentar de novo mais tarde.';
  }

  @override
  String get ingestaoNaoEraFeed =>
      'A resposta não era um feed. O canal ou a playlist pode não existir mais.';

  @override
  String get ingestaoNaoEraFeedDoYoutube =>
      'A resposta não era um feed do YouTube.';

  @override
  String get ingestaoFeedVazio =>
      'O feed veio vazio — canal sem vídeos públicos, ou playlist sem itens.';

  @override
  String get ingestaoEhFonte => 'É um canal ou playlist. Cadastre como fonte.';

  @override
  String get ingestaoVideoEPlaylist =>
      'Esse link tem vídeo e playlist. Qual dos dois?';

  @override
  String ingestaoTituloProvisorio(Object id) {
    return 'Vídeo $id';
  }

  @override
  String get ingestaoAoVivo =>
      'Adicionado, mas é transmissão ao vivo — a duração muda e o conteúdo não passou por revisão antes de ir ao ar.';

  @override
  String get linkVazio => 'Link vazio.';

  @override
  String get linkNaoParece => 'Não parece um link.';

  @override
  String linkHostDeFora(Object host) {
    return '$host não é um endereço do YouTube.';
  }

  @override
  String get linkSemVideo => 'Link sem vídeo.';

  @override
  String get linkSemNada => 'Link sem vídeo, playlist ou canal.';

  @override
  String get linkVideoSemId => 'Link de vídeo sem o id.';

  @override
  String get linkSemId => 'Link sem o id.';

  @override
  String get linkPlaylistSemId => 'Link de playlist sem o id.';

  @override
  String get linkSemCanal => 'Link sem o canal.';

  @override
  String linkIdDeCanalInvalido(Object id) {
    return '\"$id\" não é um id de canal.';
  }

  @override
  String get linkNaoReconhecido => 'Não reconheci esse endereço do YouTube.';

  @override
  String linkIdDeVideoInvalido(Object id) {
    return '\"$id\" não é um id de vídeo.';
  }

  @override
  String linkListaRecusada(String tipo) {
    String _temp0 = intl.Intl.selectLogic(tipo, {
      'WL': 'a lista \"assistir mais tarde\", que muda sozinha',
      'LL': 'a lista de vídeos curtidos, que muda sozinha',
      'FL': 'a lista de favoritos, que muda sozinha',
      'other': 'o mix gerado automaticamente pelo YouTube',
    });
    return 'Não dá para usar $_temp0.';
  }

  @override
  String get recebidoAoVivo => 'Transmissão ao vivo';

  @override
  String get recebidoVideo => 'Vídeo';

  @override
  String recebidoPlaylist(Object secao) {
    return 'Playlist inteira — os vídeos novos chegam em \"$secao\"';
  }

  @override
  String recebidoCanal(Object secao) {
    return 'Canal inteiro — os vídeos novos chegam em \"$secao\"';
  }

  @override
  String get controleAparelhoSemNome => 'Aparelho';

  @override
  String historicoHoras(Object h) {
    return '${h}h';
  }

  @override
  String get paisAbaEsteAparelho => 'Este aparelho';

  @override
  String get paisAbaEsteAparelhoDescricao =>
      'O que protege este aparelho quando fica com a criança';

  @override
  String get paisListaParaAprovar => 'Para aprovar';

  @override
  String get paisListaCanais => 'Canais';

  @override
  String get paisListaPlaylists => 'Playlists';

  @override
  String get paisNadaNesteAparelho => 'Nada para proteger neste aparelho.';

  @override
  String get paisNadaParaAprovar =>
      'Nada esperando você. O que você compartilhar do YouTube e o que chegar dos canais aparece aqui.';

  @override
  String get paisPlaylistsVazio =>
      'Cole o link de uma playlist na caixa lá em cima para seguir. Os vídeos novos chegam em \"Para aprovar\".';

  @override
  String paisAprovarTodos(Object n) {
    return 'Aprovar todos ($n)';
  }

  @override
  String paisAprovadosContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n vídeos liberados.',
      one: '1 vídeo liberado.',
    );
    return '$_temp0';
  }

  @override
  String paisNaoTocamContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n não tocam fora do YouTube e ficaram em \"Não foi possível\".',
      one: '1 não toca fora do YouTube e ficou em \"Não foi possível\".',
    );
    return '$_temp0';
  }

  @override
  String get controlePorPertoCurto =>
      'Pause ou mude o volume dos tablets daqui, sem levantar. Eles precisam estar perto: no mesmo Wi-Fi ou no roteador deste celular.';

  @override
  String get controleForaDeAlcance => 'Fora de alcance';

  @override
  String get controleLiberarTablet => 'Liberar';

  @override
  String get controleMais => 'Mais';

  @override
  String get controleMenos => 'Menos';

  @override
  String get controleOutroTablet =>
      'Tem outro tablet na família? Pareie também.';

  @override
  String get criancasAdicionar => 'Adicionar criança';

  @override
  String get criancasApps => 'Apps';

  @override
  String get criancasGerenciar => 'Adicionar ou remover crianças';

  @override
  String get criancasHistoricoDaCrianca => 'O que assistiu';

  @override
  String get criancasNenhumaTitulo => 'Nenhuma criança ainda';

  @override
  String get criancasNenhuma =>
      'Crie o perfil de cada criança: cada uma ganha a tela dela, o tempo dela e o histórico dela.';

  @override
  String criancasAppsLiberados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n liberados',
      one: '1 liberado',
      zero: 'Nenhum liberado',
    );
    return '$_temp0';
  }

  @override
  String criancasTempoHoje(Object minutos, Object limite) {
    return '$minutos de $limite min hoje';
  }

  @override
  String criancasTempoSemLimite(Object minutos) {
    return 'Sem limite · $minutos min hoje';
  }

  @override
  String get protecaoBeneficioApps => 'Só abrem os apps que você liberar';

  @override
  String get protecaoBeneficioLoja => 'Play Store e ajustes só com o seu PIN';

  @override
  String protecaoBeneficioInicio(Object app) {
    return 'O botão de início sempre volta para o $app';
  }

  @override
  String get protecaoBeneficioTempo =>
      'O tempo nos jogos conta no limite do dia';

  @override
  String get protecaoEscondida => 'Escondida';

  @override
  String get protecaoVisivel => 'Visível';

  @override
  String get protecaoSoParaVoce => 'Só para você';

  @override
  String protecaoHeroiTitulo(Object app) {
    return 'Transforme este aparelho num $app';
  }

  @override
  String protecaoHeroiTituloLigada(Object app) {
    return 'Este aparelho é um $app';
  }

  @override
  String protecaoHeroiTexto(Object app) {
    return 'Com o $app como tela inicial, a criança só encontra o mundo que você montou para ela. Sair dele, só com você.';
  }

  @override
  String protecaoHeroiTextoLigada(Object app) {
    return 'A criança só encontra o que você liberou, e o $app volta sozinho se ela tentar sair.';
  }

  @override
  String get sincEmDia => 'Em dia';

  @override
  String get sincSincronizar => 'Sincronizar';
}
