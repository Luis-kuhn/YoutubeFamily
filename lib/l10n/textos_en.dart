// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'textos.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TextosEn extends Textos {
  TextosEn([String locale = 'en']) : super(locale);

  @override
  String get comumSair => 'Exit';

  @override
  String get comumPronto => 'Done';

  @override
  String get comumDesligado => 'Off';

  @override
  String get paisTitulo => 'Parent area';

  @override
  String get paisAbaVideos => 'Videos';

  @override
  String get paisAbaCriancas => 'Kids';

  @override
  String get paisAbaControle => 'Remote';

  @override
  String get paisAbaSincronizar => 'Sync';

  @override
  String get paisAbaAjustes => 'Settings';

  @override
  String get paisAbaVideosDescricao => 'What the kids can watch';

  @override
  String get paisAbaCriancasDescricao =>
      'Each kid’s history, screen time and apps';

  @override
  String get paisAbaControleDescricao =>
      'The family’s tablets, from your phone';

  @override
  String get paisAbaSincronizarDescricao =>
      'The same catalog on every family device';

  @override
  String get paisAbaAjustesDescricao =>
      'The app’s language, the PIN and the walkthrough';

  @override
  String get paisAndroidNaoAbriuLoja => 'Android didn’t open the Play Store.';

  @override
  String get paisAndroidNaoAbriuAjustes => 'Android didn’t open Settings.';

  @override
  String get paisLendoLinks => 'Reading the links…';

  @override
  String paisLendoLinksContagem(Object lidos) {
    return 'Reading the links… ($lidos)';
  }

  @override
  String get paisSeguindoFonte => 'Following channel or playlist…';

  @override
  String paisLinksAdicionados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n links added.',
      one: '1 link added.',
    );
    return '$_temp0';
  }

  @override
  String paisLinksRecusados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n didn’t work.',
      one: '1 didn’t work.',
    );
    return '$_temp0';
  }

  @override
  String paisFontesSeguidas(int seguidos, int novos) {
    String _temp0 = intl.Intl.pluralLogic(
      seguidos,
      locale: localeName,
      other: '$seguidos channels or playlists followed',
      one: '1 channel or playlist followed',
    );
    String _temp1 = intl.Intl.pluralLogic(
      novos,
      locale: localeName,
      other: '$novos videos waiting for you in “New from channels”.',
      one: '1 video waiting for you in “New from channels”.',
      zero: 'no videos waiting for you in “New from channels”.',
    );
    return '$_temp0 — $_temp1';
  }

  @override
  String paisLiberadosSozinhosContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n videos from trusted channels were auto-allowed.',
      one: '1 video from a trusted channel was auto-allowed.',
    );
    return '$_temp0';
  }

  @override
  String paisCanaisNaoEncontrados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n channels weren’t found.',
      one: '1 channel wasn’t found.',
    );
    return '$_temp0';
  }

  @override
  String get paisProcurandoNoCanal => 'Looking for new videos on the channel…';

  @override
  String paisProcurandoNosCanais(Object atual, Object total) {
    return 'Looking for new videos on the channels ($atual of $total)…';
  }

  @override
  String get paisYoutubeFalhouCanais =>
      'Couldn’t reach YouTube right now — the channels will try again the next time you open this screen.';

  @override
  String get paisChegaramVideosNovos => 'New videos arrived from the channels.';

  @override
  String paisVerificandoContagem(Object atual, Object total) {
    return 'Checking $atual of $total…';
  }

  @override
  String paisVerificandoVideo(Object titulo) {
    return 'Checking “$titulo”…';
  }

  @override
  String get paisVideoSemEmbed =>
      'This video can’t play outside YouTube — it went to “Can’t play”.';

  @override
  String get paisNaoConfirmouTente =>
      'Couldn’t confirm right now (network or YouTube limit). Try allowing it again in a little while.';

  @override
  String get paisEsteCanal => 'this channel';

  @override
  String paisConfiancaLigada(Object nome) {
    return 'Whatever arrives from “$nome” goes straight to the kids, after the technical check. You’ll see those videos in “Allowed”, marked “Auto-allowed”.';
  }

  @override
  String paisConfiancaDesligada(Object nome) {
    return 'Whatever arrives from “$nome” will wait for you in “New from channels” again.';
  }

  @override
  String get paisNadaCopiado =>
      'Nothing has been copied. Copy the link in YouTube and tap Paste.';

  @override
  String get paisNovosDosCanais => 'New from channels';

  @override
  String get paisNovosDosCanaisExplicacao =>
      'From the channels you follow. Nothing shows up for the kids until you allow it.';

  @override
  String get paisLiberar => 'Allow';

  @override
  String get paisBloquear => 'Block';

  @override
  String get paisAindaVerificando => 'Still checking';

  @override
  String get paisAindaVerificandoExplicacao =>
      'Couldn’t confirm right now (network or YouTube limit). It’s not a rejection — you can try again.';

  @override
  String get paisVerificarDeNovo => 'Check again';

  @override
  String get paisLiberados => 'Allowed';

  @override
  String get paisLiberadosVazio =>
      'Nothing allowed yet — paste a link up there.';

  @override
  String get paisLiberadosExplicacao =>
      'This is what the kids see. In “Categories” you choose which shelf of their screen each video goes on.';

  @override
  String get paisSeloLiberadoSozinho => 'Auto-allowed';

  @override
  String get paisCategorias => 'Categories';

  @override
  String get paisNaoFoiPossivel => 'Can’t play';

  @override
  String get paisNaoFoiPossivelExplicacao =>
      'These videos don’t play outside YouTube, by the publisher’s choice. They don’t show up for the kids.';

  @override
  String get paisCanaisVazio =>
      'Paste a channel link in the box up there to follow it. New videos arrive in “To approve”.';

  @override
  String get paisCanaisExplicacao =>
      'New videos arrive in “New from channels” whenever you open this screen — or go straight to the kids if you tap “Auto-allow”. YouTube only shows the 15 most recent from each one — for an older video, paste its link.';

  @override
  String get paisPlayStore => 'Play Store';

  @override
  String get paisPlayStoreDetalhe => 'Download new apps';

  @override
  String get paisAjustesDoAndroid => 'Android settings';

  @override
  String get paisAjustesDoAndroidDetalhe => 'Wi-Fi, accounts, system';

  @override
  String get paisTodosOsApps => 'All apps';

  @override
  String get paisTodosOsAppsDetalhe => 'The ones the kid doesn’t see';

  @override
  String get paisNadaParaControlar => 'Nothing to control on this device.';

  @override
  String get paisAppsNovos => 'New apps';

  @override
  String get paisAppsNovosExplicacao =>
      'Installed on this device since your last visit. The kid only sees the ones you allow for them.';

  @override
  String get paisDeixarEscondido => 'Keep hidden';

  @override
  String paisLiberadoPara(Object nome) {
    return 'Allowed for $nome';
  }

  @override
  String paisLiberarPara(Object nome) {
    return 'Allow for $nome';
  }

  @override
  String get paisRecebidos => 'Received';

  @override
  String get paisRecebidosExplicacao =>
      'You sent these with Share. Nothing shows up for the kids until you allow it.';

  @override
  String get paisSeguir => 'Follow';

  @override
  String get paisDescartar => 'Discard';

  @override
  String get paisAdicionarVideos => 'Add videos';

  @override
  String get paisColeLinksTv =>
      'Paste YouTube links — video, channel or playlist. Several at once is fine, separated by ; or one per line.';

  @override
  String paisColeLinks(Object app) {
    return 'Paste YouTube links — video, channel or playlist, several at once. Or, in the YouTube app, tap Share and choose $app.';
  }

  @override
  String get paisAdicionar => 'Add';

  @override
  String get paisColar => 'Paste';

  @override
  String get paisPlaylist => 'Playlist';

  @override
  String get paisCanal => 'Channel';

  @override
  String get paisFonteLiberaSozinho => 'Auto-allows whatever arrives';

  @override
  String get paisFonteVoceRevisa => 'You review whatever arrives';

  @override
  String get paisRevisarAntes => 'Review first';

  @override
  String get paisLiberarSozinho => 'Auto-allow';

  @override
  String get paisPararDeSeguir => 'Unfollow';

  @override
  String get paisAindaNaoProcurado => 'not checked yet';

  @override
  String get paisProcuradoAgora => 'checked just now';

  @override
  String paisProcuradoHaMinutos(Object n) {
    return 'checked $n min ago';
  }

  @override
  String paisProcuradoHaHoras(Object n) {
    return 'checked $n h ago';
  }

  @override
  String paisProcuradoHaDias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'checked $n days ago',
      one: 'checked 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get criancasPerfis => 'Profiles';

  @override
  String get criancasTempoDeTela => 'Screen time';

  @override
  String get criancasTempoDeTelaDetalhe => 'Limit, schedule and breaks';

  @override
  String get criancasHistorico => 'History';

  @override
  String get criancasHistoricoDetalhe => 'What they watched';

  @override
  String get criancasGaleria => 'Gallery in themes';

  @override
  String get criancasGaleriaLiberada => 'Allowed';

  @override
  String get criancasGaleriaBloqueada => 'Blocked';

  @override
  String get criancasGaleriaLiberadaTexto =>
      'On the themes screen, the kid picks a photo from this device’s gallery as their background, without asking for the PIN.';

  @override
  String get criancasGaleriaBloqueadaTexto =>
      'On the themes screen, using a photo from the gallery asks for your PIN. Allow it so the kid can choose on their own.';

  @override
  String get criancasBloquearGaleria => 'Block the gallery';

  @override
  String get criancasLiberarGaleria => 'Allow the gallery';

  @override
  String get sincDriveEmDia => 'Google Drive is up to date.';

  @override
  String get sincDriveNaoSincronizou =>
      'Google Drive didn’t sync just now: see its card below.';

  @override
  String get sincPareieNaAbaControle =>
      'For the tablets to get it right away, pair them in the Remote tab.';

  @override
  String get sincAtualizarAparelhos => 'Update the devices';

  @override
  String get sincAtualizarAparelhosTexto =>
      'Sends what you changed here right now and asks the nearby tablets to fetch it immediately. Without this, they fetch it on their own within a few minutes.';

  @override
  String get sincAtualizando => 'Updating…';

  @override
  String get sincAtualizarAgora => 'Update now';

  @override
  String get sincGoogleDrive => 'Google Drive';

  @override
  String get sincIndisponivelAqui => 'Not available here';

  @override
  String get sincSemServicosDoGoogle =>
      'This device doesn’t have Google services (a Fire TV, for example). To bring the catalog over, use the text file.';

  @override
  String get sincArquivoDeTexto => 'Text file (.txt)';

  @override
  String get sincArquivoDeTextoTexto =>
      'By hand, without Google: the catalog becomes a text you can copy, save or send on WhatsApp, and the other device checks it before saving. Works for the TV. The PIN doesn’t go with it.';

  @override
  String get sincEnviar => 'Send';

  @override
  String get sincReceber => 'Receive';

  @override
  String get senhaTrocada => 'PIN changed. Use the new one next time.';

  @override
  String get senhaContinua => 'The PIN stays the same.';

  @override
  String get ajustesLingua => 'Language';

  @override
  String get ajustesLinguaTexto =>
      'The whole app switches right away, here and on your child’s screens. Only on this device.';

  @override
  String get senhaDosPais => 'Parent PIN';

  @override
  String get senhaDosPaisTexto =>
      'It locks this area and unlocks extra screen time. If someone saw you type it, change it.';

  @override
  String get senhaTrocar => 'Change the PIN';

  @override
  String get senhaComoFunciona => 'How it works';

  @override
  String get senhaComoFuncionaTexto =>
      'Where the parent door is, how to add videos and how to send a YouTube video straight here.';

  @override
  String get senhaVerPassoAPasso => 'See the walkthrough';

  @override
  String senhaSobreOApp(Object app) {
    return 'Only the videos you chose. The catalog stays on this device and, if you turn on sync, in your own Google Drive: there’s no $app account, no server, no ads. $app is an independent app, not affiliated with YouTube or Google.';
  }

  @override
  String controleNaoAchou(Object app) {
    return 'Couldn’t find the tablet. It needs to be nearby, with $app open and on the same Wi-Fi (or on this phone’s hotspot).';
  }

  @override
  String get controleSemResposta =>
      'The tablet didn’t answer. Move closer and try again.';

  @override
  String get controleDesconhecido =>
      'The tablet no longer recognizes this phone. Pair again.';

  @override
  String get controleRecusado =>
      'The tablet refused the request. If it keeps happening, pair again.';

  @override
  String controleAvisoNaoAchou(Object nome, Object app) {
    return 'Couldn’t find “$nome” nearby (it needs $app open).';
  }

  @override
  String controleAvisoNaoRespondeu(Object nome) {
    return '“$nome” didn’t answer.';
  }

  @override
  String controleAvisoAtualizando(Object nome) {
    return '“$nome” is updating.';
  }

  @override
  String controleAvisoSemDrive(Object nome) {
    return '“$nome” isn’t connected to Google Drive: turn it on in the Sync tab of its parent area.';
  }

  @override
  String controleAvisoVersaoVelha(Object nome, Object app) {
    return '“$nome” needs the new version of $app.';
  }

  @override
  String get controleNenhumTablet =>
      'None yet. Pair the kid’s tablet once and the pause button shows up here.';

  @override
  String get controleParearTablet => 'Pair a tablet';

  @override
  String get controleQuemControla => 'Who controls this device';

  @override
  String get controleCelularPode =>
      'Can pause this device and change its maximum volume.';

  @override
  String get controleEsquecer => 'Forget';

  @override
  String get controleNinguem =>
      'Nobody. Do this on the kid’s tablet, with your phone next to it.';

  @override
  String get controleDeixarCelularControlar =>
      'Let a phone control this device';

  @override
  String get controleProcurandoTablet => 'Looking for the tablet…';

  @override
  String get controleSemNoticias => 'No news.';

  @override
  String get controlePausado => 'Paused';

  @override
  String get controleLiberado => 'Unpaused';

  @override
  String get controleVolumeSemLimite => 'no volume limit';

  @override
  String controleVolumeAte(Object volume) {
    return 'volume up to $volume%';
  }

  @override
  String get controleProcurar => 'Search';

  @override
  String get controlePausar => 'Pause';

  @override
  String get controleSemLimite => 'No limit';

  @override
  String get controleLimitar => 'Limit';

  @override
  String get controleTirarLimite => 'Remove the limit';

  @override
  String get controleAtualizarVideos => 'Update videos';

  @override
  String get controlePareamentoNaoConfirmado =>
      'The pairing wasn’t confirmed on the tablet.';

  @override
  String get controleConfiraNumero =>
      'Check that the tablet shows this same number and tap “The numbers match” on the tablet.';

  @override
  String get controleNumeroOutro =>
      'If the number is different, tap “They don’t match” on the tablet: someone may be in the middle of the conversation.';

  @override
  String get controleNoTabletAbra =>
      'On the kid’s tablet, open the parent area → Remote → “Let a phone control this device”. It shows up here.';

  @override
  String get controleProcurando => 'Searching…';

  @override
  String get controleNenhumEsperando => 'No tablet waiting nearby.';

  @override
  String get controleProcurarDeNovo => 'Search again';

  @override
  String get controleDeixarCelular => 'Let a phone control it';

  @override
  String get controleObedece => 'Done! This device now obeys the paired phone.';

  @override
  String get controleNenhumPareou => 'No phone paired in time.';

  @override
  String get controleEsperarDeNovo => 'Wait again';

  @override
  String get controleNoCelularAbra =>
      'On your phone, open the parent area → Remote → “Pair a tablet” and choose this device. Both need to be close, on the same Wi-Fi or with this device on the phone’s hotspot.';

  @override
  String get controleEsperandoCelular => 'Waiting for the phone…';

  @override
  String controleQuerControlar(Object nome) {
    return '“$nome” wants to control this device. Is the number below the same one shown on the phone?';
  }

  @override
  String get controleNumerosBatem => 'The numbers match';

  @override
  String get controleNaoBatem => 'They don’t match';

  @override
  String get protecaoVoltouTelaInicial =>
      'The device went back to its previous home screen.';

  @override
  String protecaoTelaInicialRecusada(Object app) {
    return 'The home screen is still the previous one. To use $app, tap again and confirm Android’s question.';
  }

  @override
  String protecaoTelaInicialAjustes(Object app) {
    return 'Choose $app in Android’s list of home screens and come back here.';
  }

  @override
  String protecaoTelaInicialTravado(Object app) {
    return 'While $app is locked on screen, Android won’t let you change the home screen. Turn off the lock first.';
  }

  @override
  String get protecaoTelaInicialIndisponivel =>
      'This device didn’t allow changing the home screen.';

  @override
  String get protecaoTravarAgora => 'Lock now';

  @override
  String get protecaoSemSenhaDeTela =>
      'Heads up: this device has no screen lock, so anyone can release the lock by holding Back and Overview (or swiping up from the bottom and holding). Set a screen lock in Android settings.';

  @override
  String get protecaoPedeSenhaParaSoltar =>
      'To release it, Android asks for the device’s screen lock — including when you turn off the lock here.';

  @override
  String get protecaoFaltaUmPasso =>
      'One step left: in Android settings, look for “App pinning” and turn on asking for the PIN before unpinning. Without it, holding Back and Overview releases the lock with no password.';

  @override
  String get protecaoConfiraFixacao =>
      'Check in Android settings, under “App pinning”, that asking for the PIN before unpinning is on. That’s what stops the kid from releasing it on their own.';

  @override
  String get protecaoLigada => 'On';

  @override
  String get protecaoDesligada => 'Off';

  @override
  String get protecaoPararDeUsar => 'Stop using';

  @override
  String get protecaoUsarComoTelaInicial => 'Use as home screen';

  @override
  String protecaoAppsBarrados(Object app) {
    return 'Apps you haven’t allowed are blocked: if your kid reaches one — the Play Store opened by an ad, Android settings from the notification shade — $app comes right back. The Play Store only opens from the parent area.';
  }

  @override
  String protecaoFaltaAcessoAoUso(Object app) {
    return 'One step left to block the apps you haven’t allowed, like the Play Store opened by an ad: $app needs to see which app is on screen. Tap Allow and turn on $app in the list that opens.';
  }

  @override
  String get protecaoPermitir => 'Allow';

  @override
  String get protecaoFaltaPermitir => 'Needs permission';

  @override
  String get protecaoAntesDeLigar =>
      'On the kid’s device, not yours. Before turning it on: turn off the voice assistant in Android settings, since it opens apps by voice, and require a password for Play Store purchases.';

  @override
  String get protecaoOuvidos => 'Ear protection';

  @override
  String protecaoAte(Object limite) {
    return 'Up to $limite%';
  }

  @override
  String get protecaoVolumeSemLimiteTexto =>
      'Choose how high the volume goes in videos. The volume buttons stop there, no matter how much the kid presses, and the limit is saved on this device.';

  @override
  String get protecaoVolumeComLimiteTexto =>
      'In videos, the volume buttons stop at the marked limit, no matter how much the kid presses. Tap a bar to change it.';

  @override
  String get protecaoLimitarVolume => 'Limit the volume';

  @override
  String protecaoSemSair(Object app) {
    return 'No leaving $app';
  }

  @override
  String get protecaoTravadoAgora => 'Locked now';

  @override
  String get protecaoSoltoAgora => 'Unlocked now';

  @override
  String protecaoTravaDesligadaTexto(Object app) {
    return 'The kid can’t leave the app on their own: the home and recent apps buttons stop working. Every time $app opens, Android asks whether it can pin the screen, and an adult confirms.';
  }

  @override
  String protecaoTravaTravadaTexto(Object app) {
    return 'The kid can’t leave the app on their own. Every time $app opens, Android asks whether it can pin the screen: confirm before handing over the device.';
  }

  @override
  String get protecaoTravaSoltaTexto =>
      'The lock is on, but the app is unlocked right now. It asks to pin the next time it opens.';

  @override
  String get protecaoDesligarTrava => 'Turn off the lock';

  @override
  String get protecaoLigarTrava => 'Turn on the lock';

  @override
  String get protecaoTravaRapida => 'Quick lock';

  @override
  String protecaoTravaRapidaLigadaTexto(Object app) {
    return 'On the “Who’s watching today?” screen, hold the Parents padlock for 1 second: a ring fills around it and $app locks right away. When locked, the same gesture asks for the PIN and unlocks.';
  }

  @override
  String protecaoTravaRapidaDesligadaTexto(Object app) {
    return 'Lock $app without opening settings: hold the Parents padlock for 1 second. To unlock, the same gesture and the PIN.';
  }

  @override
  String get protecaoDesligarAtalho => 'Turn off the shortcut';

  @override
  String get protecaoLigarAtalho => 'Turn on the shortcut';

  @override
  String protecaoMesmaTrava(Object app) {
    return 'It’s the same lock as “No leaving $app”. Android still asks whether it can pin the screen: confirm before handing over the device.';
  }

  @override
  String get protecaoAppsDaCrianca => 'Kid’s apps';

  @override
  String get protecaoBarra => 'Android bar';

  @override
  String get protecaoBarraEscondidaTexto =>
      'The Android bar stays hidden in the whole app. Swipe from the edge of the screen to make it appear for a moment.';

  @override
  String get protecaoBarraVisivelTexto =>
      'The Android bar shows at the top and bottom, except during videos.';

  @override
  String get protecaoMostrarBarra => 'Show the Android bar';

  @override
  String get protecaoEsconderBarra => 'Hide the Android bar';

  @override
  String protecaoLimiteDoVolume(Object limite) {
    return 'Volume limit: $limite%';
  }

  @override
  String get protecaoFoneDeOuvido => 'With headphones, a lower limit applies.';

  @override
  String get comumCancelar => 'Cancel';

  @override
  String comumListaDe2(Object a, Object b) {
    return '$a and $b';
  }

  @override
  String comumListaDe3(Object a, Object b, Object c) {
    return '$a, $b and $c';
  }

  @override
  String get protecaoNomeTelaInicial => 'home screen';

  @override
  String get protecaoNomeTrava => 'lock';

  @override
  String get protecaoNomeVolume => 'volume';

  @override
  String get protecaoTudoLigado => 'All on';

  @override
  String protecaoLigadasDe(Object ligadas, Object total) {
    return '$ligadas of $total on';
  }

  @override
  String get protecaoSubtituloNenhuma => 'For the device the kid uses';

  @override
  String get protecaoSubtituloTodas => 'Everything on for this device';

  @override
  String protecaoSubtituloAlgumas(Object ligadas, Object total) {
    return '$ligadas of $total protections on';
  }

  @override
  String get trocaCopiado =>
      'Copied. Paste it in the parent area of the other device.';

  @override
  String trocaParteCopiada(Object parte) {
    return 'Part $parte copied. Paste it there before coming back for the next one.';
  }

  @override
  String trocaNaoSalvou(Object erro) {
    return 'Couldn’t save the file ($erro). Copy and paste still works.';
  }

  @override
  String trocaSalvo(Object arquivo, Object caminho) {
    return 'Saved: $arquivo. On the other device, open Receive and choose the file. From a computer: adb pull $caminho';
  }

  @override
  String trocaParteRecebida(Object parte, Object total, Object faltando) {
    return 'Part $parte of $total received. Still to paste: $faltando.';
  }

  @override
  String trocaParteRecebidaRepetida(
    Object parte,
    Object total,
    Object faltando,
  ) {
    return 'Part $parte of $total received (it had already come). Still to paste: $faltando.';
  }

  @override
  String trocaArquivoEhParte(Object arquivo, Object parte, Object total) {
    return '$arquivo is only part $parte of $total — parts are for pasting on the TV. Use the file that “Save file” creates, which comes whole.';
  }

  @override
  String get trocaArquivoDescartado => 'File discarded. Nothing was saved.';

  @override
  String get trocaColagemDescartada => 'Paste discarded. Nothing was saved.';

  @override
  String get trocaNadaMudou =>
      'Nothing changed: this device was already up to date with that file.';

  @override
  String trocaItensEntraram(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Done. $n items went into this device’s catalog.',
      one: 'Done. 1 item went into this device’s catalog.',
    );
    return '$_temp0';
  }

  @override
  String get trocaEnviarParaOutro => 'Send to another device';

  @override
  String get trocaVaiNesteTexto => 'Goes in this text';

  @override
  String get trocaCopieECole =>
      'Copy the text and paste it in the parent area of the other device.';

  @override
  String trocaCatalogoGrande(Object n) {
    return 'The catalog is big, so it came out in $n parts. Copy and paste ONE at a time — the other device tells you what’s missing.';
  }

  @override
  String get trocaCopiarTexto => 'Copy the text';

  @override
  String trocaCopiarParte(Object parte, Object total) {
    return 'Copy part $parte of $total';
  }

  @override
  String get trocaProximaParte => 'Next part';

  @override
  String get trocaSalvarArquivo => 'Save file';

  @override
  String get trocaReceberDeOutro => 'Receive from another device';

  @override
  String get trocaColeAqui =>
      'Paste here the text the other device created. On the TV, open the field and scan the QR code with your phone: you can paste from there.';

  @override
  String get trocaColarCatalogo => 'Paste the catalog';

  @override
  String get trocaConferir => 'Check';

  @override
  String get trocaImportar => 'Import';

  @override
  String get trocaIstoVaiEntrar => 'This is what will go into this device';

  @override
  String trocaLinhasDeFora(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lines were left out:',
      one: '1 line was left out:',
    );
    return '$_temp0';
  }

  @override
  String trocaEMais(Object n) {
    return 'and $n more…';
  }

  @override
  String get trocaOuAbraArquivo => 'Or open a file from this device';

  @override
  String trocaNenhumArquivo(Object pasta) {
    return 'No files yet. From a computer: adb push burrow-YYYY-MM-DD.txt $pasta/';
  }

  @override
  String trocaBytes(Object n) {
    return '$n bytes';
  }

  @override
  String get trocaArquivoDeTexto => 'Text file';

  @override
  String get trocaNadaAinda => 'Nothing yet.';

  @override
  String get comumAgoraNao => 'Not now';

  @override
  String get driveNadaMudou =>
      'Nothing changed: this device still isn’t syncing.';

  @override
  String get driveDesconectado =>
      'Disconnected. This device’s catalog and the one in Drive stay as they were; the other devices keep syncing.';

  @override
  String driveExplicacao(Object app) {
    return 'Syncs on its own: what you allow on your phone shows up on the kid’s tablet within a few minutes. It lives in a hidden folder in your Google Drive that only $app opens. The PIN doesn’t go with it.';
  }

  @override
  String get driveConectando => 'Connecting…';

  @override
  String get driveConectar => 'Connect to Google';

  @override
  String get drivePrecisaDeVoce => 'Needs you';

  @override
  String get driveLigado => 'On';

  @override
  String get driveComProblema => 'Having trouble';

  @override
  String get driveConectarDeNovo => 'Connect again';

  @override
  String get driveDesconectar => 'Disconnect';

  @override
  String get driveConecteOsOutros =>
      'Connect the other devices with the same account. The Fire TV doesn’t have Google services: for it, use the text file below.';

  @override
  String get driveJaTemCatalogo => 'There’s already a catalog in Drive';

  @override
  String driveJuntarPergunta(Object email, Object app) {
    return 'The account $email already holds a $app catalog. Merge it with this device’s? What only exists here goes up to Drive, what only exists there comes here, and nothing is deleted.';
  }

  @override
  String driveJuntarPerguntaGravado(Object email, Object app, Object quando) {
    return 'The account $email already holds a $app catalog, saved $quando. Merge it with this device’s? What only exists here goes up to Drive, what only exists there comes here, and nothing is deleted.';
  }

  @override
  String get driveJuntar => 'Merge';

  @override
  String driveConectadoComo(Object email) {
    return 'Connected as $email.';
  }

  @override
  String get driveSincronizando => 'Syncing…';

  @override
  String driveEmDia(Object quando) {
    return 'Up to date $quando.';
  }

  @override
  String driveSemInternet(Object app) {
    return 'No internet right now; $app will try again on its own.';
  }

  @override
  String get driveReconectar =>
      'Google asked to connect again. Until then, this device won’t receive or send changes.';

  @override
  String driveContaDiferente(Object email) {
    return 'Google answered with a different account, not $email. Connect again choosing that account.';
  }

  @override
  String get driveCheio =>
      'Your Google Drive is out of space. Free up space and tap “Update now”.';

  @override
  String driveLimite(Object app) {
    return 'Google asked for a break; $app will try again in a few minutes.';
  }

  @override
  String driveAtualizarApp(Object app) {
    return 'Another device is using a newer version of $app. Update the app on this device to keep syncing.';
  }

  @override
  String driveFalha(Object app) {
    return 'Couldn’t sync right now. $app will try again in a few minutes.';
  }

  @override
  String driveFalhaDetalhe(Object detalhe, Object app) {
    return 'Couldn’t sync right now ($detalhe). $app will try again in a few minutes.';
  }

  @override
  String driveRecusouApp(Object app) {
    return 'Google refused this app ($app’s Google Cloud setup is missing). Nothing was sent.';
  }

  @override
  String get driveConexaoNaoTerminou =>
      'The connection with Google didn’t finish, and nothing was sent. Tap “Connect to Google” to try again.';

  @override
  String get driveSemInternetTente =>
      'No internet right now. Connect the device and try again.';

  @override
  String driveCatalogoMaisNovo(Object app) {
    return 'The catalog in your Drive came from a newer version of $app. Update the app and try again.';
  }

  @override
  String get driveCheioTente =>
      'Your Google Drive is out of space. Free up space and try again.';

  @override
  String get driveNaoDeuParaFalar =>
      'Couldn’t reach Google Drive right now. Try again.';

  @override
  String driveQuandoHoje(Object hora) {
    return 'at $hora';
  }

  @override
  String driveQuandoOutroDia(Object dia, Object mes, Object hora) {
    return 'on $dia/$mes at $hora';
  }

  @override
  String get comumVoltar => 'Back';

  @override
  String comumDiaEMes(Object dia, Object mes) {
    return '$dia/$mes';
  }

  @override
  String get diaDomingo => 'Sunday';

  @override
  String get diaSegunda => 'Monday';

  @override
  String get diaTerca => 'Tuesday';

  @override
  String get diaQuarta => 'Wednesday';

  @override
  String get diaQuinta => 'Thursday';

  @override
  String get diaSexta => 'Friday';

  @override
  String get diaSabado => 'Saturday';

  @override
  String get diaSiglaDomingo => 'Sun';

  @override
  String get diaSiglaSegunda => 'Mon';

  @override
  String get diaSiglaTerca => 'Tue';

  @override
  String get diaSiglaQuarta => 'Wed';

  @override
  String get diaSiglaQuinta => 'Thu';

  @override
  String get diaSiglaSexta => 'Fri';

  @override
  String get diaSiglaSabado => 'Sat';

  @override
  String get homeSeloVoltou => 'Back!';

  @override
  String get rodizioPrateleiraTrocada => 'Shelf swapped.';

  @override
  String rodizioTitulo(Object categoria) {
    return 'Rotation — $categoria';
  }

  @override
  String rodizioExplicacao(Object etiqueta) {
    return 'A few videos on show at a time. The others rest and come back weeks later with the “$etiqueta” tag — like rotating toys.';
  }

  @override
  String get rodizioMostrarPoucos => 'Show a few at a time';

  @override
  String get rodizioQuantosAVista => 'How many on show';

  @override
  String get rodizioTrocarToda => 'Swap every';

  @override
  String rodizioResumoGirando(
    Object aVista,
    Object guardados,
    Object dia,
    Object data,
  ) {
    return '$aVista on the shelf this week · $guardados put away · next swap $dia, $data';
  }

  @override
  String rodizioResumoParado(int n, Object porVez) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n videos allowed — the rotation starts when there are more than $porVez.',
      one:
          '1 video allowed — the rotation starts when there are more than $porVez.',
    );
    return '$_temp0';
  }

  @override
  String get rodizioTrocarAgora => 'Swap now';

  @override
  String get rodizioCategoriaVazia => 'This category has no videos yet.';

  @override
  String get rodizioNaoLiberado => 'not allowed — out of the rotation';

  @override
  String get rodizioAVista => 'on show';

  @override
  String get rodizioVoltouEstaSemana => 'came back this week';

  @override
  String get rodizioNovo => 'new, on show for a few days';

  @override
  String get rodizioGuardadoProximaTroca => 'put away — back at the next swap';

  @override
  String rodizioGuardadoSemanas(Object semanas) {
    return 'put away — back in $semanas weeks';
  }

  @override
  String get rodizioGuardado => 'put away';

  @override
  String get tempoNenhumPerfil =>
      'No profiles yet. Create one in Profiles to set their time.';

  @override
  String get tempoExplicacao =>
      'Time counts while the video is actually playing — pauses and menus don’t count. Two minutes before it ends, a warning shows over the video; when it ends, it stops right away and only comes back with the PIN. The break after a few videos doesn’t lock anything: it just ends the streak and takes the kid back to the home screen.';

  @override
  String get tempoPorDia => 'Per day';

  @override
  String tempoMinutos(Object n) {
    return '$n min';
  }

  @override
  String get tempoHorario => 'Schedule';

  @override
  String get tempoTirarHorario => 'Remove schedule';

  @override
  String get tempoPorHorario => 'Set schedule';

  @override
  String get tempoComeca => 'Starts';

  @override
  String get tempoTermina => 'Ends';

  @override
  String tempoHora(Object hora) {
    return '$hora:00';
  }

  @override
  String tempoAtravessaMeiaNoite(Object inicio, Object fim) {
    return 'This range crosses midnight: it runs from $inicio:00 to $fim:00 the next day.';
  }

  @override
  String get tempoPausaApos => 'Break after';

  @override
  String tempoVideos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n videos',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String tempoAssistiuHoje(Object usados) {
    return 'watched $usados min today';
  }

  @override
  String tempoUsouHoje(Object usados) {
    return 'used $usados min today';
  }

  @override
  String tempoAssistiuDeHoje(Object usados, Object total) {
    return 'watched $usados of $total min today';
  }

  @override
  String tempoUsouDeHoje(Object usados, Object total) {
    return 'used $usados of $total min today';
  }

  @override
  String tempoEmJogos(Object n) {
    return '($n in games)';
  }

  @override
  String tempoExtrasLiberados(Object n) {
    return '+$n min granted';
  }

  @override
  String get historicoNenhumPerfil =>
      'No profiles yet. Create one in Profiles.';

  @override
  String get historicoNadaAssistido =>
      'Nothing watched on this device in the last 7 days.';

  @override
  String get historicoSoNesteAparelho =>
      'Only shows what was watched on this device. History doesn’t go along in the text file.';

  @override
  String get historicoHoje => 'Today';

  @override
  String get historicoOntem => 'Yesterday';

  @override
  String historicoDiaDaSemana(Object dia, Object data) {
    return '$dia, $data';
  }

  @override
  String get historicoMenosDeUmMinuto => 'less than 1 min';

  @override
  String historicoHorasEMinutos(Object h, Object m) {
    return '${h}h ${m}m';
  }

  @override
  String get historicoAteOFim => 'to the end';

  @override
  String get historicoBloqueadoDepois => 'blocked afterwards';

  @override
  String get seletorBotaoPais => 'Parents';

  @override
  String get tutorialPinCriado => 'PIN created!';

  @override
  String get tutorialPinCriadoTexto =>
      'It’s how you get back in here. Without the PIN, nobody gets in.';

  @override
  String get tutorialAreaTrancada =>
      'The parent area is locked by the PIN. Without it, nobody gets in.';

  @override
  String tutorialProcurePais(Object pais) {
    return 'Look for “$pais” on the profile screen';
  }

  @override
  String get tutorialProcurePaisTexto =>
      'It’s next to the kids’ profiles. On the TV, move to it with the arrows and press OK.';

  @override
  String get tutorialDigiteOPinCriado => 'Enter the PIN you just created';

  @override
  String get tutorialDigiteOPin => 'Enter the PIN';

  @override
  String get tutorialPortaVisivel =>
      'The door is visible on purpose, so you can spot it from afar. The PIN is what locks it.';

  @override
  String get tutorialColeOsLinks => 'Inside, paste the video links';

  @override
  String get tutorialColeOsLinksTexto =>
      'You can paste several at once, separated by semicolons ( ; ) or one per line. The app checks on its own whether each video plays and allows it for the kids.';

  @override
  String get tutorialCompartilhe => 'Found a good video on YouTube? Share it';

  @override
  String tutorialCompartilheTexto(Object app) {
    return 'Tap Share and choose $app. The link waits in “Received” and only shows up for the kids when you allow it.';
  }

  @override
  String get tutorialAProvaDeCrianca => 'Make the device kid-proof';

  @override
  String tutorialAProvaDeCriancaTexto(Object app) {
    return 'In the parent area, This device tab: $app becomes the home screen, locks the way out of the app and caps the volume. It’s for the device the kid uses, not yours.';
  }

  @override
  String get tutorialEntendi => 'Got it';

  @override
  String get categoriasDesteVideo => 'Categories for this video';

  @override
  String get categoriasNenhuma =>
      'No categories yet. Create the first one up there.';

  @override
  String get categoriasNova => 'New category';

  @override
  String get categoriasNomeDica => 'Name (e.g. Music)';

  @override
  String get categoriasCriar => 'Create';

  @override
  String get categoriasVazia => 'Empty';

  @override
  String categoriasRodizioPorVez(Object n) {
    return 'rotation of $n at a time';
  }

  @override
  String get categoriasTirar => 'Remove';

  @override
  String get categoriasPorAqui => 'Put here';

  @override
  String get categoriasRodizio => 'Rotation';

  @override
  String get categoriasRemover => 'Delete';

  @override
  String get perfisEscrevaONome => 'Type the kid’s name before creating.';

  @override
  String get perfisNenhum => 'No profiles yet. Create the first one up there.';

  @override
  String get perfisRemoverExplicacao =>
      'Deleting takes the profile off the selection screen. Allowed videos stay valid for the other profiles.';

  @override
  String get perfisNovo => 'New profile';

  @override
  String get perfisNomeDaCrianca => 'Kid’s name';

  @override
  String get perfisCor => 'Color';

  @override
  String get perfisTemCerteza => 'Are you sure?';

  @override
  String get perfisSimRemover => 'Yes, delete';

  @override
  String get seletorPinMaisTempo => 'PIN to grant more time';

  @override
  String get seletorNenhumPerfil => 'No profiles yet';

  @override
  String get seletorQuemVaiAssistir => 'Who’s watching today?';

  @override
  String seletorResponsavel(Object pais) {
    return 'Grown-ups: tap the padlock ($pais) to add videos and create profiles. You’ll create a PIN the first time.';
  }

  @override
  String get bloqueioForaDoDia => 'Today isn’t a watching day';

  @override
  String get bloqueioForaDaJanela => 'It’s not watching time now';

  @override
  String get bloqueioAcabouOTempo => 'Today’s time is up';

  @override
  String bloqueioVoltaNoDia(Object nome) {
    return '$nome can come back on the agreed day.';
  }

  @override
  String bloqueioVoltaNoHorario(Object nome) {
    return '$nome can come back at the agreed time.';
  }

  @override
  String bloqueioJaAssistiuTudo(Object nome) {
    return '$nome has already watched everything for today.';
  }

  @override
  String get bloqueioMaisTempo => 'More time';

  @override
  String get homeJogos => 'Games';

  @override
  String get homeCameraEFotos => 'Camera and photos';

  @override
  String get homeBuscar => 'Search';

  @override
  String get homeTemas => 'Themes';

  @override
  String get homeProcurarDica => 'Search cartoons, songs...';

  @override
  String get homeFecharBusca => 'Close search';

  @override
  String get homeNadaEncontrado =>
      'Nothing found — try searching for something else!';

  @override
  String get homeResultados => 'Results';

  @override
  String get homeContinuarAssistindo => 'Keep watching';

  @override
  String get homeEscolhidosPraVoce => 'Picked for you';

  @override
  String get homeSemVideo => 'No videos here yet.';

  @override
  String get homePecaAdicionar => 'Ask a grown-up to add some!';

  @override
  String get homeFotos => 'Photos';

  @override
  String appsExplicacao(Object fotos, Object jogos, Object app) {
    return 'The checked apps show up on the kid’s home: camera and gallery in “$fotos”, the rest in “$jogos”. They open on top of $app, and the home button brings the kid back. The choice applies only to this device.';
  }

  @override
  String appsTravaLigada(Object app) {
    return 'The lock on $app is on: with it, Android won’t let another app open, and the apps stay hidden from the kid until you turn off the lock in settings.';
  }

  @override
  String get appsNenhumPerfil =>
      'No profiles yet. Create one in Profiles to choose their apps.';

  @override
  String get appsNenhumApp =>
      'Couldn’t find apps on this device besides the ones only parents use, like the Play Store and Android settings.';

  @override
  String appsEm(Object secao) {
    return 'In $secao';
  }

  @override
  String get appsEscondido => 'Hidden';

  @override
  String get temaArcoIris => 'Rainbow';

  @override
  String get temaGatinhos => 'Kittens';

  @override
  String get temaCachorrinhos => 'Puppies';

  @override
  String get temaBosque => 'Woods';

  @override
  String get temaFundoDoMar => 'Under the sea';

  @override
  String get temaEspaco => 'Space';

  @override
  String get temaDinossauros => 'Dinosaurs';

  @override
  String get temaMonsterTrucks => 'Monster trucks';

  @override
  String get temaObras => 'Construction';

  @override
  String get temaTrenzinho => 'Little train';

  @override
  String get temaCorrida => 'Racing';

  @override
  String get temaDoces => 'Candy land';

  @override
  String get temaBale => 'Ballet';

  @override
  String get temaCasaNaArvore => 'Tree house';

  @override
  String get temaAurora => 'Snow';

  @override
  String get temaSavana => 'Savanna';

  @override
  String get temaCidade => 'City';

  @override
  String get temaBorboletas => 'Butterflies';

  @override
  String get temaCampo => 'Countryside';

  @override
  String get temaEstradinha => 'Little road';

  @override
  String get temaAmanhecer => 'Sunrise';

  @override
  String get temaCeuDeBolinhas => 'Polka-dot sky';

  @override
  String get temaJardim => 'Garden';

  @override
  String get temaOficina => 'Workshop';

  @override
  String get temaJanela => 'Night window';

  @override
  String get temaNeon => 'Neon';

  @override
  String get temaOndasRosa => 'Pink waves';

  @override
  String get temaOndasAzuis => 'Blue waves';

  @override
  String get temasPinParaFoto => 'PIN to use a photo';

  @override
  String get temasEscolhaOFundo => 'Pick your background';

  @override
  String get temasMinhaFoto => 'My photo';

  @override
  String get temasFoto => 'Photo';

  @override
  String get temasOutraFoto => 'Another photo';

  @override
  String pinMuitasTentativas(Object segundos) {
    return 'Too many attempts. Wait ${segundos}s.';
  }

  @override
  String get pinIncorreto => 'Wrong PIN.';

  @override
  String get pinEsqueci => 'I forgot the PIN';

  @override
  String todosAppsNaoAbriu(Object app) {
    return 'Android didn’t open $app. It may have been uninstalled.';
  }

  @override
  String todosAppsExplicacao(Object app) {
    return 'Apps open on top of $app and don’t stay in recent apps, so the kid can’t find them later. To go back, use the home button.';
  }

  @override
  String get todosAppsNenhum => 'Couldn’t find other apps on this device.';

  @override
  String get todosAppsNesteAparelho => 'On this device';

  @override
  String playerFaltamMinutos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more minutes',
      one: '1 more minute',
    );
    return '$_temp0';
  }

  @override
  String get playerHoraDeUmaPausa => 'Time for a break';

  @override
  String get pinCrie => 'Create a 4-digit PIN';

  @override
  String get pinConfirme => 'Enter it again to confirm';

  @override
  String pinQuantoE(Object a, Object b) {
    return 'Just to confirm: what is $a + $b?';
  }

  @override
  String get pinNaoFoiEssa => 'That’s not it — try again.';

  @override
  String adicionarA(Object categoria) {
    return 'Add to $categoria';
  }

  @override
  String get adicionarSemCategoria => 'Videos that aren’t in any category yet';

  @override
  String get adicionarDesmarcarTodos => 'Uncheck all';

  @override
  String get adicionarMarcarTodos => 'Check all';

  @override
  String adicionarContagem(Object n) {
    return 'Add ($n)';
  }

  @override
  String get adicionarTodosJaEstao =>
      'All approved videos are already in a category.';

  @override
  String get marcaSlogan => 'Only the videos you chose.';

  @override
  String get pausaPinParaTirar => 'PIN to end the break';

  @override
  String get pausaHora => 'Time for a break!';

  @override
  String get pausaOsPaisPediram => 'Your parents asked for a little break.';

  @override
  String pausaSegureParaTirar(Object pais) {
    return '$pais: hold to end the break with the PIN';
  }

  @override
  String get travaTravando => 'Locking…';

  @override
  String get travaConfirmeNoAndroid => 'Confirm Android’s question';

  @override
  String travaTravadoNo(Object app) {
    return 'Locked in $app!';
  }

  @override
  String get travaParaDestravar => 'To unlock: the same gesture and the PIN';

  @override
  String get travaDestravado => 'Unlocked!';

  @override
  String get travaSenhaDeTela => 'If Android asks, enter the screen lock';

  @override
  String get travaPinParaDestravar => 'PIN to unlock';

  @override
  String get preVooOk => 'Loaded in cue and allows embedding.';

  @override
  String preVooNaoConfirmou(Object segundos) {
    return 'Didn’t confirm within ${segundos}s. It’s usually an age restriction, which doesn’t trigger an error — the player just sits still.';
  }

  @override
  String preVooNaoComecou(Object segundos) {
    return 'Didn’t start playing within ${segundos}s. It’s usually an age restriction or a slow network.';
  }

  @override
  String get preVooErro2 =>
      'Invalid parameter (2): the id doesn’t have 11 valid characters.';

  @override
  String get preVooErro5 =>
      'HTML5 player error (5). Inconclusive — worth a retry.';

  @override
  String get preVooErro100 => 'Video doesn’t exist or is private (100).';

  @override
  String get preVooErro105 => 'Video not found (105).';

  @override
  String get preVooErro101 => 'The owner turned off embedding (101).';

  @override
  String get preVooErro150 =>
      'Embedding refused (150). It may be blocked by the owner or the id doesn’t exist — check the oEmbed result.';

  @override
  String get preVooErro152 => 'The owner turned off embedding (152).';

  @override
  String get preVooErroDesconhecido => 'Unrecognized error code. Inconclusive.';

  @override
  String get aptidaoOk => 'Plays';

  @override
  String get aptidaoSemEmbed => 'YouTube only';

  @override
  String get aptidaoIndisponivel => 'Unavailable';

  @override
  String get aptidaoNaoVerificado => 'Not checked';

  @override
  String get playerPecaAdulto => 'Ask a grown-up to press OK';

  @override
  String get playerIndisponivel => 'This video isn’t available';

  @override
  String get playerASeguir => 'Up next';

  @override
  String get playerSemMaisVideos => 'No more videos here';

  @override
  String playerCortadoEm(Object ponto, Object duracao) {
    return 'cut at $ponto of $duracao — YouTube’s grid was never drawn';
  }

  @override
  String get playerVerDeNovo => 'Watch again';

  @override
  String get playerTocar => 'Play';

  @override
  String resumoPerfis(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n profiles',
      one: '1 profile',
    );
    return '$_temp0';
  }

  @override
  String resumoCategorias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String resumoAprovados(Object n) {
    return '$n approved';
  }

  @override
  String resumoBloqueados(Object n) {
    return '$n blocked';
  }

  @override
  String resumoEsperandoRevisao(Object n) {
    return '$n awaiting review';
  }

  @override
  String resumoFontes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n channels and playlists added',
      one: '1 channel or playlist added',
    );
    return '$_temp0';
  }

  @override
  String resumoRemocoes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n removals — things taken out on the other device, which will disappear here too',
      one: '1 removal — things taken out on the other device, which will disappear here too',
    );
    return '$_temp0';
  }

  @override
  String get resumoSemLimite => 'no time limit';

  @override
  String resumoMinutosPorDia(Object n) {
    return '$n min/day';
  }

  @override
  String resumoDasAs(Object inicio, Object fim) {
    return 'from $inicio:00 to $fim:00';
  }

  @override
  String trocaRecusaLinha(Object linha, Object motivo) {
    return 'line $linha — $motivo';
  }

  @override
  String get trocaTextoGrandeDemais => 'text too large';

  @override
  String get trocaNaoVeioNada => 'nothing came through';

  @override
  String get trocaLinhasDemais => 'too many lines';

  @override
  String trocaParteIncompleta(Object parte) {
    return 'part $parte arrived incomplete or changed. Paste it again, from start to finish.';
  }

  @override
  String get trocaParteDeOutraExportacao =>
      'this part is from another export. Use parts from a single export, or start over.';

  @override
  String get trocaParteNaoCombina =>
      'this part doesn’t match the ones already pasted.';

  @override
  String get trocaAindaFaltamPartes => 'parts are still missing';

  @override
  String trocaRegistrosNaoBatem(Object registros, Object chegaram) {
    return 'the file says it has $registros records and $chegaram arrived. Start pasting again.';
  }

  @override
  String get trocaConjuntoNaoConfere =>
      'the set doesn’t check out. Start pasting again, or export again.';

  @override
  String get trocaArquivoGrandeDemais => 'the file is too large for a catalog';

  @override
  String get trocaArquivoNaoETexto =>
      'the file isn’t text. Was it saved by this app?';

  @override
  String get trocaArquivoNaoAbriu =>
      'couldn’t open the file. Is it still in the folder?';

  @override
  String trocaLinhaApontaPara(String tipo) {
    String _temp0 = intl.Intl.selectLogic(tipo, {
      'video': 'a line points to a video that wasn’t in the file and doesn’t exist here',
      'categoria': 'a line points to a category that wasn’t in the file and doesn’t exist here',
      'fonte': 'a line points to a source that wasn’t in the file and doesn’t exist here',
      'perfil': 'a line points to a profile that wasn’t in the file and doesn’t exist here',
      'other': 'a line points to something that wasn’t in the file and doesn’t exist here',
    });
    return '$_temp0';
  }

  @override
  String get trocaOrigemNaoExiste =>
      'a video came marked with a source that doesn’t exist here; it goes in without the source';

  @override
  String get driveMuitasMudancas =>
      'Too many changes at once on another device. Trying again shortly.';

  @override
  String formatoLinhaLonga(Object n) {
    return 'line too long ($n characters)';
  }

  @override
  String formatoJsonInvalido(Object erro) {
    return 'not valid JSON: $erro';
  }

  @override
  String get formatoEsperavaObjeto => 'expected a JSON object';

  @override
  String get formatoFaltaTipo => 'missing the “t” field saying the line type';

  @override
  String formatoTipoDesconhecido(Object tipo) {
    return 'unknown line type: “$tipo”';
  }

  @override
  String get formatoCabecalhoLongo => 'header too long';

  @override
  String get formatoPrimeiraLinhaNaoEJson =>
      'the first line isn’t JSON. Did the text start in the right place?';

  @override
  String get formatoCabecalhoNaoEObjeto => 'the header isn’t a JSON object';

  @override
  String formatoDesconhecido(Object formato) {
    return 'unknown format: $formato';
  }

  @override
  String formatoCabecalhoSem(Object campo) {
    return 'header without a valid “$campo”';
  }

  @override
  String formatoVersaoMaisNova(Object esquema, Object local) {
    return 'file from a newer version of the app (schema $esquema, this device reads up to $local). Update the app.';
  }

  @override
  String get formatoNumeracaoInvalida => 'invalid part numbering';

  @override
  String get formatoParteSemLote =>
      'part without “lote”: there’s no way to know which export it came from';

  @override
  String formatoParteSem(Object campo) {
    return 'part without “$campo”';
  }

  @override
  String validadorIdDeFonte(Object id, Object tipo) {
    return '“$id” isn’t a valid id for a source of type $tipo';
  }

  @override
  String validadorCampo(Object campo, Object problema) {
    return 'field “$campo”: $problema';
  }

  @override
  String get validadorFaltando => 'missing';

  @override
  String get validadorEsperavaTexto => 'expected text';

  @override
  String get validadorVazio => 'empty';

  @override
  String validadorPassaDe(Object max) {
    return 'longer than $max characters';
  }

  @override
  String validadorNaoParece(Object oQueEra, Object valor) {
    return 'doesn’t look like $oQueEra: “$valor”';
  }

  @override
  String get validadorIdDeVideo => 'a YouTube video id';

  @override
  String get validadorIdDeCanal => 'a channel id';

  @override
  String get validadorUmTema => 'a theme';

  @override
  String get validadorNomeDeFoto => 'a photo name';

  @override
  String get validadorEsperavaInteiro => 'expected a whole number';

  @override
  String validadorForaDaFaixa(Object min, Object max) {
    return 'out of the range $min…$max';
  }

  @override
  String get validadorEsperavaBooleano => 'expected true or false';

  @override
  String validadorValorDesconhecido(Object valor) {
    return 'unknown value “$valor”';
  }

  @override
  String get validadorEsperavaData => 'expected a date as text';

  @override
  String validadorDataIlegivel(Object valor) {
    return 'unreadable date “$valor”';
  }

  @override
  String validadorDataVelha(Object valor) {
    return 'date too old ($valor)';
  }

  @override
  String validadorDataNoFuturo(Object valor) {
    return 'date in the future ($valor)';
  }

  @override
  String get validadorNaoEUrlDoYoutube => 'not a YouTube https address';

  @override
  String get validadorEsperavaDias => 'expected a list of days';

  @override
  String validadorDiaInvalido(Object dia) {
    return 'invalid day “$dia” (0 = Sunday, 6 = Saturday)';
  }

  @override
  String get validadorDiasVazio => 'empty list of days';

  @override
  String get ingestaoSemConexao => 'Couldn’t reach YouTube right now.';

  @override
  String get ingestaoExistePublico =>
      'Exists and is public. The pre-check still has to confirm embedding.';

  @override
  String get ingestaoSemTitulo => 'Untitled';

  @override
  String get ingestaoRespostaIlegivel =>
      'YouTube answered with something that couldn’t be read.';

  @override
  String get ingestaoEmbedDesativado =>
      'The owner turned off embedding for this video.';

  @override
  String get ingestaoPrivadoOuApagado => 'Private or deleted video.';

  @override
  String ingestaoInconclusivo(Object status) {
    return 'YouTube answered $status. Inconclusive — worth trying again later.';
  }

  @override
  String get ingestaoNaoEraFeed =>
      'The response wasn’t a feed. The channel or playlist may no longer exist.';

  @override
  String get ingestaoNaoEraFeedDoYoutube =>
      'The response wasn’t a YouTube feed.';

  @override
  String get ingestaoFeedVazio =>
      'The feed came back empty — a channel with no public videos, or a playlist with no items.';

  @override
  String get ingestaoEhFonte =>
      'It’s a channel or playlist. Add it as a source.';

  @override
  String get ingestaoVideoEPlaylist =>
      'This link has a video and a playlist. Which one?';

  @override
  String ingestaoTituloProvisorio(Object id) {
    return 'Video $id';
  }

  @override
  String get ingestaoAoVivo =>
      'Added, but it’s a live stream — the length changes and the content wasn’t reviewed before going on air.';

  @override
  String get linkVazio => 'Empty link.';

  @override
  String get linkNaoParece => 'Doesn’t look like a link.';

  @override
  String linkHostDeFora(Object host) {
    return '$host isn’t a YouTube address.';
  }

  @override
  String get linkSemVideo => 'Link without a video.';

  @override
  String get linkSemNada => 'Link without a video, playlist or channel.';

  @override
  String get linkVideoSemId => 'Video link without the id.';

  @override
  String get linkSemId => 'Link without the id.';

  @override
  String get linkPlaylistSemId => 'Playlist link without the id.';

  @override
  String get linkSemCanal => 'Link without the channel.';

  @override
  String linkIdDeCanalInvalido(Object id) {
    return '“$id” isn’t a channel id.';
  }

  @override
  String get linkNaoReconhecido => 'Didn’t recognize this YouTube address.';

  @override
  String linkIdDeVideoInvalido(Object id) {
    return '“$id” isn’t a video id.';
  }

  @override
  String linkListaRecusada(String tipo) {
    String _temp0 = intl.Intl.selectLogic(tipo, {
      'WL': 'the “Watch later” list, which changes on its own',
      'LL': 'the liked videos list, which changes on its own',
      'FL': 'the favorites list, which changes on its own',
      'other': 'a mix generated automatically by YouTube',
    });
    return 'Can’t use $_temp0.';
  }

  @override
  String get recebidoAoVivo => 'Live stream';

  @override
  String get recebidoVideo => 'Video';

  @override
  String recebidoPlaylist(Object secao) {
    return 'Whole playlist — new videos arrive in “$secao”';
  }

  @override
  String recebidoCanal(Object secao) {
    return 'Whole channel — new videos arrive in “$secao”';
  }

  @override
  String get controleAparelhoSemNome => 'Device';

  @override
  String historicoHoras(Object h) {
    return '${h}h';
  }

  @override
  String get paisAbaEsteAparelho => 'This device';

  @override
  String get paisAbaEsteAparelhoDescricao =>
      'What keeps this device safe in the kid’s hands';

  @override
  String get paisListaParaAprovar => 'To approve';

  @override
  String get paisListaCanais => 'Channels';

  @override
  String get paisListaPlaylists => 'Playlists';

  @override
  String get paisNadaNesteAparelho => 'Nothing to protect on this device.';

  @override
  String get paisNadaParaAprovar =>
      'Nothing waiting for you. What you share from YouTube and what arrives from channels shows up here.';

  @override
  String get paisPlaylistsVazio =>
      'Paste a playlist link in the box up there to follow it. New videos arrive in “To approve”.';

  @override
  String paisAprovarTodos(Object n) {
    return 'Approve all ($n)';
  }

  @override
  String paisAprovadosContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n videos allowed.',
      one: '1 video allowed.',
    );
    return '$_temp0';
  }

  @override
  String paisNaoTocamContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n can’t play outside YouTube and went to “Can’t play”.',
      one: '1 can’t play outside YouTube and went to “Can’t play”.',
    );
    return '$_temp0';
  }

  @override
  String get controlePorPertoCurto =>
      'Pause the tablets or change their volume from here, without getting up. They need to be nearby: on the same Wi-Fi or on this phone’s hotspot.';

  @override
  String get controleForaDeAlcance => 'Out of reach';

  @override
  String get controleLiberarTablet => 'Unpause';

  @override
  String get controleMais => 'More';

  @override
  String get controleMenos => 'Less';

  @override
  String get controleOutroTablet =>
      'Another tablet in the family? Pair it too.';

  @override
  String get criancasAdicionar => 'Add a kid';

  @override
  String get criancasApps => 'Apps';

  @override
  String get criancasGerenciar => 'Add or remove kids';

  @override
  String get criancasHistoricoDaCrianca => 'What they watched';

  @override
  String get criancasNenhumaTitulo => 'No kids yet';

  @override
  String get criancasNenhuma =>
      'Create a profile for each kid: each one gets their own screen, time and history.';

  @override
  String criancasAppsLiberados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n allowed',
      one: '1 allowed',
      zero: 'None allowed',
    );
    return '$_temp0';
  }

  @override
  String criancasTempoHoje(Object minutos, Object limite) {
    return '$minutos of $limite min today';
  }

  @override
  String criancasTempoSemLimite(Object minutos) {
    return 'No limit · $minutos min today';
  }

  @override
  String get protecaoBeneficioApps => 'Only the apps you allow will open';

  @override
  String get protecaoBeneficioLoja =>
      'Play Store and settings only with your PIN';

  @override
  String protecaoBeneficioInicio(Object app) {
    return 'The home button always goes back to $app';
  }

  @override
  String get protecaoBeneficioTempo =>
      'Time in games counts toward the daily limit';

  @override
  String get protecaoEscondida => 'Hidden';

  @override
  String get protecaoVisivel => 'Visible';

  @override
  String get protecaoSoParaVoce => 'Just for you';

  @override
  String protecaoHeroiTitulo(Object app) {
    return 'Turn this device into a $app';
  }

  @override
  String protecaoHeroiTituloLigada(Object app) {
    return 'This device is a $app';
  }

  @override
  String protecaoHeroiTexto(Object app) {
    return 'With $app as the home screen, your kid only finds the world you built for them. Leaving it takes you.';
  }

  @override
  String protecaoHeroiTextoLigada(Object app) {
    return 'Your kid only finds what you allowed, and $app comes back on its own if they try to leave.';
  }

  @override
  String get sincEmDia => 'Up to date';

  @override
  String get sincSincronizar => 'Sync';
}

/// The translations for English, as used in the United States (`en_US`).
class TextosEnUs extends TextosEn {
  TextosEnUs() : super('en_US');

  @override
  String driveQuandoOutroDia(Object dia, Object mes, Object hora) {
    return 'on $mes/$dia at $hora';
  }

  @override
  String comumDiaEMes(Object dia, Object mes) {
    return '$mes/$dia';
  }
}
