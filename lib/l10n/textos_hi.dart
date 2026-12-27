// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'textos.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class TextosHi extends Textos {
  TextosHi([String locale = 'hi']) : super(locale);

  @override
  String get comumSair => 'बाहर निकलें';

  @override
  String get comumPronto => 'हो गया';

  @override
  String get comumDesligado => 'बंद';

  @override
  String get paisTitulo => 'अभिभावक क्षेत्र';

  @override
  String get paisAbaVideos => 'वीडियो';

  @override
  String get paisAbaCriancas => 'बच्चे';

  @override
  String get paisAbaControle => 'कंट्रोल';

  @override
  String get paisAbaSincronizar => 'सिंक';

  @override
  String get paisAbaAjustes => 'सेटिंग्स';

  @override
  String get paisAbaVideosDescricao => 'बच्चे क्या देख सकते हैं';

  @override
  String get paisAbaCriancasDescricao =>
      'हर बच्चे का इतिहास, स्क्रीन टाइम और ऐप';

  @override
  String get paisAbaControleDescricao => 'परिवार के टैबलेट, आपके फ़ोन से';

  @override
  String get paisAbaSincronizarDescricao =>
      'परिवार के हर डिवाइस पर एक ही कैटलॉग';

  @override
  String get paisAbaAjustesDescricao => 'ऐप की भाषा, PIN और चरण-दर-चरण गाइड';

  @override
  String get paisAndroidNaoAbriuLoja => 'Android ने Play Store नहीं खोला।';

  @override
  String get paisAndroidNaoAbriuAjustes => 'Android ने सेटिंग्स नहीं खोलीं।';

  @override
  String get paisLendoLinks => 'लिंक पढ़े जा रहे हैं…';

  @override
  String paisLendoLinksContagem(Object lidos) {
    return 'लिंक पढ़े जा रहे हैं… ($lidos)';
  }

  @override
  String get paisSeguindoFonte => 'चैनल या प्लेलिस्ट फ़ॉलो की जा रही है…';

  @override
  String paisLinksAdicionados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n लिंक जोड़े गए।',
      one: '1 लिंक जोड़ा गया।',
    );
    return '$_temp0';
  }

  @override
  String paisLinksRecusados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n काम नहीं किए।',
      one: '1 काम नहीं किया।',
    );
    return '$_temp0';
  }

  @override
  String paisFontesSeguidas(int seguidos, int novos) {
    String _temp0 = intl.Intl.pluralLogic(
      seguidos,
      locale: localeName,
      other: '$seguidos चैनल या प्लेलिस्ट फ़ॉलो हो रही हैं',
      one: '1 चैनल या प्लेलिस्ट फ़ॉलो हो रही है',
    );
    String _temp1 = intl.Intl.pluralLogic(
      novos,
      locale: localeName,
      other: '“चैनलों से नए” में $novos वीडियो आपका इंतज़ार कर रहे हैं।',
      one: '“चैनलों से नए” में 1 वीडियो आपका इंतज़ार कर रहा है।',
      zero: '“चैनलों से नए” में कोई वीडियो आपका इंतज़ार नहीं कर रहा।',
    );
    return '$_temp0 — $_temp1';
  }

  @override
  String paisLiberadosSozinhosContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'भरोसेमंद चैनलों के $n वीडियो अपने-आप मंज़ूर हुए।',
      one: 'भरोसेमंद चैनल का 1 वीडियो अपने-आप मंज़ूर हुआ।',
    );
    return '$_temp0';
  }

  @override
  String paisCanaisNaoEncontrados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n चैनल नहीं मिले।',
      one: '1 चैनल नहीं मिला।',
    );
    return '$_temp0';
  }

  @override
  String get paisProcurandoNoCanal => 'चैनल पर नए वीडियो खोजे जा रहे हैं…';

  @override
  String paisProcurandoNosCanais(Object atual, Object total) {
    return 'चैनलों पर नए वीडियो खोजे जा रहे हैं ($total में से $atual)…';
  }

  @override
  String get paisYoutubeFalhouCanais =>
      'अभी YouTube से संपर्क नहीं हो सका — अगली बार यह स्क्रीन खोलने पर चैनल फिर से कोशिश करेंगे।';

  @override
  String get paisChegaramVideosNovos => 'चैनलों से नए वीडियो आए हैं।';

  @override
  String paisVerificandoContagem(Object atual, Object total) {
    return '$total में से $atual की जाँच हो रही है…';
  }

  @override
  String paisVerificandoVideo(Object titulo) {
    return '“$titulo” की जाँच हो रही है…';
  }

  @override
  String get paisVideoSemEmbed =>
      'यह वीडियो YouTube के बाहर नहीं चल सकता — इसे “नहीं चल सकते” में रखा गया।';

  @override
  String get paisNaoConfirmouTente =>
      'अभी पुष्टि नहीं हो सकी (नेटवर्क या YouTube की सीमा)। थोड़ी देर बाद फिर से मंज़ूर करके देखें।';

  @override
  String get paisEsteCanal => 'यह चैनल';

  @override
  String paisConfiancaLigada(Object nome) {
    return '“$nome” से जो भी आएगा, तकनीकी जाँच के बाद सीधे बच्चों तक पहुँचेगा। ये वीडियो आपको “मंज़ूर” में “अपने-आप मंज़ूर” निशान के साथ दिखेंगे।';
  }

  @override
  String paisConfiancaDesligada(Object nome) {
    return '“$nome” से जो भी आएगा, वह फिर से “चैनलों से नए” में आपका इंतज़ार करेगा।';
  }

  @override
  String get paisNadaCopiado =>
      'कुछ भी कॉपी नहीं हुआ है। YouTube में लिंक कॉपी करें और चिपकाएँ पर टैप करें।';

  @override
  String get paisNovosDosCanais => 'चैनलों से नए';

  @override
  String get paisNovosDosCanaisExplicacao =>
      'आपके फ़ॉलो किए गए चैनलों से आए हैं। आपकी मंज़ूरी से पहले बच्चों को कुछ नहीं दिखता।';

  @override
  String get paisLiberar => 'मंज़ूर करें';

  @override
  String get paisBloquear => 'ब्लॉक करें';

  @override
  String get paisAindaVerificando => 'जाँच अभी जारी है';

  @override
  String get paisAindaVerificandoExplicacao =>
      'अभी पुष्टि नहीं हो सकी (नेटवर्क या YouTube की सीमा)। यह अस्वीकृति नहीं है — आप फिर से कोशिश कर सकते हैं।';

  @override
  String get paisVerificarDeNovo => 'फिर से जाँचें';

  @override
  String get paisLiberados => 'मंज़ूर';

  @override
  String get paisLiberadosVazio =>
      'अभी कुछ मंज़ूर नहीं हुआ — ऊपर कोई लिंक चिपकाएँ।';

  @override
  String get paisLiberadosExplicacao =>
      'बच्चे यही देखते हैं। “श्रेणियाँ” में आप चुनते हैं कि हर वीडियो उनकी स्क्रीन की किस शेल्फ़ पर दिखे।';

  @override
  String get paisSeloLiberadoSozinho => 'अपने-आप मंज़ूर';

  @override
  String get paisCategorias => 'श्रेणियाँ';

  @override
  String get paisNaoFoiPossivel => 'नहीं चल सकते';

  @override
  String get paisNaoFoiPossivelExplicacao =>
      'प्रकाशक की पसंद से ये वीडियो YouTube के बाहर नहीं चलते। ये बच्चों को नहीं दिखते।';

  @override
  String get paisCanaisVazio =>
      'फ़ॉलो करने के लिए ऊपर वाले बॉक्स में किसी चैनल का लिंक चिपकाएँ। नए वीडियो “मंज़ूरी बाकी” में आते हैं।';

  @override
  String get paisCanaisExplicacao =>
      'जब भी आप यह स्क्रीन खोलते हैं, नए वीडियो “चैनलों से नए” में आते हैं — या “अपने-आप मंज़ूर करें” पर टैप करने पर सीधे बच्चों तक। YouTube हर एक के सिर्फ़ 15 सबसे नए वीडियो दिखाता है — पुराने वीडियो के लिए उसका लिंक चिपकाएँ।';

  @override
  String get paisPlayStore => 'Play Store';

  @override
  String get paisPlayStoreDetalhe => 'नए ऐप डाउनलोड करें';

  @override
  String get paisAjustesDoAndroid => 'Android सेटिंग्स';

  @override
  String get paisAjustesDoAndroidDetalhe => 'Wi-Fi, खाते, सिस्टम';

  @override
  String get paisTodosOsApps => 'सभी ऐप';

  @override
  String get paisTodosOsAppsDetalhe => 'जो बच्चे को नहीं दिखते';

  @override
  String get paisNadaParaControlar =>
      'इस डिवाइस पर कंट्रोल करने के लिए कुछ नहीं है।';

  @override
  String get paisAppsNovos => 'नए ऐप';

  @override
  String get paisAppsNovosExplicacao =>
      'आपकी पिछली विज़िट के बाद इस डिवाइस पर इंस्टॉल हुए। बच्चा सिर्फ़ वही देखता है जो आप उसके लिए मंज़ूर करते हैं।';

  @override
  String get paisDeixarEscondido => 'छिपा रहने दें';

  @override
  String paisLiberadoPara(Object nome) {
    return '$nome के लिए मंज़ूर';
  }

  @override
  String paisLiberarPara(Object nome) {
    return '$nome के लिए मंज़ूर करें';
  }

  @override
  String get paisRecebidos => 'प्राप्त';

  @override
  String get paisRecebidosExplicacao =>
      'आपने इन्हें शेयर से भेजा। आपकी मंज़ूरी से पहले बच्चों को कुछ नहीं दिखता।';

  @override
  String get paisSeguir => 'फ़ॉलो करें';

  @override
  String get paisDescartar => 'हटाएँ';

  @override
  String get paisAdicionarVideos => 'वीडियो जोड़ें';

  @override
  String get paisColeLinksTv =>
      'YouTube लिंक चिपकाएँ — वीडियो, चैनल या प्लेलिस्ट। एक साथ कई भी चलेंगे, ; से अलग करके या हर लाइन में एक।';

  @override
  String paisColeLinks(Object app) {
    return 'YouTube लिंक चिपकाएँ — वीडियो, चैनल या प्लेलिस्ट, एक साथ कई। या YouTube ऐप में शेयर पर टैप करके $app चुनें।';
  }

  @override
  String get paisAdicionar => 'जोड़ें';

  @override
  String get paisColar => 'चिपकाएँ';

  @override
  String get paisPlaylist => 'प्लेलिस्ट';

  @override
  String get paisCanal => 'चैनल';

  @override
  String get paisFonteLiberaSozinho => 'जो आए, अपने-आप मंज़ूर';

  @override
  String get paisFonteVoceRevisa => 'जो आए, आप जाँचते हैं';

  @override
  String get paisRevisarAntes => 'पहले जाँचें';

  @override
  String get paisLiberarSozinho => 'अपने-आप मंज़ूर करें';

  @override
  String get paisPararDeSeguir => 'फ़ॉलो करना बंद करें';

  @override
  String get paisAindaNaoProcurado => 'अभी तक नहीं खोजा गया';

  @override
  String get paisProcuradoAgora => 'अभी खोजा गया';

  @override
  String paisProcuradoHaMinutos(Object n) {
    return '$n मिनट पहले खोजा गया';
  }

  @override
  String paisProcuradoHaHoras(Object n) {
    return '$n घंटे पहले खोजा गया';
  }

  @override
  String paisProcuradoHaDias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n दिन पहले खोजा गया',
      one: '1 दिन पहले खोजा गया',
    );
    return '$_temp0';
  }

  @override
  String get criancasPerfis => 'प्रोफ़ाइल';

  @override
  String get criancasTempoDeTela => 'स्क्रीन टाइम';

  @override
  String get criancasTempoDeTelaDetalhe => 'सीमा, समय और ब्रेक';

  @override
  String get criancasHistorico => 'इतिहास';

  @override
  String get criancasHistoricoDetalhe => 'उन्होंने क्या देखा';

  @override
  String get criancasGaleria => 'थीम में गैलरी';

  @override
  String get criancasGaleriaLiberada => 'अनुमति है';

  @override
  String get criancasGaleriaBloqueada => 'ब्लॉक है';

  @override
  String get criancasGaleriaLiberadaTexto =>
      'थीम स्क्रीन पर बच्चा बिना PIN माँगे इस डिवाइस की गैलरी से अपने बैकग्राउंड के लिए फ़ोटो चुन सकता है।';

  @override
  String get criancasGaleriaBloqueadaTexto =>
      'थीम स्क्रीन पर गैलरी की फ़ोटो लगाने के लिए आपका PIN माँगा जाता है। अनुमति दें ताकि बच्चा खुद चुन सके।';

  @override
  String get criancasBloquearGaleria => 'गैलरी ब्लॉक करें';

  @override
  String get criancasLiberarGaleria => 'गैलरी की अनुमति दें';

  @override
  String get sincDriveEmDia => 'Google Drive अप-टू-डेट है।';

  @override
  String get sincDriveNaoSincronizou =>
      'Google Drive अभी सिंक नहीं हुआ: नीचे उसका कार्ड देखें।';

  @override
  String get sincPareieNaAbaControle =>
      'टैबलेट को तुरंत मिले, इसके लिए उन्हें कंट्रोल टैब में पेयर करें।';

  @override
  String get sincAtualizarAparelhos => 'डिवाइस अपडेट करें';

  @override
  String get sincAtualizarAparelhosTexto =>
      'यहाँ किए गए बदलाव अभी भेजता है और पास के टैबलेट से तुरंत लेने को कहता है। इसके बिना, वे कुछ मिनटों में खुद ले लेते हैं।';

  @override
  String get sincAtualizando => 'अपडेट हो रहा है…';

  @override
  String get sincAtualizarAgora => 'अभी अपडेट करें';

  @override
  String get sincGoogleDrive => 'Google Drive';

  @override
  String get sincIndisponivelAqui => 'यहाँ उपलब्ध नहीं';

  @override
  String get sincSemServicosDoGoogle =>
      'इस डिवाइस में Google सेवाएँ नहीं हैं (जैसे Fire TV)। कैटलॉग लाने के लिए टेक्स्ट फ़ाइल का इस्तेमाल करें।';

  @override
  String get sincArquivoDeTexto => 'टेक्स्ट फ़ाइल (.txt)';

  @override
  String get sincArquivoDeTextoTexto =>
      'हाथ से, बिना Google के: कैटलॉग एक टेक्स्ट बन जाता है जिसे कॉपी, सेव या WhatsApp पर भेजा जा सकता है, और दूसरा डिवाइस सेव करने से पहले उसे जाँचता है। TV के लिए काम आता है। PIN साथ नहीं जाता।';

  @override
  String get sincEnviar => 'भेजें';

  @override
  String get sincReceber => 'पाएँ';

  @override
  String get senhaTrocada => 'PIN बदल गया। अगली बार नया इस्तेमाल करें।';

  @override
  String get senhaContinua => 'PIN वही रहेगा।';

  @override
  String get ajustesLingua => 'भाषा';

  @override
  String get ajustesLinguaTexto =>
      'पूरा ऐप तुरंत बदल जाता है, यहाँ भी और बच्चे की स्क्रीन पर भी। सिर्फ़ इस डिवाइस पर।';

  @override
  String get senhaDosPais => 'अभिभावक PIN';

  @override
  String get senhaDosPaisTexto =>
      'यही इस क्षेत्र को लॉक करता है और ज़्यादा स्क्रीन टाइम देता है। अगर किसी ने आपको इसे डालते देखा हो, तो बदल दें।';

  @override
  String get senhaTrocar => 'PIN बदलें';

  @override
  String get senhaComoFunciona => 'यह कैसे काम करता है';

  @override
  String get senhaComoFuncionaTexto =>
      'अभिभावकों का दरवाज़ा कहाँ है, वीडियो कैसे जोड़ें और YouTube वीडियो सीधे यहाँ कैसे भेजें।';

  @override
  String get senhaVerPassoAPasso => 'चरण-दर-चरण गाइड देखें';

  @override
  String senhaSobreOApp(Object app) {
    return 'सिर्फ़ वही वीडियो जो आपने चुने। कैटलॉग इसी डिवाइस पर रहता है और, अगर आप सिंक चालू करें, तो आपके अपने Google Drive में: $app का कोई खाता नहीं, कोई सर्वर नहीं, कोई विज्ञापन नहीं। $app एक स्वतंत्र ऐप है, जिसका YouTube या Google से कोई संबंध नहीं है।';
  }

  @override
  String controleNaoAchou(Object app) {
    return 'टैबलेट नहीं मिला। उसे पास में होना चाहिए, $app खुला हो और उसी Wi-Fi पर (या इस फ़ोन के हॉटस्पॉट पर) हो।';
  }

  @override
  String get controleSemResposta =>
      'टैबलेट ने जवाब नहीं दिया। पास आकर फिर से कोशिश करें।';

  @override
  String get controleDesconhecido =>
      'टैबलेट अब इस फ़ोन को नहीं पहचानता। फिर से पेयर करें।';

  @override
  String get controleRecusado =>
      'टैबलेट ने अनुरोध ठुकरा दिया। अगर ऐसा होता रहे, तो फिर से पेयर करें।';

  @override
  String controleAvisoNaoAchou(Object nome, Object app) {
    return '“$nome” पास में नहीं मिला (उस पर $app खुला होना चाहिए)।';
  }

  @override
  String controleAvisoNaoRespondeu(Object nome) {
    return '“$nome” ने जवाब नहीं दिया।';
  }

  @override
  String controleAvisoAtualizando(Object nome) {
    return '“$nome” अपडेट हो रहा है।';
  }

  @override
  String controleAvisoSemDrive(Object nome) {
    return '“$nome” Google Drive से जुड़ा नहीं है: उसके अभिभावक क्षेत्र के सिंक टैब में इसे चालू करें।';
  }

  @override
  String controleAvisoVersaoVelha(Object nome, Object app) {
    return '“$nome” को $app के नए वर्शन की ज़रूरत है।';
  }

  @override
  String get controleNenhumTablet =>
      'अभी कोई नहीं। बच्चे का टैबलेट एक बार पेयर करें और रोकने का बटन यहाँ दिखेगा।';

  @override
  String get controleParearTablet => 'टैबलेट पेयर करें';

  @override
  String get controleQuemControla => 'इस डिवाइस को कौन कंट्रोल करता है';

  @override
  String get controleCelularPode =>
      'इस डिवाइस को रोक सकता है और इसकी अधिकतम आवाज़ बदल सकता है।';

  @override
  String get controleEsquecer => 'भूल जाएँ';

  @override
  String get controleNinguem =>
      'कोई नहीं। यह बच्चे के टैबलेट पर करें, अपना फ़ोन पास रखकर।';

  @override
  String get controleDeixarCelularControlar =>
      'किसी फ़ोन को इस डिवाइस को कंट्रोल करने दें';

  @override
  String get controleProcurandoTablet => 'टैबलेट खोजा जा रहा है…';

  @override
  String get controleSemNoticias => 'कोई खबर नहीं।';

  @override
  String get controlePausado => 'रुका हुआ';

  @override
  String get controleLiberado => 'चालू';

  @override
  String get controleVolumeSemLimite => 'आवाज़ पर कोई सीमा नहीं';

  @override
  String controleVolumeAte(Object volume) {
    return 'आवाज़ $volume% तक';
  }

  @override
  String get controleProcurar => 'खोजें';

  @override
  String get controlePausar => 'रोकें';

  @override
  String get controleSemLimite => 'कोई सीमा नहीं';

  @override
  String get controleLimitar => 'सीमित करें';

  @override
  String get controleTirarLimite => 'सीमा हटाएँ';

  @override
  String get controleAtualizarVideos => 'वीडियो अपडेट करें';

  @override
  String get controlePareamentoNaoConfirmado =>
      'टैबलेट पर पेयरिंग की पुष्टि नहीं हुई।';

  @override
  String get controleConfiraNumero =>
      'देखें कि टैबलेट पर यही नंबर दिख रहा है, और टैबलेट पर “नंबर मिलते हैं” पर टैप करें।';

  @override
  String get controleNumeroOutro =>
      'अगर नंबर अलग है, तो टैबलेट पर “नहीं मिलते” पर टैप करें: हो सकता है कोई बातचीत के बीच में हो।';

  @override
  String get controleNoTabletAbra =>
      'बच्चे के टैबलेट पर अभिभावक क्षेत्र → कंट्रोल → “किसी फ़ोन को इस डिवाइस को कंट्रोल करने दें” खोलें। वह यहाँ दिखेगा।';

  @override
  String get controleProcurando => 'खोजा जा रहा है…';

  @override
  String get controleNenhumEsperando =>
      'पास में कोई टैबलेट इंतज़ार नहीं कर रहा।';

  @override
  String get controleProcurarDeNovo => 'फिर से खोजें';

  @override
  String get controleDeixarCelular => 'फ़ोन को कंट्रोल करने दें';

  @override
  String get controleObedece =>
      'हो गया! यह डिवाइस अब पेयर किए गए फ़ोन की बात मानता है।';

  @override
  String get controleNenhumPareou => 'समय पर कोई फ़ोन पेयर नहीं हुआ।';

  @override
  String get controleEsperarDeNovo => 'फिर से इंतज़ार करें';

  @override
  String get controleNoCelularAbra =>
      'अपने फ़ोन पर अभिभावक क्षेत्र → कंट्रोल → “टैबलेट पेयर करें” खोलें और यह डिवाइस चुनें। दोनों पास में हों, उसी Wi-Fi पर या यह डिवाइस फ़ोन के हॉटस्पॉट पर हो।';

  @override
  String get controleEsperandoCelular => 'फ़ोन का इंतज़ार…';

  @override
  String controleQuerControlar(Object nome) {
    return '“$nome” इस डिवाइस को कंट्रोल करना चाहता है। क्या नीचे वाला नंबर वही है जो फ़ोन पर दिख रहा है?';
  }

  @override
  String get controleNumerosBatem => 'नंबर मिलते हैं';

  @override
  String get controleNaoBatem => 'नहीं मिलते';

  @override
  String get protecaoVoltouTelaInicial =>
      'डिवाइस पहले वाली होम स्क्रीन पर लौट आया।';

  @override
  String protecaoTelaInicialRecusada(Object app) {
    return 'होम स्क्रीन अभी भी पहले वाली है। $app इस्तेमाल करने के लिए फिर से टैप करें और Android के सवाल पर पुष्टि करें।';
  }

  @override
  String protecaoTelaInicialAjustes(Object app) {
    return 'Android की होम स्क्रीन सूची में $app चुनें और यहाँ लौट आएँ।';
  }

  @override
  String protecaoTelaInicialTravado(Object app) {
    return 'जब $app स्क्रीन पर लॉक हो, Android होम स्क्रीन बदलने नहीं देता। पहले लॉक बंद करें।';
  }

  @override
  String get protecaoTelaInicialIndisponivel =>
      'इस डिवाइस ने होम स्क्रीन बदलने नहीं दी।';

  @override
  String get protecaoTravarAgora => 'अभी लॉक करें';

  @override
  String get protecaoSemSenhaDeTela =>
      'ध्यान दें: इस डिवाइस पर स्क्रीन लॉक नहीं है, इसलिए कोई भी वापस और हाल के ऐप बटन दबाए रखकर (या नीचे से ऊपर स्वाइप करके रुककर) लॉक खोल सकता है। Android सेटिंग्स में स्क्रीन लॉक बनाएँ।';

  @override
  String get protecaoPedeSenhaParaSoltar =>
      'खोलने के लिए Android डिवाइस का स्क्रीन लॉक माँगता है — यहाँ लॉक बंद करते समय भी।';

  @override
  String get protecaoFaltaUmPasso =>
      'एक कदम बाकी है: Android सेटिंग्स में “ऐप पिन करना” खोजें और अनपिन करने से पहले PIN माँगने वाला विकल्प चालू करें। इसके बिना, वापस और हाल के ऐप दबाए रखने से लॉक बिना पासवर्ड खुल जाता है।';

  @override
  String get protecaoConfiraFixacao =>
      'Android सेटिंग्स में “ऐप पिन करना” के अंदर देखें कि अनपिन करने से पहले PIN माँगने वाला विकल्प चालू है। यही बच्चे को खुद लॉक खोलने से रोकता है।';

  @override
  String get protecaoLigada => 'चालू';

  @override
  String get protecaoDesligada => 'बंद';

  @override
  String get protecaoPararDeUsar => 'इस्तेमाल बंद करें';

  @override
  String get protecaoUsarComoTelaInicial =>
      'होम स्क्रीन के रूप में इस्तेमाल करें';

  @override
  String protecaoAppsBarrados(Object app) {
    return 'जिन ऐप को आपने अनुमति नहीं दी, वे बंद रहते हैं: अगर बच्चा उनमें से किसी तक पहुँचे — किसी विज्ञापन से खुला Play Store, नोटिफ़िकेशन पैनल से Android सेटिंग्स — तो $app तुरंत वापस आ जाता है। Play Store सिर्फ़ अभिभावक क्षेत्र से खुलता है।';
  }

  @override
  String protecaoFaltaAcessoAoUso(Object app) {
    return 'जिन ऐप को आपने अनुमति नहीं दी, उन्हें बंद करने के लिए एक कदम बाकी है, जैसे किसी विज्ञापन से खुला Play Store: $app को देखना होगा कि स्क्रीन पर कौन-सा ऐप है। अनुमति दें पर टैप करें और खुलने वाली सूची में $app चालू करें।';
  }

  @override
  String get protecaoPermitir => 'अनुमति दें';

  @override
  String get protecaoFaltaPermitir => 'अनुमति बाकी';

  @override
  String get protecaoAntesDeLigar =>
      'बच्चे के डिवाइस पर, आपके पर नहीं। चालू करने से पहले: Android सेटिंग्स में वॉइस असिस्टेंट बंद करें, जो बोलकर ऐप खोल देता है, और Play Store पर खरीदारी के लिए पासवर्ड ज़रूरी करें।';

  @override
  String get protecaoOuvidos => 'कानों की सुरक्षा';

  @override
  String protecaoAte(Object limite) {
    return '$limite% तक';
  }

  @override
  String get protecaoVolumeSemLimiteTexto =>
      'चुनें कि वीडियो में आवाज़ कहाँ तक जाए। बच्चा कितना भी दबाए, आवाज़ के बटन वहीं रुक जाते हैं, और यह सीमा इसी डिवाइस पर सेव रहती है।';

  @override
  String get protecaoVolumeComLimiteTexto =>
      'वीडियो में आवाज़ के बटन तय सीमा पर रुक जाते हैं, बच्चा कितना भी दबाए। बदलने के लिए किसी बार पर टैप करें।';

  @override
  String get protecaoLimitarVolume => 'आवाज़ सीमित करें';

  @override
  String protecaoSemSair(Object app) {
    return '$app से बाहर नहीं';
  }

  @override
  String get protecaoTravadoAgora => 'अभी लॉक है';

  @override
  String get protecaoSoltoAgora => 'अभी खुला है';

  @override
  String protecaoTravaDesligadaTexto(Object app) {
    return 'बच्चा खुद ऐप से बाहर नहीं जा सकता: होम और हाल के ऐप बटन काम करना बंद कर देते हैं। हर बार $app खुलने पर Android पूछता है कि स्क्रीन पिन करे या नहीं, और कोई बड़ा पुष्टि करता है।';
  }

  @override
  String protecaoTravaTravadaTexto(Object app) {
    return 'बच्चा खुद ऐप से बाहर नहीं जा सकता। हर बार $app खुलने पर Android पूछता है कि स्क्रीन पिन करे या नहीं: डिवाइस देने से पहले पुष्टि करें।';
  }

  @override
  String get protecaoTravaSoltaTexto =>
      'लॉक चालू है, पर ऐप अभी खुला है। अगली बार खुलने पर यह पिन करने को कहेगा।';

  @override
  String get protecaoDesligarTrava => 'लॉक बंद करें';

  @override
  String get protecaoLigarTrava => 'लॉक चालू करें';

  @override
  String get protecaoTravaRapida => 'झटपट लॉक';

  @override
  String protecaoTravaRapidaLigadaTexto(Object app) {
    return '“आज कौन देखेगा?” स्क्रीन पर अभिभावक वाला ताला 1 सेकंड दबाए रखें: उसके चारों ओर एक घेरा भरता है और $app तुरंत लॉक हो जाता है। लॉक होने पर वही इशारा PIN माँगकर खोल देता है।';
  }

  @override
  String protecaoTravaRapidaDesligadaTexto(Object app) {
    return 'सेटिंग्स खोले बिना $app लॉक करें: अभिभावक वाला ताला 1 सेकंड दबाए रखें। खोलने के लिए वही इशारा और PIN।';
  }

  @override
  String get protecaoDesligarAtalho => 'शॉर्टकट बंद करें';

  @override
  String get protecaoLigarAtalho => 'शॉर्टकट चालू करें';

  @override
  String protecaoMesmaTrava(Object app) {
    return 'यह “$app से बाहर नहीं” वाला ही लॉक है। Android अब भी पूछता है कि स्क्रीन पिन करे या नहीं: डिवाइस देने से पहले पुष्टि करें।';
  }

  @override
  String get protecaoAppsDaCrianca => 'बच्चे के ऐप';

  @override
  String get protecaoBarra => 'Android बार';

  @override
  String get protecaoBarraEscondidaTexto =>
      'पूरे ऐप में Android बार छिपी रहती है। उसे पल भर के लिए दिखाने के लिए स्क्रीन के किनारे से स्वाइप करें।';

  @override
  String get protecaoBarraVisivelTexto =>
      'Android बार ऊपर और नीचे दिखती है, सिर्फ़ वीडियो चलते समय नहीं।';

  @override
  String get protecaoMostrarBarra => 'Android बार दिखाएँ';

  @override
  String get protecaoEsconderBarra => 'Android बार छिपाएँ';

  @override
  String protecaoLimiteDoVolume(Object limite) {
    return 'आवाज़ की सीमा: $limite%';
  }

  @override
  String get protecaoFoneDeOuvido => 'हेडफ़ोन के साथ कम सीमा लागू होती है।';

  @override
  String get comumCancelar => 'रद्द करें';

  @override
  String comumListaDe2(Object a, Object b) {
    return '$a और $b';
  }

  @override
  String comumListaDe3(Object a, Object b, Object c) {
    return '$a, $b और $c';
  }

  @override
  String get protecaoNomeTelaInicial => 'होम स्क्रीन';

  @override
  String get protecaoNomeTrava => 'लॉक';

  @override
  String get protecaoNomeVolume => 'आवाज़';

  @override
  String get protecaoTudoLigado => 'सब चालू';

  @override
  String protecaoLigadasDe(Object ligadas, Object total) {
    return '$total में से $ligadas चालू';
  }

  @override
  String get protecaoSubtituloNenhuma => 'बच्चे वाले डिवाइस के लिए';

  @override
  String get protecaoSubtituloTodas => 'इस डिवाइस पर सब चालू';

  @override
  String protecaoSubtituloAlgumas(Object ligadas, Object total) {
    return '$total में से $ligadas सुरक्षा चालू';
  }

  @override
  String get trocaCopiado =>
      'कॉपी हो गया। इसे दूसरे डिवाइस के अभिभावक क्षेत्र में चिपकाएँ।';

  @override
  String trocaParteCopiada(Object parte) {
    return 'हिस्सा $parte कॉपी हो गया। अगला लेने आने से पहले इसे वहाँ चिपकाएँ।';
  }

  @override
  String trocaNaoSalvou(Object erro) {
    return 'फ़ाइल सेव नहीं हो सकी ($erro)। कॉपी-पेस्ट अब भी काम करता है।';
  }

  @override
  String trocaSalvo(Object arquivo, Object caminho) {
    return 'सेव हुआ: $arquivo। दूसरे डिवाइस पर पाएँ खोलें और फ़ाइल चुनें। कंप्यूटर से: adb pull $caminho';
  }

  @override
  String trocaParteRecebida(Object parte, Object total, Object faltando) {
    return '$total में से हिस्सा $parte मिल गया। चिपकाना बाकी: $faltando।';
  }

  @override
  String trocaParteRecebidaRepetida(
    Object parte,
    Object total,
    Object faltando,
  ) {
    return '$total में से हिस्सा $parte मिल गया (यह पहले भी आ चुका था)। चिपकाना बाकी: $faltando।';
  }

  @override
  String trocaArquivoEhParte(Object arquivo, Object parte, Object total) {
    return '$arquivo $total में से सिर्फ़ हिस्सा $parte है — हिस्से TV पर चिपकाने के लिए होते हैं। “फ़ाइल सेव करें” से बनी फ़ाइल इस्तेमाल करें, जो पूरी होती है।';
  }

  @override
  String get trocaArquivoDescartado => 'फ़ाइल हटा दी गई। कुछ भी सेव नहीं हुआ।';

  @override
  String get trocaColagemDescartada =>
      'चिपकाया गया टेक्स्ट हटा दिया गया। कुछ भी सेव नहीं हुआ।';

  @override
  String get trocaNadaMudou =>
      'कुछ नहीं बदला: यह डिवाइस उस फ़ाइल के साथ पहले से अप-टू-डेट था।';

  @override
  String trocaItensEntraram(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'हो गया। इस डिवाइस के कैटलॉग में $n आइटम जुड़े।',
      one: 'हो गया। इस डिवाइस के कैटलॉग में 1 आइटम जुड़ा।',
    );
    return '$_temp0';
  }

  @override
  String get trocaEnviarParaOutro => 'दूसरे डिवाइस पर भेजें';

  @override
  String get trocaVaiNesteTexto => 'इस टेक्स्ट में जाएगा';

  @override
  String get trocaCopieECole =>
      'टेक्स्ट कॉपी करें और दूसरे डिवाइस के अभिभावक क्षेत्र में चिपकाएँ।';

  @override
  String trocaCatalogoGrande(Object n) {
    return 'कैटलॉग बड़ा है, इसलिए $n हिस्सों में बना। एक बार में एक ही कॉपी करके चिपकाएँ — दूसरा डिवाइस बताता रहेगा कि क्या बाकी है।';
  }

  @override
  String get trocaCopiarTexto => 'टेक्स्ट कॉपी करें';

  @override
  String trocaCopiarParte(Object parte, Object total) {
    return '$total में से हिस्सा $parte कॉपी करें';
  }

  @override
  String get trocaProximaParte => 'अगला हिस्सा';

  @override
  String get trocaSalvarArquivo => 'फ़ाइल सेव करें';

  @override
  String get trocaReceberDeOutro => 'दूसरे डिवाइस से पाएँ';

  @override
  String get trocaColeAqui =>
      'दूसरे डिवाइस ने जो टेक्स्ट बनाया, उसे यहाँ चिपकाएँ। TV पर, फ़ील्ड खोलें और फ़ोन से QR स्कैन करें: वहाँ से चिपका सकते हैं।';

  @override
  String get trocaColarCatalogo => 'कैटलॉग चिपकाएँ';

  @override
  String get trocaConferir => 'जाँचें';

  @override
  String get trocaImportar => 'इंपोर्ट करें';

  @override
  String get trocaIstoVaiEntrar => 'इस डिवाइस में यह जुड़ेगा';

  @override
  String trocaLinhasDeFora(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n लाइनें छूट गईं:',
      one: '1 लाइन छूट गई:',
    );
    return '$_temp0';
  }

  @override
  String trocaEMais(Object n) {
    return 'और $n…';
  }

  @override
  String get trocaOuAbraArquivo => 'या इस डिवाइस की कोई फ़ाइल खोलें';

  @override
  String trocaNenhumArquivo(Object pasta) {
    return 'अभी कोई फ़ाइल नहीं। कंप्यूटर से: adb push burrow-YYYY-MM-DD.txt $pasta/';
  }

  @override
  String trocaBytes(Object n) {
    return '$n बाइट';
  }

  @override
  String get trocaArquivoDeTexto => 'टेक्स्ट फ़ाइल';

  @override
  String get trocaNadaAinda => 'अभी कुछ नहीं।';

  @override
  String get comumAgoraNao => 'अभी नहीं';

  @override
  String get driveNadaMudou =>
      'कुछ नहीं बदला: यह डिवाइस अब भी सिंक नहीं हो रहा।';

  @override
  String get driveDesconectado =>
      'डिस्कनेक्ट हो गया। इस डिवाइस का और Drive का कैटलॉग जैसे थे वैसे ही हैं; बाकी डिवाइस सिंक होते रहेंगे।';

  @override
  String driveExplicacao(Object app) {
    return 'खुद सिंक होता है: आप अपने फ़ोन पर जो मंज़ूर करते हैं, वह कुछ ही मिनटों में बच्चे के टैबलेट पर दिखता है। यह आपके Google Drive के एक छिपे फ़ोल्डर में रहता है, जिसे सिर्फ़ $app खोलता है। PIN साथ नहीं जाता।';
  }

  @override
  String get driveConectando => 'कनेक्ट हो रहा है…';

  @override
  String get driveConectar => 'Google से कनेक्ट करें';

  @override
  String get drivePrecisaDeVoce => 'आपकी ज़रूरत है';

  @override
  String get driveLigado => 'चालू';

  @override
  String get driveComProblema => 'समस्या है';

  @override
  String get driveConectarDeNovo => 'फिर से कनेक्ट करें';

  @override
  String get driveDesconectar => 'डिस्कनेक्ट करें';

  @override
  String get driveConecteOsOutros =>
      'दूसरे डिवाइस भी इसी खाते से कनेक्ट करें। Fire TV में Google सेवाएँ नहीं हैं: उसके लिए नीचे दी गई टेक्स्ट फ़ाइल इस्तेमाल करें।';

  @override
  String get driveJaTemCatalogo => 'Drive में पहले से एक कैटलॉग है';

  @override
  String driveJuntarPergunta(Object email, Object app) {
    return 'खाते $email में पहले से $app का एक कैटलॉग है। क्या इसे इस डिवाइस वाले से मिला दें? जो सिर्फ़ यहाँ है वह Drive पर जाएगा, जो सिर्फ़ वहाँ है वह यहाँ आएगा, और कुछ भी मिटाया नहीं जाएगा।';
  }

  @override
  String driveJuntarPerguntaGravado(Object email, Object app, Object quando) {
    return 'खाते $email में पहले से $app का एक कैटलॉग है, जो $quando सेव हुआ था। क्या इसे इस डिवाइस वाले से मिला दें? जो सिर्फ़ यहाँ है वह Drive पर जाएगा, जो सिर्फ़ वहाँ है वह यहाँ आएगा, और कुछ भी मिटाया नहीं जाएगा।';
  }

  @override
  String get driveJuntar => 'मिलाएँ';

  @override
  String driveConectadoComo(Object email) {
    return '$email के रूप में कनेक्ट है।';
  }

  @override
  String get driveSincronizando => 'सिंक हो रहा है…';

  @override
  String driveEmDia(Object quando) {
    return '$quando अप-टू-डेट।';
  }

  @override
  String driveSemInternet(Object app) {
    return 'अभी इंटरनेट नहीं है; $app खुद फिर से कोशिश करेगा।';
  }

  @override
  String get driveReconectar =>
      'Google ने फिर से कनेक्ट करने को कहा है। तब तक यह डिवाइस बदलाव न भेजेगा, न पाएगा।';

  @override
  String driveContaDiferente(Object email) {
    return 'Google ने $email की जगह किसी और खाते से जवाब दिया। वही खाता चुनकर फिर से कनेक्ट करें।';
  }

  @override
  String get driveCheio =>
      'आपके Google Drive में जगह नहीं बची। जगह खाली करें और “अभी अपडेट करें” पर टैप करें।';

  @override
  String driveLimite(Object app) {
    return 'Google ने थोड़ा रुकने को कहा है; $app कुछ मिनटों में फिर से कोशिश करेगा।';
  }

  @override
  String driveAtualizarApp(Object app) {
    return 'कोई दूसरा डिवाइस $app का नया वर्शन इस्तेमाल कर रहा है। सिंक जारी रखने के लिए इस डिवाइस पर ऐप अपडेट करें।';
  }

  @override
  String driveFalha(Object app) {
    return 'अभी सिंक नहीं हो सका। $app कुछ मिनटों में फिर से कोशिश करेगा।';
  }

  @override
  String driveFalhaDetalhe(Object detalhe, Object app) {
    return 'अभी सिंक नहीं हो सका ($detalhe)। $app कुछ मिनटों में फिर से कोशिश करेगा।';
  }

  @override
  String driveRecusouApp(Object app) {
    return 'Google ने यह ऐप ठुकरा दिया (Google Cloud में $app का सेटअप नहीं है)। कुछ भी नहीं भेजा गया।';
  }

  @override
  String get driveConexaoNaoTerminou =>
      'Google से कनेक्शन पूरा नहीं हुआ, और कुछ भी नहीं भेजा गया। फिर से कोशिश करने के लिए “Google से कनेक्ट करें” पर टैप करें।';

  @override
  String get driveSemInternetTente =>
      'अभी इंटरनेट नहीं है। डिवाइस को कनेक्ट करें और फिर से कोशिश करें।';

  @override
  String driveCatalogoMaisNovo(Object app) {
    return 'आपके Drive का कैटलॉग $app के नए वर्शन से आया है। ऐप अपडेट करें और फिर से कोशिश करें।';
  }

  @override
  String get driveCheioTente =>
      'आपके Google Drive में जगह नहीं बची। जगह खाली करें और फिर से कोशिश करें।';

  @override
  String get driveNaoDeuParaFalar =>
      'अभी Google Drive से संपर्क नहीं हो सका। फिर से कोशिश करें।';

  @override
  String driveQuandoHoje(Object hora) {
    return '$hora बजे';
  }

  @override
  String driveQuandoOutroDia(Object dia, Object mes, Object hora) {
    return '$dia/$mes को $hora बजे';
  }

  @override
  String get comumVoltar => 'वापस';

  @override
  String comumDiaEMes(Object dia, Object mes) {
    return '$dia/$mes';
  }

  @override
  String get diaDomingo => 'रविवार';

  @override
  String get diaSegunda => 'सोमवार';

  @override
  String get diaTerca => 'मंगलवार';

  @override
  String get diaQuarta => 'बुधवार';

  @override
  String get diaQuinta => 'गुरुवार';

  @override
  String get diaSexta => 'शुक्रवार';

  @override
  String get diaSabado => 'शनिवार';

  @override
  String get diaSiglaDomingo => 'रवि';

  @override
  String get diaSiglaSegunda => 'सोम';

  @override
  String get diaSiglaTerca => 'मंगल';

  @override
  String get diaSiglaQuarta => 'बुध';

  @override
  String get diaSiglaQuinta => 'गुरु';

  @override
  String get diaSiglaSexta => 'शुक्र';

  @override
  String get diaSiglaSabado => 'शनि';

  @override
  String get homeSeloVoltou => 'वापस आया!';

  @override
  String get rodizioPrateleiraTrocada => 'शेल्फ़ बदल गई।';

  @override
  String rodizioTitulo(Object categoria) {
    return 'रोटेशन — $categoria';
  }

  @override
  String rodizioExplicacao(Object etiqueta) {
    return 'एक बार में कुछ ही वीडियो दिखते हैं। बाकी आराम करते हैं और हफ़्तों बाद “$etiqueta” टैग के साथ लौटते हैं — जैसे खिलौनों को बारी-बारी से निकालना।';
  }

  @override
  String get rodizioMostrarPoucos => 'एक बार में कुछ ही दिखाएँ';

  @override
  String get rodizioQuantosAVista => 'कितने दिखें';

  @override
  String get rodizioTrocarToda => 'हर बार बदलें';

  @override
  String rodizioResumoGirando(
    Object aVista,
    Object guardados,
    Object dia,
    Object data,
  ) {
    return 'इस हफ़्ते शेल्फ़ पर $aVista · $guardados रखे हुए · अगला बदलाव $dia, $data';
  }

  @override
  String rodizioResumoParado(int n, Object porVez) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n वीडियो मंज़ूर हैं — $porVez से ज़्यादा होने पर रोटेशन शुरू होगा।',
      one: '1 वीडियो मंज़ूर है — $porVez से ज़्यादा होने पर रोटेशन शुरू होगा।',
    );
    return '$_temp0';
  }

  @override
  String get rodizioTrocarAgora => 'अभी बदलें';

  @override
  String get rodizioCategoriaVazia => 'इस श्रेणी में अभी कोई वीडियो नहीं है।';

  @override
  String get rodizioNaoLiberado => 'मंज़ूर नहीं — रोटेशन से बाहर';

  @override
  String get rodizioAVista => 'दिख रहा है';

  @override
  String get rodizioVoltouEstaSemana => 'इस हफ़्ते लौटा';

  @override
  String get rodizioNovo => 'नया, कुछ दिन दिखेगा';

  @override
  String get rodizioGuardadoProximaTroca => 'रखा हुआ — अगले बदलाव में लौटेगा';

  @override
  String rodizioGuardadoSemanas(Object semanas) {
    return 'रखा हुआ — $semanas हफ़्ते में लौटेगा';
  }

  @override
  String get rodizioGuardado => 'रखा हुआ';

  @override
  String get tempoNenhumPerfil =>
      'अभी कोई प्रोफ़ाइल नहीं। उसका समय तय करने के लिए प्रोफ़ाइल में एक बनाएँ।';

  @override
  String get tempoExplicacao =>
      'समय तभी गिना जाता है जब वीडियो सच में चल रहा हो — रुकना और मेन्यू नहीं गिने जाते। खत्म होने से दो मिनट पहले वीडियो पर एक चेतावनी दिखती है; खत्म होते ही वीडियो तुरंत रुक जाता है और सिर्फ़ PIN से फिर चलता है। कुछ वीडियो के बाद वाला ब्रेक कुछ लॉक नहीं करता: वह बस सिलसिला खत्म करके बच्चे को होम स्क्रीन पर लौटा देता है।';

  @override
  String get tempoPorDia => 'रोज़';

  @override
  String tempoMinutos(Object n) {
    return '$n मिनट';
  }

  @override
  String get tempoHorario => 'समय';

  @override
  String get tempoTirarHorario => 'समय हटाएँ';

  @override
  String get tempoPorHorario => 'समय तय करें';

  @override
  String get tempoComeca => 'शुरू';

  @override
  String get tempoTermina => 'खत्म';

  @override
  String tempoHora(Object hora) {
    return '$hora:00';
  }

  @override
  String tempoAtravessaMeiaNoite(Object inicio, Object fim) {
    return 'यह समय आधी रात पार करता है: $inicio:00 से अगले दिन $fim:00 तक।';
  }

  @override
  String get tempoPausaApos => 'इतने के बाद ब्रेक';

  @override
  String tempoVideos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n वीडियो',
      one: '1 वीडियो',
    );
    return '$_temp0';
  }

  @override
  String tempoAssistiuHoje(Object usados) {
    return 'आज $usados मिनट देखा';
  }

  @override
  String tempoUsouHoje(Object usados) {
    return 'आज $usados मिनट इस्तेमाल किया';
  }

  @override
  String tempoAssistiuDeHoje(Object usados, Object total) {
    return 'आज $total में से $usados मिनट देखा';
  }

  @override
  String tempoUsouDeHoje(Object usados, Object total) {
    return 'आज $total में से $usados मिनट इस्तेमाल किया';
  }

  @override
  String tempoEmJogos(Object n) {
    return '(गेम में $n)';
  }

  @override
  String tempoExtrasLiberados(Object n) {
    return '+$n मिनट दिए गए';
  }

  @override
  String get historicoNenhumPerfil =>
      'अभी कोई प्रोफ़ाइल नहीं। प्रोफ़ाइल में एक बनाएँ।';

  @override
  String get historicoNadaAssistido =>
      'पिछले 7 दिनों में इस डिवाइस पर कुछ नहीं देखा गया।';

  @override
  String get historicoSoNesteAparelho =>
      'सिर्फ़ इसी डिवाइस पर देखा गया दिखाता है। इतिहास टेक्स्ट फ़ाइल के साथ नहीं जाता।';

  @override
  String get historicoHoje => 'आज';

  @override
  String get historicoOntem => 'कल';

  @override
  String historicoDiaDaSemana(Object dia, Object data) {
    return '$dia, $data';
  }

  @override
  String get historicoMenosDeUmMinuto => '1 मिनट से कम';

  @override
  String historicoHorasEMinutos(Object h, Object m) {
    return '$h घंटे $m मिनट';
  }

  @override
  String get historicoAteOFim => 'आख़िर तक';

  @override
  String get historicoBloqueadoDepois => 'बाद में ब्लॉक हुआ';

  @override
  String get seletorBotaoPais => 'अभिभावक';

  @override
  String get tutorialPinCriado => 'PIN बन गया!';

  @override
  String get tutorialPinCriadoTexto =>
      'इसी से आप यहाँ वापस आते हैं। PIN के बिना कोई अंदर नहीं आ सकता।';

  @override
  String get tutorialAreaTrancada =>
      'अभिभावक क्षेत्र PIN से लॉक रहता है। इसके बिना कोई अंदर नहीं आ सकता।';

  @override
  String tutorialProcurePais(Object pais) {
    return 'प्रोफ़ाइल चुनने वाली स्क्रीन पर “$pais” खोजें';
  }

  @override
  String get tutorialProcurePaisTexto =>
      'यह बच्चों की प्रोफ़ाइल के पास है। TV पर तीर वाले बटन से वहाँ जाएँ और OK दबाएँ।';

  @override
  String get tutorialDigiteOPinCriado => 'अभी बनाया गया PIN डालें';

  @override
  String get tutorialDigiteOPin => 'PIN डालें';

  @override
  String get tutorialPortaVisivel =>
      'दरवाज़ा जानबूझकर दिखता है, ताकि आप उसे दूर से पहचान लें। लॉक तो PIN करता है।';

  @override
  String get tutorialColeOsLinks => 'अंदर, वीडियो के लिंक चिपकाएँ';

  @override
  String get tutorialColeOsLinksTexto =>
      'एक साथ कई चिपका सकते हैं, सेमीकोलन ( ; ) से अलग करके या हर लाइन में एक। ऐप खुद जाँचता है कि हर वीडियो चलता है या नहीं, और उसे बच्चों के लिए मंज़ूर कर देता है।';

  @override
  String get tutorialCompartilhe =>
      'YouTube पर कोई अच्छा वीडियो मिला? शेयर करें';

  @override
  String tutorialCompartilheTexto(Object app) {
    return 'शेयर पर टैप करें और $app चुनें। लिंक “प्राप्त” में इंतज़ार करता है और आपकी मंज़ूरी के बाद ही बच्चों को दिखता है।';
  }

  @override
  String get tutorialAProvaDeCrianca => 'डिवाइस को चाइल्ड-प्रूफ़ बनाएँ';

  @override
  String tutorialAProvaDeCriancaTexto(Object app) {
    return 'अभिभावक क्षेत्र के “यह डिवाइस” टैब में: $app होम स्क्रीन बन जाता है, ऐप से बाहर निकलना लॉक करता है और आवाज़ सीमित रखता है। यह बच्चे वाले डिवाइस के लिए है, आपके लिए नहीं।';
  }

  @override
  String get tutorialEntendi => 'समझ गया';

  @override
  String get categoriasDesteVideo => 'इस वीडियो की श्रेणियाँ';

  @override
  String get categoriasNenhuma => 'अभी कोई श्रेणी नहीं। ऊपर पहली बनाएँ।';

  @override
  String get categoriasNova => 'नई श्रेणी';

  @override
  String get categoriasNomeDica => 'नाम (जैसे: संगीत)';

  @override
  String get categoriasCriar => 'बनाएँ';

  @override
  String get categoriasVazia => 'खाली';

  @override
  String categoriasRodizioPorVez(Object n) {
    return 'एक बार में $n का रोटेशन';
  }

  @override
  String get categoriasTirar => 'हटाएँ';

  @override
  String get categoriasPorAqui => 'यहाँ रखें';

  @override
  String get categoriasRodizio => 'रोटेशन';

  @override
  String get categoriasRemover => 'मिटाएँ';

  @override
  String get perfisEscrevaONome => 'बनाने से पहले बच्चे का नाम लिखें।';

  @override
  String get perfisNenhum => 'अभी कोई प्रोफ़ाइल नहीं। ऊपर पहली बनाएँ।';

  @override
  String get perfisRemoverExplicacao =>
      'मिटाने से प्रोफ़ाइल चुनने वाली स्क्रीन से हट जाती है। मंज़ूर वीडियो दूसरी प्रोफ़ाइल के लिए बने रहते हैं।';

  @override
  String get perfisNovo => 'नई प्रोफ़ाइल';

  @override
  String get perfisNomeDaCrianca => 'बच्चे का नाम';

  @override
  String get perfisCor => 'रंग';

  @override
  String get perfisTemCerteza => 'पक्का?';

  @override
  String get perfisSimRemover => 'हाँ, मिटाएँ';

  @override
  String get seletorPinMaisTempo => 'ज़्यादा समय देने के लिए PIN';

  @override
  String get seletorNenhumPerfil => 'अभी कोई प्रोफ़ाइल नहीं';

  @override
  String get seletorQuemVaiAssistir => 'आज कौन देखेगा?';

  @override
  String seletorResponsavel(Object pais) {
    return 'बड़े लोग: वीडियो जोड़ने और प्रोफ़ाइल बनाने के लिए ताले ($pais) पर टैप करें। पहली बार आप एक PIN बनाएँगे।';
  }

  @override
  String get bloqueioForaDoDia => 'आज देखने का दिन नहीं है';

  @override
  String get bloqueioForaDaJanela => 'अभी देखने का समय नहीं है';

  @override
  String get bloqueioAcabouOTempo => 'आज का समय खत्म हो गया';

  @override
  String bloqueioVoltaNoDia(Object nome) {
    return '$nome तय दिन पर वापस आ सकता है।';
  }

  @override
  String bloqueioVoltaNoHorario(Object nome) {
    return '$nome तय समय पर वापस आ सकता है।';
  }

  @override
  String bloqueioJaAssistiuTudo(Object nome) {
    return '$nome आज का सारा समय देख चुका है।';
  }

  @override
  String get bloqueioMaisTempo => 'और समय';

  @override
  String get homeJogos => 'गेम';

  @override
  String get homeCameraEFotos => 'कैमरा और फ़ोटो';

  @override
  String get homeBuscar => 'खोजें';

  @override
  String get homeTemas => 'थीम';

  @override
  String get homeProcurarDica => 'कार्टून, गाने खोजें...';

  @override
  String get homeFecharBusca => 'खोज बंद करें';

  @override
  String get homeNadaEncontrado => 'कुछ नहीं मिला — कुछ और खोजकर देखो!';

  @override
  String get homeResultados => 'नतीजे';

  @override
  String get homeContinuarAssistindo => 'देखना जारी रखें';

  @override
  String get homeEscolhidosPraVoce => 'तुम्हारे लिए चुने गए';

  @override
  String get homeSemVideo => 'यहाँ अभी कोई वीडियो नहीं है।';

  @override
  String get homePecaAdicionar => 'किसी बड़े से वीडियो जोड़ने को कहो!';

  @override
  String get homeFotos => 'फ़ोटो';

  @override
  String appsExplicacao(Object fotos, Object jogos, Object app) {
    return 'चुने गए ऐप बच्चे की होम पर दिखते हैं: कैमरा और गैलरी “$fotos” में, बाकी “$jogos” में। ये $app के ऊपर खुलते हैं, और होम बटन बच्चे को वापस ले आता है। यह चुनाव सिर्फ़ इस डिवाइस के लिए है।';
  }

  @override
  String appsTravaLigada(Object app) {
    return '$app पर लॉक चालू है: इसके साथ Android कोई दूसरा ऐप खुलने नहीं देता, और जब तक आप सेटिंग्स में लॉक बंद नहीं करते, ऐप बच्चे से छिपे रहते हैं।';
  }

  @override
  String get appsNenhumPerfil =>
      'अभी कोई प्रोफ़ाइल नहीं। उसके ऐप चुनने के लिए प्रोफ़ाइल में एक बनाएँ।';

  @override
  String get appsNenhumApp =>
      'इस डिवाइस पर सिर्फ़ अभिभावकों वाले ऐप (जैसे Play Store और Android सेटिंग्स) के अलावा कोई ऐप नहीं मिला।';

  @override
  String appsEm(Object secao) {
    return '$secao में';
  }

  @override
  String get appsEscondido => 'छिपा हुआ';

  @override
  String get temaArcoIris => 'इंद्रधनुष';

  @override
  String get temaGatinhos => 'बिल्ली के बच्चे';

  @override
  String get temaCachorrinhos => 'पिल्ले';

  @override
  String get temaBosque => 'जंगल';

  @override
  String get temaFundoDoMar => 'समुद्र के नीचे';

  @override
  String get temaEspaco => 'अंतरिक्ष';

  @override
  String get temaDinossauros => 'डायनासोर';

  @override
  String get temaMonsterTrucks => 'मॉन्स्टर ट्रक';

  @override
  String get temaObras => 'निर्माण';

  @override
  String get temaTrenzinho => 'छुक-छुक ट्रेन';

  @override
  String get temaCorrida => 'रेस';

  @override
  String get temaDoces => 'मिठाई की दुनिया';

  @override
  String get temaBale => 'बैले';

  @override
  String get temaCasaNaArvore => 'पेड़ पर घर';

  @override
  String get temaAurora => 'बर्फ़';

  @override
  String get temaSavana => 'सवाना';

  @override
  String get temaCidade => 'शहर';

  @override
  String get temaBorboletas => 'तितलियाँ';

  @override
  String get temaCampo => 'गाँव';

  @override
  String get temaEstradinha => 'छोटी सड़क';

  @override
  String get temaAmanhecer => 'सुबह';

  @override
  String get temaCeuDeBolinhas => 'बिंदियों वाला आसमान';

  @override
  String get temaJardim => 'बगीचा';

  @override
  String get temaOficina => 'वर्कशॉप';

  @override
  String get temaJanela => 'खिड़की से रात';

  @override
  String get temaNeon => 'नियॉन';

  @override
  String get temaOndasRosa => 'गुलाबी लहरें';

  @override
  String get temaOndasAzuis => 'नीली लहरें';

  @override
  String get temasPinParaFoto => 'फ़ोटो इस्तेमाल करने के लिए PIN';

  @override
  String get temasEscolhaOFundo => 'अपना बैकग्राउंड चुनो';

  @override
  String get temasMinhaFoto => 'मेरी फ़ोटो';

  @override
  String get temasFoto => 'फ़ोटो';

  @override
  String get temasOutraFoto => 'दूसरी फ़ोटो';

  @override
  String pinMuitasTentativas(Object segundos) {
    return 'बहुत ज़्यादा कोशिशें। $segundos सेकंड रुकें।';
  }

  @override
  String get pinIncorreto => 'गलत PIN।';

  @override
  String get pinEsqueci => 'मैं PIN भूल गया';

  @override
  String todosAppsNaoAbriu(Object app) {
    return 'Android ने $app नहीं खोला। हो सकता है वह अनइंस्टॉल हो गया हो।';
  }

  @override
  String todosAppsExplicacao(Object app) {
    return 'ऐप $app के ऊपर खुलते हैं और हाल के ऐप में नहीं रहते, ताकि बच्चा बाद में उन्हें न ढूँढ पाए। वापस आने के लिए होम बटन दबाएँ।';
  }

  @override
  String get todosAppsNenhum => 'इस डिवाइस पर कोई दूसरा ऐप नहीं मिला।';

  @override
  String get todosAppsNesteAparelho => 'इस डिवाइस पर';

  @override
  String playerFaltamMinutos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'बस $n मिनट बाकी',
      one: 'बस 1 मिनट बाकी',
    );
    return '$_temp0';
  }

  @override
  String get playerHoraDeUmaPausa => 'ब्रेक का समय';

  @override
  String get pinCrie => '4 अंकों का PIN बनाएँ';

  @override
  String get pinConfirme => 'पुष्टि के लिए फिर से डालें';

  @override
  String pinQuantoE(Object a, Object b) {
    return 'बस पुष्टि के लिए: $a + $b कितना होता है?';
  }

  @override
  String get pinNaoFoiEssa => 'यह नहीं — फिर से कोशिश करें।';

  @override
  String adicionarA(Object categoria) {
    return '$categoria में जोड़ें';
  }

  @override
  String get adicionarSemCategoria => 'वीडियो जो अभी किसी श्रेणी में नहीं हैं';

  @override
  String get adicionarDesmarcarTodos => 'सबका चुनाव हटाएँ';

  @override
  String get adicionarMarcarTodos => 'सब चुनें';

  @override
  String adicionarContagem(Object n) {
    return 'जोड़ें ($n)';
  }

  @override
  String get adicionarTodosJaEstao =>
      'सभी मंज़ूर वीडियो पहले से किसी न किसी श्रेणी में हैं।';

  @override
  String get marcaSlogan => 'सिर्फ़ वही वीडियो जो आपने चुने।';

  @override
  String get pausaPinParaTirar => 'ब्रेक हटाने के लिए PIN';

  @override
  String get pausaHora => 'ब्रेक का समय!';

  @override
  String get pausaOsPaisPediram => 'मम्मी-पापा ने थोड़ा ब्रेक माँगा है।';

  @override
  String pausaSegureParaTirar(Object pais) {
    return '$pais: PIN से ब्रेक हटाने के लिए दबाए रखें';
  }

  @override
  String get travaTravando => 'लॉक हो रहा है…';

  @override
  String get travaConfirmeNoAndroid => 'Android के सवाल पर पुष्टि करें';

  @override
  String travaTravadoNo(Object app) {
    return '$app में लॉक है!';
  }

  @override
  String get travaParaDestravar => 'खोलने के लिए: वही इशारा और PIN';

  @override
  String get travaDestravado => 'खुल गया!';

  @override
  String get travaSenhaDeTela => 'अगर Android माँगे, तो स्क्रीन लॉक डालें';

  @override
  String get travaPinParaDestravar => 'खोलने के लिए PIN';

  @override
  String get preVooOk => 'cue में लोड हुआ और एम्बेड की अनुमति है।';

  @override
  String preVooNaoConfirmou(Object segundos) {
    return '$segundos सेकंड में पुष्टि नहीं हुई। आम तौर पर यह उम्र की पाबंदी होती है, जिससे कोई त्रुटि नहीं आती — प्लेयर बस रुका रहता है।';
  }

  @override
  String preVooNaoComecou(Object segundos) {
    return '$segundos सेकंड में चलना शुरू नहीं हुआ। आम तौर पर यह उम्र की पाबंदी या धीमा नेटवर्क होता है।';
  }

  @override
  String get preVooErro2 =>
      'अमान्य पैरामीटर (2): id में 11 मान्य अक्षर नहीं हैं।';

  @override
  String get preVooErro5 =>
      'HTML5 प्लेयर की त्रुटि (5)। अनिर्णायक — फिर से कोशिश करना ठीक रहेगा।';

  @override
  String get preVooErro100 => 'वीडियो मौजूद नहीं या निजी है (100)।';

  @override
  String get preVooErro105 => 'वीडियो नहीं मिला (105)।';

  @override
  String get preVooErro101 => 'मालिक ने एम्बेड बंद कर दिया है (101)।';

  @override
  String get preVooErro150 =>
      'एम्बेड अस्वीकार (150)। मालिक की रोक या गलत id हो सकता है — oEmbed का नतीजा देखें।';

  @override
  String get preVooErro152 => 'मालिक ने एम्बेड बंद कर दिया है (152)।';

  @override
  String get preVooErroDesconhecido => 'अनजान त्रुटि कोड। अनिर्णायक।';

  @override
  String get aptidaoOk => 'चलता है';

  @override
  String get aptidaoSemEmbed => 'सिर्फ़ YouTube पर';

  @override
  String get aptidaoIndisponivel => 'उपलब्ध नहीं';

  @override
  String get aptidaoNaoVerificado => 'जाँचा नहीं गया';

  @override
  String get playerPecaAdulto => 'किसी बड़े से OK दबाने को कहो';

  @override
  String get playerIndisponivel => 'यह वीडियो उपलब्ध नहीं है';

  @override
  String get playerASeguir => 'आगे';

  @override
  String get playerSemMaisVideos => 'यहाँ और वीडियो नहीं हैं';

  @override
  String playerCortadoEm(Object ponto, Object duracao) {
    return '$duracao में से $ponto पर कटा — YouTube का ग्रिड कभी नहीं बना';
  }

  @override
  String get playerVerDeNovo => 'फिर से देखें';

  @override
  String get playerTocar => 'चलाएँ';

  @override
  String resumoPerfis(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n प्रोफ़ाइल',
      one: '1 प्रोफ़ाइल',
    );
    return '$_temp0';
  }

  @override
  String resumoCategorias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n श्रेणियाँ',
      one: '1 श्रेणी',
    );
    return '$_temp0';
  }

  @override
  String resumoAprovados(Object n) {
    return '$n मंज़ूर';
  }

  @override
  String resumoBloqueados(Object n) {
    return '$n ब्लॉक';
  }

  @override
  String resumoEsperandoRevisao(Object n) {
    return '$n जाँच के इंतज़ार में';
  }

  @override
  String resumoFontes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n चैनल और प्लेलिस्ट जोड़ी गईं',
      one: '1 चैनल या प्लेलिस्ट जोड़ी गई',
    );
    return '$_temp0';
  }

  @override
  String resumoRemocoes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n हटाए गए — दूसरे डिवाइस पर हटाई गई चीज़ें, जो यहाँ से भी हट जाएँगी',
      one: '1 हटाया गया — दूसरे डिवाइस पर हटाई गई चीज़ें, जो यहाँ से भी हट जाएँगी',
    );
    return '$_temp0';
  }

  @override
  String get resumoSemLimite => 'समय की कोई सीमा नहीं';

  @override
  String resumoMinutosPorDia(Object n) {
    return '$n मिनट/दिन';
  }

  @override
  String resumoDasAs(Object inicio, Object fim) {
    return '$inicio:00 से $fim:00 तक';
  }

  @override
  String trocaRecusaLinha(Object linha, Object motivo) {
    return 'लाइन $linha — $motivo';
  }

  @override
  String get trocaTextoGrandeDemais => 'टेक्स्ट बहुत बड़ा है';

  @override
  String get trocaNaoVeioNada => 'कुछ नहीं आया';

  @override
  String get trocaLinhasDemais => 'बहुत ज़्यादा लाइनें';

  @override
  String trocaParteIncompleta(Object parte) {
    return 'हिस्सा $parte अधूरा या बदला हुआ आया। इसे शुरू से आख़िर तक फिर से चिपकाएँ।';
  }

  @override
  String get trocaParteDeOutraExportacao =>
      'यह हिस्सा किसी दूसरे एक्सपोर्ट का है। एक ही एक्सपोर्ट के हिस्से इस्तेमाल करें, या फिर से शुरू करें।';

  @override
  String get trocaParteNaoCombina =>
      'यह हिस्सा पहले चिपकाए गए हिस्सों से मेल नहीं खाता।';

  @override
  String get trocaAindaFaltamPartes => 'अभी भी हिस्से बाकी हैं';

  @override
  String trocaRegistrosNaoBatem(Object registros, Object chegaram) {
    return 'फ़ाइल में $registros रिकॉर्ड बताए गए हैं और $chegaram आए। फिर से चिपकाना शुरू करें।';
  }

  @override
  String get trocaConjuntoNaoConfere =>
      'पूरा सेट मेल नहीं खाता। फिर से चिपकाना शुरू करें, या फिर से एक्सपोर्ट करें।';

  @override
  String get trocaArquivoGrandeDemais => 'कैटलॉग के लिए फ़ाइल बहुत बड़ी है';

  @override
  String get trocaArquivoNaoETexto =>
      'फ़ाइल टेक्स्ट नहीं है। क्या इसे इसी ऐप ने सेव किया था?';

  @override
  String get trocaArquivoNaoAbriu =>
      'फ़ाइल नहीं खुल सकी। क्या वह अभी भी फ़ोल्डर में है?';

  @override
  String trocaLinhaApontaPara(String tipo) {
    String _temp0 = intl.Intl.selectLogic(tipo, {
      'video': 'एक लाइन ऐसे वीडियो की ओर इशारा करती है जो न फ़ाइल में आया, न यहाँ मौजूद है',
      'categoria': 'एक लाइन ऐसी श्रेणी की ओर इशारा करती है जो न फ़ाइल में आई, न यहाँ मौजूद है',
      'fonte': 'एक लाइन ऐसे स्रोत की ओर इशारा करती है जो न फ़ाइल में आया, न यहाँ मौजूद है',
      'perfil': 'एक लाइन ऐसी प्रोफ़ाइल की ओर इशारा करती है जो न फ़ाइल में आई, न यहाँ मौजूद है',
      'other': 'एक लाइन ऐसी चीज़ की ओर इशारा करती है जो न फ़ाइल में आई, न यहाँ मौजूद है',
    });
    return '$_temp0';
  }

  @override
  String get trocaOrigemNaoExiste =>
      'एक वीडियो ऐसे स्रोत के निशान के साथ आया जो यहाँ मौजूद नहीं; वह बिना स्रोत के जुड़ेगा';

  @override
  String get driveMuitasMudancas =>
      'दूसरे डिवाइस पर एक साथ बहुत ज़्यादा बदलाव। थोड़ी देर में फिर कोशिश होगी।';

  @override
  String formatoLinhaLonga(Object n) {
    return 'लाइन बहुत लंबी है ($n अक्षर)';
  }

  @override
  String formatoJsonInvalido(Object erro) {
    return 'मान्य JSON नहीं है: $erro';
  }

  @override
  String get formatoEsperavaObjeto => 'JSON ऑब्जेक्ट की उम्मीद थी';

  @override
  String get formatoFaltaTipo => 'लाइन का प्रकार बताने वाला “t” फ़ील्ड नहीं है';

  @override
  String formatoTipoDesconhecido(Object tipo) {
    return 'अनजान लाइन प्रकार: “$tipo”';
  }

  @override
  String get formatoCabecalhoLongo => 'हेडर बहुत लंबा है';

  @override
  String get formatoPrimeiraLinhaNaoEJson =>
      'पहली लाइन JSON नहीं है। क्या टेक्स्ट सही जगह से शुरू हुआ?';

  @override
  String get formatoCabecalhoNaoEObjeto => 'हेडर JSON ऑब्जेक्ट नहीं है';

  @override
  String formatoDesconhecido(Object formato) {
    return 'अनजान फ़ॉर्मैट: $formato';
  }

  @override
  String formatoCabecalhoSem(Object campo) {
    return 'हेडर में मान्य “$campo” नहीं है';
  }

  @override
  String formatoVersaoMaisNova(Object esquema, Object local) {
    return 'ऐप के नए वर्शन की फ़ाइल (स्कीमा $esquema, यह डिवाइस $local तक पढ़ता है)। ऐप अपडेट करें।';
  }

  @override
  String get formatoNumeracaoInvalida => 'हिस्सों की गिनती अमान्य है';

  @override
  String get formatoParteSemLote =>
      'हिस्से में “lote” नहीं है: पता नहीं चल सकता कि यह किस एक्सपोर्ट से आया';

  @override
  String formatoParteSem(Object campo) {
    return 'हिस्से में “$campo” नहीं है';
  }

  @override
  String validadorIdDeFonte(Object id, Object tipo) {
    return '“$id” $tipo प्रकार के स्रोत के लिए मान्य id नहीं है';
  }

  @override
  String validadorCampo(Object campo, Object problema) {
    return 'फ़ील्ड “$campo”: $problema';
  }

  @override
  String get validadorFaltando => 'मौजूद नहीं';

  @override
  String get validadorEsperavaTexto => 'टेक्स्ट की उम्मीद थी';

  @override
  String get validadorVazio => 'खाली';

  @override
  String validadorPassaDe(Object max) {
    return '$max अक्षरों से ज़्यादा';
  }

  @override
  String validadorNaoParece(Object oQueEra, Object valor) {
    return '$oQueEra नहीं लगता: “$valor”';
  }

  @override
  String get validadorIdDeVideo => 'YouTube वीडियो id';

  @override
  String get validadorIdDeCanal => 'चैनल id';

  @override
  String get validadorUmTema => 'थीम';

  @override
  String get validadorNomeDeFoto => 'फ़ोटो का नाम';

  @override
  String get validadorEsperavaInteiro => 'पूर्ण संख्या की उम्मीद थी';

  @override
  String validadorForaDaFaixa(Object min, Object max) {
    return '$min…$max की सीमा से बाहर';
  }

  @override
  String get validadorEsperavaBooleano => 'true या false की उम्मीद थी';

  @override
  String validadorValorDesconhecido(Object valor) {
    return 'अनजान मान “$valor”';
  }

  @override
  String get validadorEsperavaData => 'टेक्स्ट में तारीख की उम्मीद थी';

  @override
  String validadorDataIlegivel(Object valor) {
    return 'तारीख पढ़ी नहीं जा सकी “$valor”';
  }

  @override
  String validadorDataVelha(Object valor) {
    return 'तारीख बहुत पुरानी है ($valor)';
  }

  @override
  String validadorDataNoFuturo(Object valor) {
    return 'तारीख भविष्य की है ($valor)';
  }

  @override
  String get validadorNaoEUrlDoYoutube => 'YouTube का https पता नहीं है';

  @override
  String get validadorEsperavaDias => 'दिनों की सूची की उम्मीद थी';

  @override
  String validadorDiaInvalido(Object dia) {
    return 'अमान्य दिन “$dia” (0 = रविवार, 6 = शनिवार)';
  }

  @override
  String get validadorDiasVazio => 'दिनों की सूची खाली है';

  @override
  String get ingestaoSemConexao => 'अभी YouTube से संपर्क नहीं हो सका।';

  @override
  String get ingestaoExistePublico =>
      'मौजूद है और सार्वजनिक है। पूर्व-जाँच से एम्बेड की पुष्टि बाकी है।';

  @override
  String get ingestaoSemTitulo => 'बिना शीर्षक';

  @override
  String get ingestaoRespostaIlegivel =>
      'YouTube ने ऐसा जवाब दिया जो पढ़ा नहीं जा सका।';

  @override
  String get ingestaoEmbedDesativado =>
      'मालिक ने इस वीडियो का एम्बेड बंद कर दिया है।';

  @override
  String get ingestaoPrivadoOuApagado => 'वीडियो निजी है या मिटा दिया गया है।';

  @override
  String ingestaoInconclusivo(Object status) {
    return 'YouTube ने $status जवाब दिया। अनिर्णायक — बाद में फिर से कोशिश करना ठीक रहेगा।';
  }

  @override
  String get ingestaoNaoEraFeed =>
      'जवाब फ़ीड नहीं था। हो सकता है चैनल या प्लेलिस्ट अब मौजूद न हो।';

  @override
  String get ingestaoNaoEraFeedDoYoutube => 'जवाब YouTube का फ़ीड नहीं था।';

  @override
  String get ingestaoFeedVazio =>
      'फ़ीड खाली आया — चैनल पर कोई सार्वजनिक वीडियो नहीं, या प्लेलिस्ट खाली है।';

  @override
  String get ingestaoEhFonte =>
      'यह चैनल या प्लेलिस्ट है। इसे स्रोत के रूप में जोड़ें।';

  @override
  String get ingestaoVideoEPlaylist =>
      'इस लिंक में वीडियो और प्लेलिस्ट दोनों हैं। कौन-सा?';

  @override
  String ingestaoTituloProvisorio(Object id) {
    return 'वीडियो $id';
  }

  @override
  String get ingestaoAoVivo =>
      'जुड़ गया, पर यह लाइव स्ट्रीम है — इसकी लंबाई बदलती रहती है और प्रसारण से पहले इसकी समीक्षा नहीं हुई।';

  @override
  String get linkVazio => 'खाली लिंक।';

  @override
  String get linkNaoParece => 'यह लिंक नहीं लगता।';

  @override
  String linkHostDeFora(Object host) {
    return '$host YouTube का पता नहीं है।';
  }

  @override
  String get linkSemVideo => 'लिंक में वीडियो नहीं है।';

  @override
  String get linkSemNada => 'लिंक में न वीडियो है, न प्लेलिस्ट, न चैनल।';

  @override
  String get linkVideoSemId => 'वीडियो लिंक में id नहीं है।';

  @override
  String get linkSemId => 'लिंक में id नहीं है।';

  @override
  String get linkPlaylistSemId => 'प्लेलिस्ट लिंक में id नहीं है।';

  @override
  String get linkSemCanal => 'लिंक में चैनल नहीं है।';

  @override
  String linkIdDeCanalInvalido(Object id) {
    return '“$id” चैनल id नहीं है।';
  }

  @override
  String get linkNaoReconhecido => 'यह YouTube पता पहचाना नहीं गया।';

  @override
  String linkIdDeVideoInvalido(Object id) {
    return '“$id” वीडियो id नहीं है।';
  }

  @override
  String linkListaRecusada(String tipo) {
    String _temp0 = intl.Intl.selectLogic(tipo, {
      'WL': '“बाद में देखें” सूची',
      'LL': 'पसंद किए गए वीडियो की सूची',
      'FL': 'पसंदीदा सूची',
      'other': 'YouTube का अपने-आप बना मिक्स',
    });
    return '$_temp0 इस्तेमाल नहीं की जा सकती, क्योंकि यह अपने-आप बदलती रहती है।';
  }

  @override
  String get recebidoAoVivo => 'लाइव स्ट्रीम';

  @override
  String get recebidoVideo => 'वीडियो';

  @override
  String recebidoPlaylist(Object secao) {
    return 'पूरी प्लेलिस्ट — नए वीडियो “$secao” में आते हैं';
  }

  @override
  String recebidoCanal(Object secao) {
    return 'पूरा चैनल — नए वीडियो “$secao” में आते हैं';
  }

  @override
  String get controleAparelhoSemNome => 'डिवाइस';

  @override
  String historicoHoras(Object h) {
    return '$h घंटे';
  }

  @override
  String get paisAbaEsteAparelho => 'यह डिवाइस';

  @override
  String get paisAbaEsteAparelhoDescricao =>
      'बच्चे के हाथ में यह डिवाइस किससे सुरक्षित रहता है';

  @override
  String get paisListaParaAprovar => 'मंज़ूरी बाकी';

  @override
  String get paisListaCanais => 'चैनल';

  @override
  String get paisListaPlaylists => 'प्लेलिस्ट';

  @override
  String get paisNadaNesteAparelho => 'इस डिवाइस पर सुरक्षित करने को कुछ नहीं।';

  @override
  String get paisNadaParaAprovar =>
      'आपके लिए कुछ बाकी नहीं। YouTube से आप जो शेयर करें और चैनलों से जो आए, वह यहाँ दिखेगा।';

  @override
  String get paisPlaylistsVazio =>
      'फ़ॉलो करने के लिए ऊपर वाले बॉक्स में किसी प्लेलिस्ट का लिंक चिपकाएँ। नए वीडियो “मंज़ूरी बाकी” में आते हैं।';

  @override
  String paisAprovarTodos(Object n) {
    return 'सभी मंज़ूर करें ($n)';
  }

  @override
  String paisAprovadosContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n वीडियो मंज़ूर।',
      one: '1 वीडियो मंज़ूर।',
    );
    return '$_temp0';
  }

  @override
  String paisNaoTocamContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n वीडियो YouTube के बाहर नहीं चलते और “नहीं चल सकते” में गए।',
      one: '1 वीडियो YouTube के बाहर नहीं चलता और “नहीं चल सकते” में गया।',
    );
    return '$_temp0';
  }

  @override
  String get controlePorPertoCurto =>
      'उठे बिना यहीं से टैबलेट रोकें या उनकी आवाज़ बदलें। उन्हें पास होना चाहिए: उसी Wi-Fi पर या इस फ़ोन के हॉटस्पॉट पर।';

  @override
  String get controleForaDeAlcance => 'पहुँच से बाहर';

  @override
  String get controleLiberarTablet => 'फिर चालू करें';

  @override
  String get controleMais => 'और';

  @override
  String get controleMenos => 'कम';

  @override
  String get controleOutroTablet =>
      'परिवार में कोई और टैबलेट है? उसे भी पेयर करें।';

  @override
  String get criancasAdicionar => 'बच्चा जोड़ें';

  @override
  String get criancasApps => 'ऐप';

  @override
  String get criancasGerenciar => 'बच्चे जोड़ें या हटाएँ';

  @override
  String get criancasHistoricoDaCrianca => 'क्या देखा';

  @override
  String get criancasNenhumaTitulo => 'अभी कोई बच्चा नहीं';

  @override
  String get criancasNenhuma =>
      'हर बच्चे की प्रोफ़ाइल बनाएँ: हर एक को अपनी स्क्रीन, अपना समय और अपना इतिहास मिलता है।';

  @override
  String criancasAppsLiberados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n मंज़ूर',
      one: '1 मंज़ूर',
      zero: 'कोई मंज़ूर नहीं',
    );
    return '$_temp0';
  }

  @override
  String criancasTempoHoje(Object minutos, Object limite) {
    return 'आज $limite में से $minutos मिनट';
  }

  @override
  String criancasTempoSemLimite(Object minutos) {
    return 'कोई सीमा नहीं · आज $minutos मिनट';
  }

  @override
  String get protecaoBeneficioApps =>
      'सिर्फ़ वही ऐप खुलते हैं जिन्हें आप मंज़ूर करें';

  @override
  String get protecaoBeneficioLoja =>
      'Play Store और सेटिंग्स सिर्फ़ आपके PIN से';

  @override
  String protecaoBeneficioInicio(Object app) {
    return 'होम बटन हमेशा $app पर लौटाता है';
  }

  @override
  String get protecaoBeneficioTempo =>
      'गेम में बिताया समय भी रोज़ की सीमा में गिना जाता है';

  @override
  String get protecaoEscondida => 'छिपा हुआ';

  @override
  String get protecaoVisivel => 'दिख रहा';

  @override
  String get protecaoSoParaVoce => 'सिर्फ़ आपके लिए';

  @override
  String protecaoHeroiTitulo(Object app) {
    return 'इस डिवाइस को $app बना दें';
  }

  @override
  String protecaoHeroiTituloLigada(Object app) {
    return 'यह डिवाइस अब $app है';
  }

  @override
  String protecaoHeroiTexto(Object app) {
    return '$app को होम स्क्रीन बनाने पर बच्चे को सिर्फ़ वही दुनिया मिलती है जो आपने उसके लिए बनाई। बाहर निकलना सिर्फ़ आपके साथ।';
  }

  @override
  String protecaoHeroiTextoLigada(Object app) {
    return 'बच्चे को सिर्फ़ वही मिलता है जो आपने मंज़ूर किया, और बाहर जाने की कोशिश पर $app अपने-आप लौट आता है।';
  }

  @override
  String get sincEmDia => 'अप-टू-डेट';

  @override
  String get sincSincronizar => 'सिंक करें';
}
