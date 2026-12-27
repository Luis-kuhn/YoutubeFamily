// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'textos.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class TextosEs extends Textos {
  TextosEs([String locale = 'es']) : super(locale);

  @override
  String get comumSair => 'Salir';

  @override
  String get comumPronto => 'Listo';

  @override
  String get comumDesligado => 'Desactivado';

  @override
  String get paisTitulo => 'Área de padres';

  @override
  String get paisAbaVideos => 'Videos';

  @override
  String get paisAbaCriancas => 'Niños';

  @override
  String get paisAbaControle => 'Control';

  @override
  String get paisAbaSincronizar => 'Sincronizar';

  @override
  String get paisAbaAjustes => 'Ajustes';

  @override
  String get paisAbaVideosDescricao => 'Lo que los niños pueden ver';

  @override
  String get paisAbaCriancasDescricao =>
      'El historial, el tiempo de pantalla y las apps de cada niño';

  @override
  String get paisAbaControleDescricao =>
      'Las tablets de la familia, desde tu celular';

  @override
  String get paisAbaSincronizarDescricao =>
      'El mismo catálogo en todos los dispositivos de la familia';

  @override
  String get paisAbaAjustesDescricao =>
      'El idioma de la app, el PIN y el paso a paso';

  @override
  String get paisAndroidNaoAbriuLoja => 'Android no abrió Play Store.';

  @override
  String get paisAndroidNaoAbriuAjustes => 'Android no abrió los ajustes.';

  @override
  String get paisLendoLinks => 'Leyendo los enlaces…';

  @override
  String paisLendoLinksContagem(Object lidos) {
    return 'Leyendo los enlaces… ($lidos)';
  }

  @override
  String get paisSeguindoFonte => 'Siguiendo canal o playlist…';

  @override
  String paisLinksAdicionados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n enlaces añadidos.',
      one: '1 enlace añadido.',
    );
    return '$_temp0';
  }

  @override
  String paisLinksRecusados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n no funcionaron.',
      one: '1 no funcionó.',
    );
    return '$_temp0';
  }

  @override
  String paisFontesSeguidas(int seguidos, int novos) {
    String _temp0 = intl.Intl.pluralLogic(
      seguidos,
      locale: localeName,
      other: '$seguidos canales o playlists seguidos',
      one: '1 canal o playlist seguido',
    );
    String _temp1 = intl.Intl.pluralLogic(
      novos,
      locale: localeName,
      other: '$novos videos te esperan en “Nuevos de los canales”.',
      one: '1 video te espera en “Nuevos de los canales”.',
      zero: 'ningún video te espera en “Nuevos de los canales”.',
    );
    return '$_temp0 — $_temp1';
  }

  @override
  String paisLiberadosSozinhosContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n videos de canales de confianza se aprobaron automáticamente.',
      one: '1 video de un canal de confianza se aprobó automáticamente.',
    );
    return '$_temp0';
  }

  @override
  String paisCanaisNaoEncontrados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'No se encontraron $n canales.',
      one: 'No se encontró 1 canal.',
    );
    return '$_temp0';
  }

  @override
  String get paisProcurandoNoCanal => 'Buscando videos nuevos en el canal…';

  @override
  String paisProcurandoNosCanais(Object atual, Object total) {
    return 'Buscando videos nuevos en los canales ($atual de $total)…';
  }

  @override
  String get paisYoutubeFalhouCanais =>
      'No se pudo conectar con YouTube ahora — los canales lo intentarán de nuevo la próxima vez que abras esta pantalla.';

  @override
  String get paisChegaramVideosNovos =>
      'Llegaron videos nuevos de los canales.';

  @override
  String paisVerificandoContagem(Object atual, Object total) {
    return 'Verificando $atual de $total…';
  }

  @override
  String paisVerificandoVideo(Object titulo) {
    return 'Verificando “$titulo”…';
  }

  @override
  String get paisVideoSemEmbed =>
      'Este video no se puede reproducir fuera de YouTube — quedó en “No se pueden reproducir”.';

  @override
  String get paisNaoConfirmouTente =>
      'No se pudo confirmar ahora (red o límite de YouTube). Intenta aprobarlo de nuevo en un rato.';

  @override
  String get paisEsteCanal => 'este canal';

  @override
  String paisConfiancaLigada(Object nome) {
    return 'Lo que llegue de “$nome” irá directo a los niños, después de la prueba técnica. Verás esos videos en “Aprobados”, marcados como “Aprobado automáticamente”.';
  }

  @override
  String paisConfiancaDesligada(Object nome) {
    return 'Lo que llegue de “$nome” volverá a esperarte en “Nuevos de los canales”.';
  }

  @override
  String get paisNadaCopiado =>
      'No hay nada copiado. Copia el enlace en YouTube y toca Pegar.';

  @override
  String get paisNovosDosCanais => 'Nuevos de los canales';

  @override
  String get paisNovosDosCanaisExplicacao =>
      'Llegaron de los canales que sigues. Nada aparece para los niños hasta que lo apruebes.';

  @override
  String get paisLiberar => 'Aprobar';

  @override
  String get paisBloquear => 'Bloquear';

  @override
  String get paisAindaVerificando => 'Todavía verificando';

  @override
  String get paisAindaVerificandoExplicacao =>
      'No se pudo confirmar ahora (red o límite de YouTube). No es un rechazo — puedes intentarlo de nuevo.';

  @override
  String get paisVerificarDeNovo => 'Verificar de nuevo';

  @override
  String get paisLiberados => 'Aprobados';

  @override
  String get paisLiberadosVazio =>
      'Nada aprobado todavía — pega un enlace ahí arriba.';

  @override
  String get paisLiberadosExplicacao =>
      'Es lo que ven los niños. En “Categorías” eliges en qué estante de su pantalla aparece cada video.';

  @override
  String get paisSeloLiberadoSozinho => 'Aprobado automáticamente';

  @override
  String get paisCategorias => 'Categorías';

  @override
  String get paisNaoFoiPossivel => 'No se pueden reproducir';

  @override
  String get paisNaoFoiPossivelExplicacao =>
      'Estos videos no se reproducen fuera de YouTube, por decisión de quien los publicó. No aparecen para los niños.';

  @override
  String get paisCanaisVazio =>
      'Pega el enlace de un canal en la caja de arriba para seguirlo. Los videos nuevos llegan a “Por aprobar”.';

  @override
  String get paisCanaisExplicacao =>
      'Los videos nuevos llegan a “Nuevos de los canales” cada vez que abres esta pantalla — o directo a los niños, si tocas “Aprobar automáticamente”. YouTube solo muestra los 15 más recientes de cada uno — para un video antiguo, pega su enlace.';

  @override
  String get paisPlayStore => 'Play Store';

  @override
  String get paisPlayStoreDetalhe => 'Descargar apps nuevas';

  @override
  String get paisAjustesDoAndroid => 'Ajustes de Android';

  @override
  String get paisAjustesDoAndroidDetalhe => 'Wi-Fi, cuentas, sistema';

  @override
  String get paisTodosOsApps => 'Todas las apps';

  @override
  String get paisTodosOsAppsDetalhe => 'Las que el niño no ve';

  @override
  String get paisNadaParaControlar => 'Nada que controlar en este dispositivo.';

  @override
  String get paisAppsNovos => 'Apps nuevas';

  @override
  String get paisAppsNovosExplicacao =>
      'Instaladas en este dispositivo desde tu última visita. El niño solo ve las que apruebes para él.';

  @override
  String get paisDeixarEscondido => 'Mantener oculta';

  @override
  String paisLiberadoPara(Object nome) {
    return 'Aprobada para $nome';
  }

  @override
  String paisLiberarPara(Object nome) {
    return 'Aprobar para $nome';
  }

  @override
  String get paisRecebidos => 'Recibidos';

  @override
  String get paisRecebidosExplicacao =>
      'Los enviaste con Compartir. Nada aparece para los niños hasta que lo apruebes.';

  @override
  String get paisSeguir => 'Seguir';

  @override
  String get paisDescartar => 'Descartar';

  @override
  String get paisAdicionarVideos => 'Añadir videos';

  @override
  String get paisColeLinksTv =>
      'Pega enlaces de YouTube — video, canal o playlist. Pueden ser varios a la vez, separados por ; o uno por línea.';

  @override
  String paisColeLinks(Object app) {
    return 'Pega enlaces de YouTube — video, canal o playlist, varios a la vez. O, en la app de YouTube, toca Compartir y elige $app.';
  }

  @override
  String get paisAdicionar => 'Añadir';

  @override
  String get paisColar => 'Pegar';

  @override
  String get paisPlaylist => 'Playlist';

  @override
  String get paisCanal => 'Canal';

  @override
  String get paisFonteLiberaSozinho => 'Aprueba solo lo que llega';

  @override
  String get paisFonteVoceRevisa => 'Tú revisas lo que llega';

  @override
  String get paisRevisarAntes => 'Revisar antes';

  @override
  String get paisLiberarSozinho => 'Aprobar automáticamente';

  @override
  String get paisPararDeSeguir => 'Dejar de seguir';

  @override
  String get paisAindaNaoProcurado => 'aún sin buscar';

  @override
  String get paisProcuradoAgora => 'buscado ahora';

  @override
  String paisProcuradoHaMinutos(Object n) {
    return 'buscado hace $n min';
  }

  @override
  String paisProcuradoHaHoras(Object n) {
    return 'buscado hace $n h';
  }

  @override
  String paisProcuradoHaDias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'buscado hace $n días',
      one: 'buscado hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String get criancasPerfis => 'Perfiles';

  @override
  String get criancasTempoDeTela => 'Tiempo de pantalla';

  @override
  String get criancasTempoDeTelaDetalhe => 'Límite, horario y pausas';

  @override
  String get criancasHistorico => 'Historial';

  @override
  String get criancasHistoricoDetalhe => 'Lo que vieron';

  @override
  String get criancasGaleria => 'Galería en los temas';

  @override
  String get criancasGaleriaLiberada => 'Permitida';

  @override
  String get criancasGaleriaBloqueada => 'Bloqueada';

  @override
  String get criancasGaleriaLiberadaTexto =>
      'En la pantalla de temas, el niño elige una foto de la galería de este dispositivo como fondo, sin pedir el PIN.';

  @override
  String get criancasGaleriaBloqueadaTexto =>
      'En la pantalla de temas, usar una foto de la galería pide tu PIN. Permítela para que el niño elija solo.';

  @override
  String get criancasBloquearGaleria => 'Bloquear la galería';

  @override
  String get criancasLiberarGaleria => 'Permitir la galería';

  @override
  String get sincDriveEmDia => 'Google Drive está al día.';

  @override
  String get sincDriveNaoSincronizou =>
      'Google Drive no se sincronizó ahora: mira su tarjeta, aquí abajo.';

  @override
  String get sincPareieNaAbaControle =>
      'Para que las tablets lo reciban al instante, vincúlalas en la pestaña Control.';

  @override
  String get sincAtualizarAparelhos => 'Actualizar los dispositivos';

  @override
  String get sincAtualizarAparelhosTexto =>
      'Envía ahora lo que cambiaste aquí y pide a las tablets cercanas que lo busquen al instante. Sin esto, lo buscan solas en unos minutos.';

  @override
  String get sincAtualizando => 'Actualizando…';

  @override
  String get sincAtualizarAgora => 'Actualizar ahora';

  @override
  String get sincGoogleDrive => 'Google Drive';

  @override
  String get sincIndisponivelAqui => 'No disponible aquí';

  @override
  String get sincSemServicosDoGoogle =>
      'Este dispositivo no tiene los servicios de Google (la Fire TV, por ejemplo). Para traer el catálogo, usa el archivo de texto.';

  @override
  String get sincArquivoDeTexto => 'Archivo de texto (.txt)';

  @override
  String get sincArquivoDeTextoTexto =>
      'A mano, sin Google: el catálogo se convierte en un texto para copiar, guardar o enviar por WhatsApp, y el otro dispositivo lo revisa antes de guardarlo. Sirve para la TV. El PIN no va incluido.';

  @override
  String get sincEnviar => 'Enviar';

  @override
  String get sincReceber => 'Recibir';

  @override
  String get senhaTrocada => 'PIN cambiado. Usa el nuevo la próxima vez.';

  @override
  String get senhaContinua => 'El PIN sigue siendo el mismo.';

  @override
  String get ajustesLingua => 'Idioma';

  @override
  String get ajustesLinguaTexto =>
      'Toda la app cambia al instante, aquí y en las pantallas del niño. Solo en este dispositivo.';

  @override
  String get senhaDosPais => 'PIN de los padres';

  @override
  String get senhaDosPaisTexto =>
      'Es el que bloquea esta área y da más tiempo de pantalla. Si alguien te vio escribirlo, cámbialo.';

  @override
  String get senhaTrocar => 'Cambiar el PIN';

  @override
  String get senhaComoFunciona => 'Cómo funciona';

  @override
  String get senhaComoFuncionaTexto =>
      'Dónde está la puerta de los padres, cómo añadir videos y cómo enviar un video de YouTube directo aquí.';

  @override
  String get senhaVerPassoAPasso => 'Ver el paso a paso';

  @override
  String senhaSobreOApp(Object app) {
    return 'Solo los videos que elegiste. El catálogo queda en este dispositivo y, si activas la sincronización, en tu propio Google Drive: no hay cuenta de $app, ni servidor, ni anuncios. $app es una app independiente, sin vínculo con YouTube ni con Google.';
  }

  @override
  String controleNaoAchou(Object app) {
    return 'No encontré la tablet. Tiene que estar cerca, con $app abierto y en el mismo Wi-Fi (o en el punto de acceso de este celular).';
  }

  @override
  String get controleSemResposta =>
      'La tablet no respondió. Acércate e inténtalo de nuevo.';

  @override
  String get controleDesconhecido =>
      'La tablet ya no reconoce este celular. Vincúlalos de nuevo.';

  @override
  String get controleRecusado =>
      'La tablet rechazó la solicitud. Si sigue pasando, vincúlalos de nuevo.';

  @override
  String controleAvisoNaoAchou(Object nome, Object app) {
    return 'No encontré “$nome” cerca (tiene que tener $app abierto).';
  }

  @override
  String controleAvisoNaoRespondeu(Object nome) {
    return '“$nome” no respondió.';
  }

  @override
  String controleAvisoAtualizando(Object nome) {
    return '“$nome” se está actualizando.';
  }

  @override
  String controleAvisoSemDrive(Object nome) {
    return '“$nome” no está conectado a Google Drive: actívalo en la pestaña Sincronizar de su área de padres.';
  }

  @override
  String controleAvisoVersaoVelha(Object nome, Object app) {
    return '“$nome” necesita la nueva versión de $app.';
  }

  @override
  String get controleNenhumTablet =>
      'Ninguna todavía. Vincula la tablet del niño una vez y el botón de pausa aparece aquí.';

  @override
  String get controleParearTablet => 'Vincular una tablet';

  @override
  String get controleQuemControla => 'Quién controla este dispositivo';

  @override
  String get controleCelularPode =>
      'Puede pausar este dispositivo y cambiar su volumen máximo.';

  @override
  String get controleEsquecer => 'Olvidar';

  @override
  String get controleNinguem =>
      'Nadie. Hazlo en la tablet del niño, con tu celular al lado.';

  @override
  String get controleDeixarCelularControlar =>
      'Dejar que un celular controle este dispositivo';

  @override
  String get controleProcurandoTablet => 'Buscando la tablet…';

  @override
  String get controleSemNoticias => 'Sin novedades.';

  @override
  String get controlePausado => 'En pausa';

  @override
  String get controleLiberado => 'Sin pausa';

  @override
  String get controleVolumeSemLimite => 'volumen sin límite';

  @override
  String controleVolumeAte(Object volume) {
    return 'volumen hasta $volume%';
  }

  @override
  String get controleProcurar => 'Buscar';

  @override
  String get controlePausar => 'Pausar';

  @override
  String get controleSemLimite => 'Sin límite';

  @override
  String get controleLimitar => 'Limitar';

  @override
  String get controleTirarLimite => 'Quitar el límite';

  @override
  String get controleAtualizarVideos => 'Actualizar videos';

  @override
  String get controlePareamentoNaoConfirmado =>
      'La vinculación no se confirmó en la tablet.';

  @override
  String get controleConfiraNumero =>
      'Comprueba que la tablet muestre este mismo número y toca “Los números coinciden” en la tablet.';

  @override
  String get controleNumeroOutro =>
      'Si el número es otro, toca “No coinciden” en la tablet: alguien podría estar en medio de la conversación.';

  @override
  String get controleNoTabletAbra =>
      'En la tablet del niño, abre el área de padres → Control → “Dejar que un celular controle este dispositivo”. Aparecerá aquí.';

  @override
  String get controleProcurando => 'Buscando…';

  @override
  String get controleNenhumEsperando => 'Ninguna tablet esperando cerca.';

  @override
  String get controleProcurarDeNovo => 'Buscar de nuevo';

  @override
  String get controleDeixarCelular => 'Dejar que un celular controle';

  @override
  String get controleObedece =>
      '¡Listo! Este dispositivo ahora obedece al celular vinculado.';

  @override
  String get controleNenhumPareou => 'Ningún celular se vinculó a tiempo.';

  @override
  String get controleEsperarDeNovo => 'Esperar de nuevo';

  @override
  String get controleNoCelularAbra =>
      'En tu celular, abre el área de padres → Control → “Vincular una tablet” y elige este dispositivo. Los dos tienen que estar cerca, en el mismo Wi-Fi o con este dispositivo en el punto de acceso del celular.';

  @override
  String get controleEsperandoCelular => 'Esperando el celular…';

  @override
  String controleQuerControlar(Object nome) {
    return '“$nome” quiere controlar este dispositivo. ¿El número de abajo es el mismo que aparece en el celular?';
  }

  @override
  String get controleNumerosBatem => 'Los números coinciden';

  @override
  String get controleNaoBatem => 'No coinciden';

  @override
  String get protecaoVoltouTelaInicial =>
      'El dispositivo volvió a la pantalla de inicio de antes.';

  @override
  String protecaoTelaInicialRecusada(Object app) {
    return 'La pantalla de inicio sigue siendo la de antes. Para usar $app, toca de nuevo y confirma la pregunta de Android.';
  }

  @override
  String protecaoTelaInicialAjustes(Object app) {
    return 'Elige $app en la lista de pantallas de inicio de Android y vuelve aquí.';
  }

  @override
  String protecaoTelaInicialTravado(Object app) {
    return 'Con $app fijado en la pantalla, Android no deja cambiar la pantalla de inicio. Desactiva el bloqueo antes.';
  }

  @override
  String get protecaoTelaInicialIndisponivel =>
      'Este dispositivo no permitió cambiar la pantalla de inicio.';

  @override
  String get protecaoTravarAgora => 'Bloquear ahora';

  @override
  String get protecaoSemSenhaDeTela =>
      'Atención: este dispositivo no tiene bloqueo de pantalla, así que cualquiera puede soltar el bloqueo manteniendo pulsados Atrás y Recientes (o deslizando desde abajo y manteniendo). Crea un bloqueo de pantalla en los ajustes de Android.';

  @override
  String get protecaoPedeSenhaParaSoltar =>
      'Para soltarlo, Android pide el bloqueo de pantalla del dispositivo — incluso al desactivar el bloqueo aquí.';

  @override
  String get protecaoFaltaUmPasso =>
      'Falta un paso: en los ajustes de Android, busca “Fijar aplicaciones” y activa la opción de pedir el PIN para dejar de fijar. Sin ella, mantener pulsados Atrás y Recientes suelta el bloqueo sin contraseña.';

  @override
  String get protecaoConfiraFixacao =>
      'Revisa en los ajustes de Android, en “Fijar aplicaciones”, que la opción de pedir el PIN para dejar de fijar esté activada. Es la que impide que el niño lo suelte solo.';

  @override
  String get protecaoLigada => 'Activada';

  @override
  String get protecaoDesligada => 'Desactivada';

  @override
  String get protecaoPararDeUsar => 'Dejar de usar';

  @override
  String get protecaoUsarComoTelaInicial => 'Usar como pantalla de inicio';

  @override
  String protecaoAppsBarrados(Object app) {
    return 'Las apps que no permitiste quedan bloqueadas: si el niño llega a una —Play Store abierta por un anuncio, los ajustes de Android desde el panel de notificaciones—, $app vuelve al instante. Play Store solo se abre desde el área de padres.';
  }

  @override
  String protecaoFaltaAcessoAoUso(Object app) {
    return 'Falta un paso para bloquear las apps que no permitiste, como Play Store abierta por un anuncio: $app necesita ver qué app está en pantalla. Toca Permitir y activa $app en la lista que se abre.';
  }

  @override
  String get protecaoPermitir => 'Permitir';

  @override
  String get protecaoFaltaPermitir => 'Falta permitir';

  @override
  String get protecaoAntesDeLigar =>
      'En el dispositivo del niño, no en el tuyo. Antes de activarlo: desactiva el asistente de voz en los ajustes de Android, que abre apps por voz, y exige contraseña para las compras en Play Store.';

  @override
  String get protecaoOuvidos => 'Oídos protegidos';

  @override
  String protecaoAte(Object limite) {
    return 'Hasta $limite%';
  }

  @override
  String get protecaoVolumeSemLimiteTexto =>
      'Elige hasta dónde llega el volumen en los videos. Los botones de volumen se detienen ahí, por más que el niño los pulse, y el límite queda guardado en este dispositivo.';

  @override
  String get protecaoVolumeComLimiteTexto =>
      'En los videos, los botones de volumen se detienen en el límite marcado, por más que el niño los pulse. Toca una barra para cambiarlo.';

  @override
  String get protecaoLimitarVolume => 'Limitar el volumen';

  @override
  String protecaoSemSair(Object app) {
    return 'Sin salir de $app';
  }

  @override
  String get protecaoTravadoAgora => 'Bloqueado ahora';

  @override
  String get protecaoSoltoAgora => 'Suelto ahora';

  @override
  String protecaoTravaDesligadaTexto(Object app) {
    return 'El niño no sale de la app solo: los botones de inicio y de apps recientes dejan de funcionar. Cada vez que $app se abre, Android pregunta si puede fijar la pantalla, y un adulto lo confirma.';
  }

  @override
  String protecaoTravaTravadaTexto(Object app) {
    return 'El niño no sale de la app solo. Cada vez que $app se abre, Android pregunta si puede fijar la pantalla: confírmalo antes de entregar el dispositivo.';
  }

  @override
  String get protecaoTravaSoltaTexto =>
      'El bloqueo está activado, pero la app está suelta ahora. Pedirá fijarse la próxima vez que se abra.';

  @override
  String get protecaoDesligarTrava => 'Desactivar el bloqueo';

  @override
  String get protecaoLigarTrava => 'Activar el bloqueo';

  @override
  String get protecaoTravaRapida => 'Bloqueo rápido';

  @override
  String protecaoTravaRapidaLigadaTexto(Object app) {
    return 'En la pantalla “¿Quién va a ver hoy?”, mantén pulsado el candado de Padres 1 segundo: se llena un anillo alrededor y $app se bloquea al instante. Ya bloqueado, el mismo gesto pide el PIN y desbloquea.';
  }

  @override
  String protecaoTravaRapidaDesligadaTexto(Object app) {
    return 'Bloquea $app sin abrir los ajustes: mantén pulsado el candado de Padres 1 segundo. Para desbloquear, el mismo gesto y el PIN.';
  }

  @override
  String get protecaoDesligarAtalho => 'Desactivar el atajo';

  @override
  String get protecaoLigarAtalho => 'Activar el atajo';

  @override
  String protecaoMesmaTrava(Object app) {
    return 'Es el mismo bloqueo de “Sin salir de $app”. Android todavía pregunta si puede fijar la pantalla: confírmalo antes de entregar el dispositivo.';
  }

  @override
  String get protecaoAppsDaCrianca => 'Apps del niño';

  @override
  String get protecaoBarra => 'Barra de Android';

  @override
  String get protecaoBarraEscondidaTexto =>
      'La barra de Android queda oculta en toda la app. Desliza desde el borde de la pantalla para que aparezca un momento.';

  @override
  String get protecaoBarraVisivelTexto =>
      'La barra de Android aparece arriba y abajo, menos durante los videos.';

  @override
  String get protecaoMostrarBarra => 'Mostrar la barra de Android';

  @override
  String get protecaoEsconderBarra => 'Ocultar la barra de Android';

  @override
  String protecaoLimiteDoVolume(Object limite) {
    return 'Límite de volumen: $limite%';
  }

  @override
  String get protecaoFoneDeOuvido =>
      'Con auriculares, vale un límite más bajo.';

  @override
  String get comumCancelar => 'Cancelar';

  @override
  String comumListaDe2(Object a, Object b) {
    return '$a y $b';
  }

  @override
  String comumListaDe3(Object a, Object b, Object c) {
    return '$a, $b y $c';
  }

  @override
  String get protecaoNomeTelaInicial => 'pantalla de inicio';

  @override
  String get protecaoNomeTrava => 'bloqueo';

  @override
  String get protecaoNomeVolume => 'volumen';

  @override
  String get protecaoTudoLigado => 'Todo activado';

  @override
  String protecaoLigadasDe(Object ligadas, Object total) {
    return '$ligadas de $total activadas';
  }

  @override
  String get protecaoSubtituloNenhuma => 'Para el dispositivo que usa el niño';

  @override
  String get protecaoSubtituloTodas => 'Todo activado en este dispositivo';

  @override
  String protecaoSubtituloAlgumas(Object ligadas, Object total) {
    return '$ligadas de $total protecciones activadas';
  }

  @override
  String get trocaCopiado =>
      'Copiado. Pégalo en el área de padres del otro dispositivo.';

  @override
  String trocaParteCopiada(Object parte) {
    return 'Parte $parte copiada. Pégala allí antes de venir por la siguiente.';
  }

  @override
  String trocaNaoSalvou(Object erro) {
    return 'No se pudo guardar el archivo ($erro). Copiar y pegar sigue funcionando.';
  }

  @override
  String trocaSalvo(Object arquivo, Object caminho) {
    return 'Guardado: $arquivo. En el otro dispositivo, abre Recibir y elige el archivo. Desde la computadora: adb pull $caminho';
  }

  @override
  String trocaParteRecebida(Object parte, Object total, Object faltando) {
    return 'Parte $parte de $total recibida. Falta pegar: $faltando.';
  }

  @override
  String trocaParteRecebidaRepetida(
    Object parte,
    Object total,
    Object faltando,
  ) {
    return 'Parte $parte de $total recibida (esa ya había llegado). Falta pegar: $faltando.';
  }

  @override
  String trocaArquivoEhParte(Object arquivo, Object parte, Object total) {
    return '$arquivo es solo la parte $parte de $total — las partes son para pegar en la TV. Usa el archivo que genera “Guardar archivo”, que viene completo.';
  }

  @override
  String get trocaArquivoDescartado => 'Archivo descartado. No se guardó nada.';

  @override
  String get trocaColagemDescartada =>
      'Texto pegado descartado. No se guardó nada.';

  @override
  String get trocaNadaMudou =>
      'Nada cambió: este dispositivo ya estaba al día con ese archivo.';

  @override
  String trocaItensEntraram(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Listo. $n elementos entraron en el catálogo de este dispositivo.',
      one: 'Listo. 1 elemento entró en el catálogo de este dispositivo.',
    );
    return '$_temp0';
  }

  @override
  String get trocaEnviarParaOutro => 'Enviar a otro dispositivo';

  @override
  String get trocaVaiNesteTexto => 'Va en este texto';

  @override
  String get trocaCopieECole =>
      'Copia el texto y pégalo en el área de padres del otro dispositivo.';

  @override
  String trocaCatalogoGrande(Object n) {
    return 'El catálogo es grande, así que salió en $n partes. Copia y pega UNA a la vez — el otro dispositivo te va diciendo lo que falta.';
  }

  @override
  String get trocaCopiarTexto => 'Copiar el texto';

  @override
  String trocaCopiarParte(Object parte, Object total) {
    return 'Copiar la parte $parte de $total';
  }

  @override
  String get trocaProximaParte => 'Siguiente parte';

  @override
  String get trocaSalvarArquivo => 'Guardar archivo';

  @override
  String get trocaReceberDeOutro => 'Recibir de otro dispositivo';

  @override
  String get trocaColeAqui =>
      'Pega aquí el texto que generó el otro dispositivo. En la TV, abre el campo y escanea el QR con el celular: puedes pegarlo desde ahí.';

  @override
  String get trocaColarCatalogo => 'Pegar el catálogo';

  @override
  String get trocaConferir => 'Revisar';

  @override
  String get trocaImportar => 'Importar';

  @override
  String get trocaIstoVaiEntrar => 'Esto es lo que entrará en este dispositivo';

  @override
  String trocaLinhasDeFora(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n líneas quedaron fuera:',
      one: '1 línea quedó fuera:',
    );
    return '$_temp0';
  }

  @override
  String trocaEMais(Object n) {
    return 'y $n más…';
  }

  @override
  String get trocaOuAbraArquivo => 'O abre un archivo de este dispositivo';

  @override
  String trocaNenhumArquivo(Object pasta) {
    return 'Ningún archivo todavía. Desde la computadora: adb push burrow-AAAA-MM-DD.txt $pasta/';
  }

  @override
  String trocaBytes(Object n) {
    return '$n bytes';
  }

  @override
  String get trocaArquivoDeTexto => 'Archivo de texto';

  @override
  String get trocaNadaAinda => 'Nada todavía.';

  @override
  String get comumAgoraNao => 'Ahora no';

  @override
  String get driveNadaMudou =>
      'Nada cambió: este dispositivo sigue sin sincronizar.';

  @override
  String get driveDesconectado =>
      'Desconectado. El catálogo de este dispositivo y el de Drive siguen como estaban; los otros dispositivos siguen sincronizando.';

  @override
  String driveExplicacao(Object app) {
    return 'Se sincroniza solo: lo que apruebas en tu celular aparece en la tablet del niño en pocos minutos. Queda en una carpeta oculta de tu Google Drive que solo $app abre. El PIN no va incluido.';
  }

  @override
  String get driveConectando => 'Conectando…';

  @override
  String get driveConectar => 'Conectar con Google';

  @override
  String get drivePrecisaDeVoce => 'Te necesita';

  @override
  String get driveLigado => 'Activado';

  @override
  String get driveComProblema => 'Con problemas';

  @override
  String get driveConectarDeNovo => 'Conectar de nuevo';

  @override
  String get driveDesconectar => 'Desconectar';

  @override
  String get driveConecteOsOutros =>
      'Conecta los otros dispositivos con la misma cuenta. La Fire TV no tiene los servicios de Google: para ella, usa el archivo de texto, aquí abajo.';

  @override
  String get driveJaTemCatalogo => 'Ya hay un catálogo en Drive';

  @override
  String driveJuntarPergunta(Object email, Object app) {
    return 'La cuenta $email ya guarda un catálogo de $app. ¿Unirlo con el de este dispositivo? Lo que solo existe aquí sube a Drive, lo que solo existe allí llega aquí, y no se borra nada.';
  }

  @override
  String driveJuntarPerguntaGravado(Object email, Object app, Object quando) {
    return 'La cuenta $email ya guarda un catálogo de $app, guardado $quando. ¿Unirlo con el de este dispositivo? Lo que solo existe aquí sube a Drive, lo que solo existe allí llega aquí, y no se borra nada.';
  }

  @override
  String get driveJuntar => 'Unir';

  @override
  String driveConectadoComo(Object email) {
    return 'Conectado como $email.';
  }

  @override
  String get driveSincronizando => 'Sincronizando…';

  @override
  String driveEmDia(Object quando) {
    return 'Al día $quando.';
  }

  @override
  String driveSemInternet(Object app) {
    return 'Sin internet ahora; $app lo intenta de nuevo solo.';
  }

  @override
  String get driveReconectar =>
      'Google pidió conectar de nuevo. Hasta entonces, este dispositivo no recibe ni envía cambios.';

  @override
  String driveContaDiferente(Object email) {
    return 'Google respondió con otra cuenta, no con $email. Conecta de nuevo eligiendo esa cuenta.';
  }

  @override
  String get driveCheio =>
      'Tu Google Drive no tiene espacio. Libera espacio y toca “Actualizar ahora”.';

  @override
  String driveLimite(Object app) {
    return 'Google pidió una pausa; $app lo intenta de nuevo en unos minutos.';
  }

  @override
  String driveAtualizarApp(Object app) {
    return 'Otro dispositivo usa una versión más nueva de $app. Actualiza la app en este dispositivo para seguir sincronizando.';
  }

  @override
  String driveFalha(Object app) {
    return 'No se pudo sincronizar ahora. $app lo intenta de nuevo en unos minutos.';
  }

  @override
  String driveFalhaDetalhe(Object detalhe, Object app) {
    return 'No se pudo sincronizar ahora ($detalhe). $app lo intenta de nuevo en unos minutos.';
  }

  @override
  String driveRecusouApp(Object app) {
    return 'Google rechazó esta app (falta la configuración de $app en Google Cloud). No se envió nada.';
  }

  @override
  String get driveConexaoNaoTerminou =>
      'La conexión con Google no terminó y no se envió nada. Toca “Conectar con Google” para intentarlo de nuevo.';

  @override
  String get driveSemInternetTente =>
      'Sin internet ahora. Conecta el dispositivo e inténtalo de nuevo.';

  @override
  String driveCatalogoMaisNovo(Object app) {
    return 'El catálogo de tu Drive viene de una versión más nueva de $app. Actualiza la app e inténtalo de nuevo.';
  }

  @override
  String get driveCheioTente =>
      'Tu Google Drive no tiene espacio. Libera espacio e inténtalo de nuevo.';

  @override
  String get driveNaoDeuParaFalar =>
      'No se pudo conectar con Google Drive ahora. Inténtalo de nuevo.';

  @override
  String driveQuandoHoje(Object hora) {
    return 'a las $hora';
  }

  @override
  String driveQuandoOutroDia(Object dia, Object mes, Object hora) {
    return 'el $dia/$mes a las $hora';
  }

  @override
  String get comumVoltar => 'Volver';

  @override
  String comumDiaEMes(Object dia, Object mes) {
    return '$dia/$mes';
  }

  @override
  String get diaDomingo => 'domingo';

  @override
  String get diaSegunda => 'lunes';

  @override
  String get diaTerca => 'martes';

  @override
  String get diaQuarta => 'miércoles';

  @override
  String get diaQuinta => 'jueves';

  @override
  String get diaSexta => 'viernes';

  @override
  String get diaSabado => 'sábado';

  @override
  String get diaSiglaDomingo => 'dom';

  @override
  String get diaSiglaSegunda => 'lun';

  @override
  String get diaSiglaTerca => 'mar';

  @override
  String get diaSiglaQuarta => 'mié';

  @override
  String get diaSiglaQuinta => 'jue';

  @override
  String get diaSiglaSexta => 'vie';

  @override
  String get diaSiglaSabado => 'sáb';

  @override
  String get homeSeloVoltou => '¡Volvió!';

  @override
  String get rodizioPrateleiraTrocada => 'Estante renovado.';

  @override
  String rodizioTitulo(Object categoria) {
    return 'Rotación — $categoria';
  }

  @override
  String rodizioExplicacao(Object etiqueta) {
    return 'Pocos videos a la vista cada vez. Los demás descansan y vuelven semanas después, con la etiqueta “$etiqueta” — como la rotación de juguetes.';
  }

  @override
  String get rodizioMostrarPoucos => 'Mostrar pocos a la vez';

  @override
  String get rodizioQuantosAVista => 'Cuántos a la vista';

  @override
  String get rodizioTrocarToda => 'Renovar cada';

  @override
  String rodizioResumoGirando(
    Object aVista,
    Object guardados,
    Object dia,
    Object data,
  ) {
    return '$aVista en el estante esta semana · $guardados guardados · próximo cambio $dia, $data';
  }

  @override
  String rodizioResumoParado(int n, Object porVez) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Hay $n videos aprobados — la rotación empieza cuando haya más de $porVez.',
      one:
          'Hay 1 video aprobado — la rotación empieza cuando haya más de $porVez.',
    );
    return '$_temp0';
  }

  @override
  String get rodizioTrocarAgora => 'Renovar ahora';

  @override
  String get rodizioCategoriaVazia => 'Esta categoría todavía no tiene videos.';

  @override
  String get rodizioNaoLiberado => 'no aprobado — fuera de la rotación';

  @override
  String get rodizioAVista => 'a la vista';

  @override
  String get rodizioVoltouEstaSemana => 'volvió esta semana';

  @override
  String get rodizioNovo => 'nuevo, a la vista por unos días';

  @override
  String get rodizioGuardadoProximaTroca =>
      'guardado — vuelve en el próximo cambio';

  @override
  String rodizioGuardadoSemanas(Object semanas) {
    return 'guardado — vuelve en $semanas semanas';
  }

  @override
  String get rodizioGuardado => 'guardado';

  @override
  String get tempoNenhumPerfil =>
      'Ningún perfil todavía. Crea uno en Perfiles para poder acordar su tiempo.';

  @override
  String get tempoExplicacao =>
      'El tiempo cuenta mientras el video se reproduce de verdad — las pausas y el menú no cuentan. Dos minutos antes de terminar aparece un aviso sobre el video; cuando termina, se detiene al instante y solo vuelve con el PIN. La pausa después de algunos videos no bloquea nada: solo termina la secuencia y devuelve al niño a la pantalla de inicio.';

  @override
  String get tempoPorDia => 'Por día';

  @override
  String tempoMinutos(Object n) {
    return '$n min';
  }

  @override
  String get tempoHorario => 'Horario';

  @override
  String get tempoTirarHorario => 'Quitar horario';

  @override
  String get tempoPorHorario => 'Poner horario';

  @override
  String get tempoComeca => 'Empieza';

  @override
  String get tempoTermina => 'Termina';

  @override
  String tempoHora(Object hora) {
    return '$hora:00';
  }

  @override
  String tempoAtravessaMeiaNoite(Object inicio, Object fim) {
    return 'Esta franja cruza la medianoche: vale desde las $inicio:00 hasta las $fim:00 del día siguiente.';
  }

  @override
  String get tempoPausaApos => 'Pausa después de';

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
    return 'vio $usados min hoy';
  }

  @override
  String tempoUsouHoje(Object usados) {
    return 'usó $usados min hoy';
  }

  @override
  String tempoAssistiuDeHoje(Object usados, Object total) {
    return 'vio $usados de $total min hoy';
  }

  @override
  String tempoUsouDeHoje(Object usados, Object total) {
    return 'usó $usados de $total min hoy';
  }

  @override
  String tempoEmJogos(Object n) {
    return '($n en juegos)';
  }

  @override
  String tempoExtrasLiberados(Object n) {
    return '+$n min concedidos';
  }

  @override
  String get historicoNenhumPerfil =>
      'Ningún perfil todavía. Crea uno en Perfiles.';

  @override
  String get historicoNadaAssistido =>
      'Nada visto en este dispositivo en los últimos 7 días.';

  @override
  String get historicoSoNesteAparelho =>
      'Solo muestra lo que se vio en este dispositivo. El historial no va en el archivo de texto.';

  @override
  String get historicoHoje => 'Hoy';

  @override
  String get historicoOntem => 'Ayer';

  @override
  String historicoDiaDaSemana(Object dia, Object data) {
    return '$dia, $data';
  }

  @override
  String get historicoMenosDeUmMinuto => 'menos de 1 min';

  @override
  String historicoHorasEMinutos(Object h, Object m) {
    return '$h h $m min';
  }

  @override
  String get historicoAteOFim => 'hasta el final';

  @override
  String get historicoBloqueadoDepois => 'bloqueado después';

  @override
  String get seletorBotaoPais => 'Padres';

  @override
  String get tutorialPinCriado => '¡PIN creado!';

  @override
  String get tutorialPinCriadoTexto =>
      'Con él vuelves aquí. Sin el PIN, nadie entra.';

  @override
  String get tutorialAreaTrancada =>
      'El área de padres está bloqueada con el PIN. Sin él, nadie entra.';

  @override
  String tutorialProcurePais(Object pais) {
    return 'Busca “$pais” en la pantalla de elegir perfil';
  }

  @override
  String get tutorialProcurePaisTexto =>
      'Está al lado de los perfiles de los niños. En la TV, llega hasta él con las flechas y pulsa OK.';

  @override
  String get tutorialDigiteOPinCriado => 'Escribe el PIN que acabas de crear';

  @override
  String get tutorialDigiteOPin => 'Escribe el PIN';

  @override
  String get tutorialPortaVisivel =>
      'La puerta es visible a propósito, para que la encuentres de lejos. Lo que la cierra es el PIN.';

  @override
  String get tutorialColeOsLinks => 'Dentro, pega los enlaces de los videos';

  @override
  String get tutorialColeOsLinksTexto =>
      'Puedes pegar varios a la vez, separados por punto y coma ( ; ) o uno por línea. La app comprueba sola si cada video se reproduce y lo aprueba para los niños.';

  @override
  String get tutorialCompartilhe =>
      '¿Encontraste un buen video en YouTube? Compártelo';

  @override
  String tutorialCompartilheTexto(Object app) {
    return 'Toca Compartir y elige $app. El enlace espera en “Recibidos” y solo aparece para los niños cuando lo apruebes.';
  }

  @override
  String get tutorialAProvaDeCrianca => 'Deja el dispositivo a prueba de niños';

  @override
  String tutorialAProvaDeCriancaTexto(Object app) {
    return 'En el área de padres, pestaña Este dispositivo: $app se convierte en la pantalla de inicio, bloquea la salida de la app y limita el volumen. Es para el dispositivo que usa el niño, no para el tuyo.';
  }

  @override
  String get tutorialEntendi => 'Entendido';

  @override
  String get categoriasDesteVideo => 'Categorías de este video';

  @override
  String get categoriasNenhuma =>
      'Ninguna categoría todavía. Crea la primera ahí arriba.';

  @override
  String get categoriasNova => 'Nueva categoría';

  @override
  String get categoriasNomeDica => 'Nombre (ej.: Música)';

  @override
  String get categoriasCriar => 'Crear';

  @override
  String get categoriasVazia => 'Vacía';

  @override
  String categoriasRodizioPorVez(Object n) {
    return 'rotación de $n a la vez';
  }

  @override
  String get categoriasTirar => 'Quitar';

  @override
  String get categoriasPorAqui => 'Poner aquí';

  @override
  String get categoriasRodizio => 'Rotación';

  @override
  String get categoriasRemover => 'Eliminar';

  @override
  String get perfisEscrevaONome => 'Escribe el nombre del niño antes de crear.';

  @override
  String get perfisNenhum =>
      'Ningún perfil todavía. Crea el primero ahí arriba.';

  @override
  String get perfisRemoverExplicacao =>
      'Eliminar quita el perfil de la pantalla de selección. Los videos aprobados siguen valiendo para los otros perfiles.';

  @override
  String get perfisNovo => 'Nuevo perfil';

  @override
  String get perfisNomeDaCrianca => 'Nombre del niño';

  @override
  String get perfisCor => 'Color';

  @override
  String get perfisTemCerteza => '¿Seguro?';

  @override
  String get perfisSimRemover => 'Sí, eliminar';

  @override
  String get seletorPinMaisTempo => 'PIN para dar más tiempo';

  @override
  String get seletorNenhumPerfil => 'Ningún perfil todavía';

  @override
  String get seletorQuemVaiAssistir => '¿Quién va a ver hoy?';

  @override
  String seletorResponsavel(Object pais) {
    return 'Adultos: toquen el candado ($pais) para añadir videos y crear los perfiles. La primera vez crearán un PIN.';
  }

  @override
  String get bloqueioForaDoDia => 'Hoy no es día de ver';

  @override
  String get bloqueioForaDaJanela => 'Ahora no es hora de ver';

  @override
  String get bloqueioAcabouOTempo => 'Se acabó el tiempo de hoy';

  @override
  String bloqueioVoltaNoDia(Object nome) {
    return '$nome puede volver el día acordado.';
  }

  @override
  String bloqueioVoltaNoHorario(Object nome) {
    return '$nome puede volver a la hora acordada.';
  }

  @override
  String bloqueioJaAssistiuTudo(Object nome) {
    return '$nome ya vio todo lo que podía hoy.';
  }

  @override
  String get bloqueioMaisTempo => 'Más tiempo';

  @override
  String get homeJogos => 'Juegos';

  @override
  String get homeCameraEFotos => 'Cámara y fotos';

  @override
  String get homeBuscar => 'Buscar';

  @override
  String get homeTemas => 'Temas';

  @override
  String get homeProcurarDica => 'Buscar dibujos, canciones...';

  @override
  String get homeFecharBusca => 'Cerrar la búsqueda';

  @override
  String get homeNadaEncontrado =>
      'No encontramos nada — ¡prueba a buscar otra cosa!';

  @override
  String get homeResultados => 'Resultados';

  @override
  String get homeContinuarAssistindo => 'Seguir viendo';

  @override
  String get homeEscolhidosPraVoce => 'Elegidos para ti';

  @override
  String get homeSemVideo => 'Todavía no hay videos aquí.';

  @override
  String get homePecaAdicionar => '¡Pídele a un adulto que añada algunos!';

  @override
  String get homeFotos => 'Fotos';

  @override
  String appsExplicacao(Object fotos, Object jogos, Object app) {
    return 'Las apps marcadas aparecen en la pantalla del niño: la cámara y la galería en “$fotos”, el resto en “$jogos”. Se abren encima de $app, y el botón de inicio trae al niño de vuelta. La elección vale solo para este dispositivo.';
  }

  @override
  String appsTravaLigada(Object app) {
    return 'El bloqueo de $app está activado: con él, Android no deja abrir otra app, y las apps quedan ocultas para el niño hasta que desactives el bloqueo en los ajustes.';
  }

  @override
  String get appsNenhumPerfil =>
      'Ningún perfil todavía. Crea uno en Perfiles para elegir sus apps.';

  @override
  String get appsNenhumApp =>
      'No encontré apps en este dispositivo además de las que solo usan los padres, como Play Store y los ajustes de Android.';

  @override
  String appsEm(Object secao) {
    return 'En $secao';
  }

  @override
  String get appsEscondido => 'Oculta';

  @override
  String get temaArcoIris => 'Arcoíris';

  @override
  String get temaGatinhos => 'Gatitos';

  @override
  String get temaCachorrinhos => 'Perritos';

  @override
  String get temaBosque => 'Bosque';

  @override
  String get temaFundoDoMar => 'Fondo del mar';

  @override
  String get temaEspaco => 'Espacio';

  @override
  String get temaDinossauros => 'Dinosaurios';

  @override
  String get temaMonsterTrucks => 'Monster trucks';

  @override
  String get temaObras => 'Obras';

  @override
  String get temaTrenzinho => 'Trencito';

  @override
  String get temaCorrida => 'Carreras';

  @override
  String get temaDoces => 'Tierra de dulces';

  @override
  String get temaBale => 'Ballet';

  @override
  String get temaCasaNaArvore => 'Casa del árbol';

  @override
  String get temaAurora => 'Nieve';

  @override
  String get temaSavana => 'Sabana';

  @override
  String get temaCidade => 'Ciudad';

  @override
  String get temaBorboletas => 'Mariposas';

  @override
  String get temaCampo => 'Campo';

  @override
  String get temaEstradinha => 'Caminito';

  @override
  String get temaAmanhecer => 'Amanecer';

  @override
  String get temaCeuDeBolinhas => 'Cielo de lunares';

  @override
  String get temaJardim => 'Jardín';

  @override
  String get temaOficina => 'Taller';

  @override
  String get temaJanela => 'Noche en la ventana';

  @override
  String get temaNeon => 'Neón';

  @override
  String get temaOndasRosa => 'Olas rosas';

  @override
  String get temaOndasAzuis => 'Olas azules';

  @override
  String get temasPinParaFoto => 'PIN para usar una foto';

  @override
  String get temasEscolhaOFundo => 'Elige tu fondo';

  @override
  String get temasMinhaFoto => 'Mi foto';

  @override
  String get temasFoto => 'Foto';

  @override
  String get temasOutraFoto => 'Otra foto';

  @override
  String pinMuitasTentativas(Object segundos) {
    return 'Demasiados intentos. Espera $segundos s.';
  }

  @override
  String get pinIncorreto => 'PIN incorrecto.';

  @override
  String get pinEsqueci => 'Olvidé el PIN';

  @override
  String todosAppsNaoAbriu(Object app) {
    return 'Android no abrió $app. Puede que se haya desinstalado.';
  }

  @override
  String todosAppsExplicacao(Object app) {
    return 'Las apps se abren encima de $app y no quedan en las apps recientes, para que el niño no las encuentre después. Para volver, usa el botón de inicio.';
  }

  @override
  String get todosAppsNenhum => 'No encontré otras apps en este dispositivo.';

  @override
  String get todosAppsNesteAparelho => 'En este dispositivo';

  @override
  String playerFaltamMinutos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Quedan $n minutitos',
      one: 'Queda 1 minutito',
    );
    return '$_temp0';
  }

  @override
  String get playerHoraDeUmaPausa => 'Hora de una pausa';

  @override
  String get pinCrie => 'Crea un PIN de 4 dígitos';

  @override
  String get pinConfirme => 'Escríbelo de nuevo para confirmar';

  @override
  String pinQuantoE(Object a, Object b) {
    return 'Solo para confirmar: ¿cuánto es $a + $b?';
  }

  @override
  String get pinNaoFoiEssa => 'No es eso — inténtalo de nuevo.';

  @override
  String adicionarA(Object categoria) {
    return 'Añadir a $categoria';
  }

  @override
  String get adicionarSemCategoria =>
      'Videos que todavía no están en ninguna categoría';

  @override
  String get adicionarDesmarcarTodos => 'Desmarcar todos';

  @override
  String get adicionarMarcarTodos => 'Marcar todos';

  @override
  String adicionarContagem(Object n) {
    return 'Añadir ($n)';
  }

  @override
  String get adicionarTodosJaEstao =>
      'Todos los videos aprobados ya están en alguna categoría.';

  @override
  String get marcaSlogan => 'Solo los videos que tú elegiste.';

  @override
  String get pausaPinParaTirar => 'PIN para quitar la pausa';

  @override
  String get pausaHora => '¡Hora de una pausa!';

  @override
  String get pausaOsPaisPediram => 'Tus padres pidieron una pausita.';

  @override
  String pausaSegureParaTirar(Object pais) {
    return '$pais: mantén pulsado para quitar la pausa con el PIN';
  }

  @override
  String get travaTravando => 'Bloqueando…';

  @override
  String get travaConfirmeNoAndroid => 'Confirma la pregunta de Android';

  @override
  String travaTravadoNo(Object app) {
    return '¡Bloqueado en $app!';
  }

  @override
  String get travaParaDestravar => 'Para desbloquear: el mismo gesto y el PIN';

  @override
  String get travaDestravado => '¡Desbloqueado!';

  @override
  String get travaSenhaDeTela =>
      'Si Android lo pide, escribe el bloqueo de pantalla';

  @override
  String get travaPinParaDestravar => 'PIN para desbloquear';

  @override
  String get preVooOk => 'Se cargó en cue y acepta inserción.';

  @override
  String preVooNaoConfirmou(Object segundos) {
    return 'No se confirmó en $segundos s. Suele ser restricción de edad, que no dispara error — el reproductor simplemente se queda quieto.';
  }

  @override
  String preVooNaoComecou(Object segundos) {
    return 'No empezó a reproducirse en $segundos s. Suele ser restricción de edad o red lenta.';
  }

  @override
  String get preVooErro2 =>
      'Parámetro inválido (2): el id no tiene 11 caracteres válidos.';

  @override
  String get preVooErro5 =>
      'Error del reproductor HTML5 (5). No concluyente — vale la pena reintentar.';

  @override
  String get preVooErro100 => 'Video inexistente o privado (100).';

  @override
  String get preVooErro105 => 'Video no encontrado (105).';

  @override
  String get preVooErro101 => 'El dueño desactivó la inserción (101).';

  @override
  String get preVooErro150 =>
      'Inserción rechazada (150). Puede ser un bloqueo del dueño o un id inexistente — revisa el resultado de oEmbed.';

  @override
  String get preVooErro152 => 'El dueño desactivó la inserción (152).';

  @override
  String get preVooErroDesconhecido =>
      'Código de error no reconocido. No concluyente.';

  @override
  String get aptidaoOk => 'Se reproduce';

  @override
  String get aptidaoSemEmbed => 'Solo en YouTube';

  @override
  String get aptidaoIndisponivel => 'No disponible';

  @override
  String get aptidaoNaoVerificado => 'Sin verificar';

  @override
  String get playerPecaAdulto => 'Pídele a un adulto que pulse OK';

  @override
  String get playerIndisponivel => 'Este video no está disponible';

  @override
  String get playerASeguir => 'A continuación';

  @override
  String get playerSemMaisVideos => 'No hay más videos por aquí';

  @override
  String playerCortadoEm(Object ponto, Object duracao) {
    return 'cortado en $ponto de $duracao — la cuadrícula de YouTube nunca se dibujó';
  }

  @override
  String get playerVerDeNovo => 'Ver de nuevo';

  @override
  String get playerTocar => 'Reproducir';

  @override
  String resumoPerfis(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n perfiles',
      one: '1 perfil',
    );
    return '$_temp0';
  }

  @override
  String resumoCategorias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n categorías',
      one: '1 categoría',
    );
    return '$_temp0';
  }

  @override
  String resumoAprovados(Object n) {
    return '$n aprobados';
  }

  @override
  String resumoBloqueados(Object n) {
    return '$n bloqueados';
  }

  @override
  String resumoEsperandoRevisao(Object n) {
    return '$n esperando revisión';
  }

  @override
  String resumoFontes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n canales y playlists registrados',
      one: '1 canal o playlist registrado',
    );
    return '$_temp0';
  }

  @override
  String resumoRemocoes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n eliminaciones — cosas quitadas en el otro dispositivo, que también desaparecerán aquí',
      one: '1 eliminación — cosas quitadas en el otro dispositivo, que también desaparecerán aquí',
    );
    return '$_temp0';
  }

  @override
  String get resumoSemLimite => 'sin límite de tiempo';

  @override
  String resumoMinutosPorDia(Object n) {
    return '$n min/día';
  }

  @override
  String resumoDasAs(Object inicio, Object fim) {
    return 'de $inicio:00 a $fim:00';
  }

  @override
  String trocaRecusaLinha(Object linha, Object motivo) {
    return 'línea $linha — $motivo';
  }

  @override
  String get trocaTextoGrandeDemais => 'texto demasiado grande';

  @override
  String get trocaNaoVeioNada => 'no llegó nada';

  @override
  String get trocaLinhasDemais => 'demasiadas líneas';

  @override
  String trocaParteIncompleta(Object parte) {
    return 'la parte $parte llegó incompleta o alterada. Pégala de nuevo, de principio a fin.';
  }

  @override
  String get trocaParteDeOutraExportacao =>
      'esta parte es de otra exportación. Usa las partes de una sola exportación, o empieza de nuevo.';

  @override
  String get trocaParteNaoCombina =>
      'esta parte no coincide con las que ya se pegaron.';

  @override
  String get trocaAindaFaltamPartes => 'todavía faltan partes';

  @override
  String trocaRegistrosNaoBatem(Object registros, Object chegaram) {
    return 'el archivo dice tener $registros registros y llegaron $chegaram. Vuelve a empezar el pegado.';
  }

  @override
  String get trocaConjuntoNaoConfere =>
      'el conjunto no cuadra. Vuelve a empezar el pegado, o exporta de nuevo.';

  @override
  String get trocaArquivoGrandeDemais =>
      'el archivo es demasiado grande para un catálogo';

  @override
  String get trocaArquivoNaoETexto =>
      'el archivo no es texto. ¿Lo guardó esta app?';

  @override
  String get trocaArquivoNaoAbriu =>
      'no se pudo abrir el archivo. ¿Sigue en la carpeta?';

  @override
  String trocaLinhaApontaPara(String tipo) {
    String _temp0 = intl.Intl.selectLogic(tipo, {
      'video': 'una línea apunta a un video que no vino en el archivo ni existe aquí',
      'categoria': 'una línea apunta a una categoría que no vino en el archivo ni existe aquí',
      'fonte': 'una línea apunta a una fuente que no vino en el archivo ni existe aquí',
      'perfil': 'una línea apunta a un perfil que no vino en el archivo ni existe aquí',
      'other':
          'una línea apunta a algo que no vino en el archivo ni existe aquí',
    });
    return '$_temp0';
  }

  @override
  String get trocaOrigemNaoExiste =>
      'un video vino marcado con un origen que no existe aquí; entra sin el origen';

  @override
  String get driveMuitasMudancas =>
      'Demasiados cambios a la vez en otro dispositivo. Se intentará de nuevo en un momento.';

  @override
  String formatoLinhaLonga(Object n) {
    return 'línea demasiado larga ($n caracteres)';
  }

  @override
  String formatoJsonInvalido(Object erro) {
    return 'no es JSON válido: $erro';
  }

  @override
  String get formatoEsperavaObjeto => 'se esperaba un objeto JSON';

  @override
  String get formatoFaltaTipo => 'falta el campo “t” que dice el tipo de línea';

  @override
  String formatoTipoDesconhecido(Object tipo) {
    return 'tipo de línea desconocido: “$tipo”';
  }

  @override
  String get formatoCabecalhoLongo => 'encabezado demasiado largo';

  @override
  String get formatoPrimeiraLinhaNaoEJson =>
      'la primera línea no es JSON. ¿El texto empezó en el lugar correcto?';

  @override
  String get formatoCabecalhoNaoEObjeto => 'el encabezado no es un objeto JSON';

  @override
  String formatoDesconhecido(Object formato) {
    return 'formato desconocido: $formato';
  }

  @override
  String formatoCabecalhoSem(Object campo) {
    return 'encabezado sin “$campo” válido';
  }

  @override
  String formatoVersaoMaisNova(Object esquema, Object local) {
    return 'archivo de una versión más nueva de la app (esquema $esquema, este dispositivo lee hasta $local). Actualiza la app.';
  }

  @override
  String get formatoNumeracaoInvalida => 'numeración de partes inválida';

  @override
  String get formatoParteSemLote =>
      'parte sin “lote”: no se puede saber de qué exportación vino';

  @override
  String formatoParteSem(Object campo) {
    return 'parte sin “$campo”';
  }

  @override
  String validadorIdDeFonte(Object id, Object tipo) {
    return '“$id” no es un id válido para una fuente del tipo $tipo';
  }

  @override
  String validadorCampo(Object campo, Object problema) {
    return 'campo “$campo”: $problema';
  }

  @override
  String get validadorFaltando => 'falta';

  @override
  String get validadorEsperavaTexto => 'se esperaba texto';

  @override
  String get validadorVazio => 'vacío';

  @override
  String validadorPassaDe(Object max) {
    return 'supera los $max caracteres';
  }

  @override
  String validadorNaoParece(Object oQueEra, Object valor) {
    return 'no parece $oQueEra: “$valor”';
  }

  @override
  String get validadorIdDeVideo => 'un id de video de YouTube';

  @override
  String get validadorIdDeCanal => 'un id de canal';

  @override
  String get validadorUmTema => 'un tema';

  @override
  String get validadorNomeDeFoto => 'el nombre de una foto';

  @override
  String get validadorEsperavaInteiro => 'se esperaba un número entero';

  @override
  String validadorForaDaFaixa(Object min, Object max) {
    return 'fuera del rango $min…$max';
  }

  @override
  String get validadorEsperavaBooleano => 'se esperaba true o false';

  @override
  String validadorValorDesconhecido(Object valor) {
    return 'valor desconocido “$valor”';
  }

  @override
  String get validadorEsperavaData => 'se esperaba una fecha en texto';

  @override
  String validadorDataIlegivel(Object valor) {
    return 'fecha ilegible “$valor”';
  }

  @override
  String validadorDataVelha(Object valor) {
    return 'fecha demasiado antigua ($valor)';
  }

  @override
  String validadorDataNoFuturo(Object valor) {
    return 'fecha en el futuro ($valor)';
  }

  @override
  String get validadorNaoEUrlDoYoutube =>
      'no es una dirección https de YouTube';

  @override
  String get validadorEsperavaDias => 'se esperaba una lista de días';

  @override
  String validadorDiaInvalido(Object dia) {
    return 'día inválido “$dia” (0 = domingo, 6 = sábado)';
  }

  @override
  String get validadorDiasVazio => 'lista de días vacía';

  @override
  String get ingestaoSemConexao => 'No se pudo conectar con YouTube ahora.';

  @override
  String get ingestaoExistePublico =>
      'Existe y es público. Falta que la verificación previa confirme la inserción.';

  @override
  String get ingestaoSemTitulo => 'Sin título';

  @override
  String get ingestaoRespostaIlegivel =>
      'YouTube respondió algo que no se pudo leer.';

  @override
  String get ingestaoEmbedDesativado =>
      'El dueño desactivó la inserción de este video.';

  @override
  String get ingestaoPrivadoOuApagado => 'Video privado o eliminado.';

  @override
  String ingestaoInconclusivo(Object status) {
    return 'YouTube respondió $status. No concluyente — vale la pena intentarlo de nuevo más tarde.';
  }

  @override
  String get ingestaoNaoEraFeed =>
      'La respuesta no era un feed. Puede que el canal o la playlist ya no exista.';

  @override
  String get ingestaoNaoEraFeedDoYoutube =>
      'La respuesta no era un feed de YouTube.';

  @override
  String get ingestaoFeedVazio =>
      'El feed llegó vacío — canal sin videos públicos, o playlist sin elementos.';

  @override
  String get ingestaoEhFonte =>
      'Es un canal o playlist. Regístralo como fuente.';

  @override
  String get ingestaoVideoEPlaylist =>
      'Este enlace tiene video y playlist. ¿Cuál de los dos?';

  @override
  String ingestaoTituloProvisorio(Object id) {
    return 'Video $id';
  }

  @override
  String get ingestaoAoVivo =>
      'Añadido, pero es una transmisión en vivo — la duración cambia y el contenido no se revisó antes de salir al aire.';

  @override
  String get linkVazio => 'Enlace vacío.';

  @override
  String get linkNaoParece => 'No parece un enlace.';

  @override
  String linkHostDeFora(Object host) {
    return '$host no es una dirección de YouTube.';
  }

  @override
  String get linkSemVideo => 'Enlace sin video.';

  @override
  String get linkSemNada => 'Enlace sin video, playlist ni canal.';

  @override
  String get linkVideoSemId => 'Enlace de video sin el id.';

  @override
  String get linkSemId => 'Enlace sin el id.';

  @override
  String get linkPlaylistSemId => 'Enlace de playlist sin el id.';

  @override
  String get linkSemCanal => 'Enlace sin el canal.';

  @override
  String linkIdDeCanalInvalido(Object id) {
    return '“$id” no es un id de canal.';
  }

  @override
  String get linkNaoReconhecido => 'No reconocí esta dirección de YouTube.';

  @override
  String linkIdDeVideoInvalido(Object id) {
    return '“$id” no es un id de video.';
  }

  @override
  String linkListaRecusada(String tipo) {
    String _temp0 = intl.Intl.selectLogic(tipo, {
      'WL': 'la lista “Ver más tarde”, que cambia sola',
      'LL': 'la lista de videos que te gustan, que cambia sola',
      'FL': 'la lista de favoritos, que cambia sola',
      'other': 'el mix generado automáticamente por YouTube',
    });
    return 'No se puede usar $_temp0.';
  }

  @override
  String get recebidoAoVivo => 'Transmisión en vivo';

  @override
  String get recebidoVideo => 'Video';

  @override
  String recebidoPlaylist(Object secao) {
    return 'Playlist completa — los videos nuevos llegan a “$secao”';
  }

  @override
  String recebidoCanal(Object secao) {
    return 'Canal completo — los videos nuevos llegan a “$secao”';
  }

  @override
  String get controleAparelhoSemNome => 'Dispositivo';

  @override
  String historicoHoras(Object h) {
    return '$h h';
  }

  @override
  String get paisAbaEsteAparelho => 'Este dispositivo';

  @override
  String get paisAbaEsteAparelhoDescricao =>
      'Lo que protege este dispositivo en manos del niño';

  @override
  String get paisListaParaAprovar => 'Por aprobar';

  @override
  String get paisListaCanais => 'Canales';

  @override
  String get paisListaPlaylists => 'Playlists';

  @override
  String get paisNadaNesteAparelho => 'Nada que proteger en este dispositivo.';

  @override
  String get paisNadaParaAprovar =>
      'Nada esperándote. Lo que compartas desde YouTube y lo que llegue de los canales aparece aquí.';

  @override
  String get paisPlaylistsVazio =>
      'Pega el enlace de una playlist en la caja de arriba para seguirla. Los videos nuevos llegan a “Por aprobar”.';

  @override
  String paisAprovarTodos(Object n) {
    return 'Aprobar todos ($n)';
  }

  @override
  String paisAprovadosContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n videos aprobados.',
      one: '1 video aprobado.',
    );
    return '$_temp0';
  }

  @override
  String paisNaoTocamContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n no se reproducen fuera de YouTube y quedaron en “No se pueden reproducir”.',
      one: '1 no se reproduce fuera de YouTube y quedó en “No se pueden reproducir”.',
    );
    return '$_temp0';
  }

  @override
  String get controlePorPertoCurto =>
      'Pausa las tablets o cambia su volumen desde aquí, sin levantarte. Tienen que estar cerca: en el mismo Wi-Fi o en el punto de acceso de este celular.';

  @override
  String get controleForaDeAlcance => 'Fuera de alcance';

  @override
  String get controleLiberarTablet => 'Quitar pausa';

  @override
  String get controleMais => 'Más';

  @override
  String get controleMenos => 'Menos';

  @override
  String get controleOutroTablet =>
      '¿Hay otra tablet en la familia? Vincúlala también.';

  @override
  String get criancasAdicionar => 'Agregar niño';

  @override
  String get criancasApps => 'Apps';

  @override
  String get criancasGerenciar => 'Agregar o quitar niños';

  @override
  String get criancasHistoricoDaCrianca => 'Lo que vio';

  @override
  String get criancasNenhumaTitulo => 'Todavía no hay niños';

  @override
  String get criancasNenhuma =>
      'Crea el perfil de cada niño: cada uno tiene su pantalla, su tiempo y su historial.';

  @override
  String criancasAppsLiberados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n aprobadas',
      one: '1 aprobada',
      zero: 'Ninguna aprobada',
    );
    return '$_temp0';
  }

  @override
  String criancasTempoHoje(Object minutos, Object limite) {
    return '$minutos de $limite min hoy';
  }

  @override
  String criancasTempoSemLimite(Object minutos) {
    return 'Sin límite · $minutos min hoy';
  }

  @override
  String get protecaoBeneficioApps => 'Solo se abren las apps que apruebes';

  @override
  String get protecaoBeneficioLoja => 'Play Store y ajustes solo con tu PIN';

  @override
  String protecaoBeneficioInicio(Object app) {
    return 'El botón de inicio siempre vuelve a $app';
  }

  @override
  String get protecaoBeneficioTempo =>
      'El tiempo en los juegos cuenta en el límite del día';

  @override
  String get protecaoEscondida => 'Oculta';

  @override
  String get protecaoVisivel => 'Visible';

  @override
  String get protecaoSoParaVoce => 'Solo para ti';

  @override
  String protecaoHeroiTitulo(Object app) {
    return 'Convierte este dispositivo en un $app';
  }

  @override
  String protecaoHeroiTituloLigada(Object app) {
    return 'Este dispositivo es un $app';
  }

  @override
  String protecaoHeroiTexto(Object app) {
    return 'Con $app como pantalla de inicio, el niño solo encuentra el mundo que armaste para él. Salir, solo contigo.';
  }

  @override
  String protecaoHeroiTextoLigada(Object app) {
    return 'El niño solo encuentra lo que aprobaste, y $app vuelve solo si intenta salir.';
  }

  @override
  String get sincEmDia => 'Al día';

  @override
  String get sincSincronizar => 'Sincronizar';
}
