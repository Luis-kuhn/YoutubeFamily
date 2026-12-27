// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'textos.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class TextosAr extends Textos {
  TextosAr([String locale = 'ar']) : super(locale);

  @override
  String get comumSair => 'خروج';

  @override
  String get comumPronto => 'تم';

  @override
  String get comumDesligado => 'متوقف';

  @override
  String get paisTitulo => 'منطقة الوالدين';

  @override
  String get paisAbaVideos => 'الفيديوهات';

  @override
  String get paisAbaCriancas => 'الأطفال';

  @override
  String get paisAbaControle => 'التحكم';

  @override
  String get paisAbaSincronizar => 'المزامنة';

  @override
  String get paisAbaAjustes => 'الإعدادات';

  @override
  String get paisAbaVideosDescricao => 'ما يمكن للأطفال مشاهدته';

  @override
  String get paisAbaCriancasDescricao => 'سجل كل طفل ووقت شاشته وتطبيقاته';

  @override
  String get paisAbaControleDescricao => 'أجهزة العائلة اللوحية، من هاتفك';

  @override
  String get paisAbaSincronizarDescricao =>
      'الكتالوج نفسه على كل أجهزة العائلة';

  @override
  String get paisAbaAjustesDescricao =>
      'لغة التطبيق ورمز PIN والدليل خطوة بخطوة';

  @override
  String get paisAndroidNaoAbriuLoja => 'لم يفتح Android متجر Play.';

  @override
  String get paisAndroidNaoAbriuAjustes => 'لم يفتح Android الإعدادات.';

  @override
  String get paisLendoLinks => 'جارٍ قراءة الروابط…';

  @override
  String paisLendoLinksContagem(Object lidos) {
    return 'جارٍ قراءة الروابط… ($lidos)';
  }

  @override
  String get paisSeguindoFonte => 'جارٍ متابعة القناة أو قائمة التشغيل…';

  @override
  String paisLinksAdicionados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تمت إضافة $n رابط.',
      many: 'تمت إضافة $n رابطًا.',
      few: 'تمت إضافة $n روابط.',
      two: 'تمت إضافة رابطين.',
      one: 'تمت إضافة رابط واحد.',
    );
    return '$_temp0';
  }

  @override
  String paisLinksRecusados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'لم ينجح $n من الروابط.',
      two: 'لم ينجح رابطان.',
      one: 'لم ينجح رابط واحد.',
    );
    return '$_temp0';
  }

  @override
  String paisFontesSeguidas(int seguidos, int novos) {
    String _temp0 = intl.Intl.pluralLogic(
      seguidos,
      locale: localeName,
      other: 'تتابع $seguidos من القنوات وقوائم التشغيل',
      one: 'تتابع قناة أو قائمة تشغيل واحدة',
    );
    String _temp1 = intl.Intl.pluralLogic(
      novos,
      locale: localeName,
      other: '$novos من الفيديوهات تنتظرك في «جديد القنوات».',
      two: 'فيديوهان ينتظرانك في «جديد القنوات».',
      one: 'فيديو واحد ينتظرك في «جديد القنوات».',
      zero: 'لا توجد فيديوهات تنتظرك في «جديد القنوات».',
    );
    return '$_temp0 — $_temp1';
  }

  @override
  String paisLiberadosSozinhosContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تمت الموافقة تلقائيًا على $n من فيديوهات القنوات الموثوقة.',
      one: 'تمت الموافقة تلقائيًا على فيديو واحد من قناة موثوقة.',
    );
    return '$_temp0';
  }

  @override
  String paisCanaisNaoEncontrados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'لم يتم العثور على $n من القنوات.',
      two: 'لم يتم العثور على قناتين.',
      one: 'لم يتم العثور على قناة واحدة.',
    );
    return '$_temp0';
  }

  @override
  String get paisProcurandoNoCanal => 'جارٍ البحث عن فيديوهات جديدة في القناة…';

  @override
  String paisProcurandoNosCanais(Object atual, Object total) {
    return 'جارٍ البحث عن فيديوهات جديدة في القنوات ($atual من $total)…';
  }

  @override
  String get paisYoutubeFalhouCanais =>
      'تعذّر الاتصال بـ YouTube الآن — ستحاول القنوات مجددًا في المرة القادمة التي تفتح فيها هذه الشاشة.';

  @override
  String get paisChegaramVideosNovos => 'وصلت فيديوهات جديدة من القنوات.';

  @override
  String paisVerificandoContagem(Object atual, Object total) {
    return 'جارٍ التحقق من $atual من $total…';
  }

  @override
  String paisVerificandoVideo(Object titulo) {
    return 'جارٍ التحقق من «$titulo»…';
  }

  @override
  String get paisVideoSemEmbed =>
      'لا يمكن تشغيل هذا الفيديو خارج YouTube — نُقل إلى «لا يمكن تشغيلها».';

  @override
  String get paisNaoConfirmouTente =>
      'تعذّر التأكد الآن (الشبكة أو حدّ YouTube). حاول الموافقة مجددًا بعد قليل.';

  @override
  String get paisEsteCanal => 'هذه القناة';

  @override
  String paisConfiancaLigada(Object nome) {
    return 'كل ما يصل من «$nome» سيذهب مباشرة إلى الأطفال بعد الفحص التقني. سترى هذه الفيديوهات في «الموافَق عليها» مع علامة «موافقة تلقائية».';
  }

  @override
  String paisConfiancaDesligada(Object nome) {
    return 'كل ما يصل من «$nome» سينتظرك مجددًا في «جديد القنوات».';
  }

  @override
  String get paisNadaCopiado =>
      'لا يوجد شيء منسوخ. انسخ الرابط في YouTube ثم اضغط «لصق».';

  @override
  String get paisNovosDosCanais => 'جديد القنوات';

  @override
  String get paisNovosDosCanaisExplicacao =>
      'وصلت من القنوات التي تتابعها. لا يظهر شيء للأطفال قبل موافقتك.';

  @override
  String get paisLiberar => 'موافقة';

  @override
  String get paisBloquear => 'حظر';

  @override
  String get paisAindaVerificando => 'لا يزال قيد التحقق';

  @override
  String get paisAindaVerificandoExplicacao =>
      'تعذّر التأكد الآن (الشبكة أو حدّ YouTube). هذا ليس رفضًا — يمكنك المحاولة مجددًا.';

  @override
  String get paisVerificarDeNovo => 'تحقق مجددًا';

  @override
  String get paisLiberados => 'الموافَق عليها';

  @override
  String get paisLiberadosVazio =>
      'لا شيء موافَق عليه بعد — الصق رابطًا في الأعلى.';

  @override
  String get paisLiberadosExplicacao =>
      'هذا ما يراه الأطفال. في «الفئات» تختار الرف الذي يظهر عليه كل فيديو في شاشتهم.';

  @override
  String get paisSeloLiberadoSozinho => 'موافقة تلقائية';

  @override
  String get paisCategorias => 'الفئات';

  @override
  String get paisNaoFoiPossivel => 'لا يمكن تشغيلها';

  @override
  String get paisNaoFoiPossivelExplicacao =>
      'لا تعمل هذه الفيديوهات خارج YouTube بقرار من ناشرها. ولا تظهر للأطفال.';

  @override
  String get paisCanaisVazio =>
      'الصق رابط قناة في المربع بالأعلى لمتابعتها. تصل الفيديوهات الجديدة إلى «بانتظار الموافقة».';

  @override
  String get paisCanaisExplicacao =>
      'تصل الفيديوهات الجديدة إلى «جديد القنوات» كلما فتحت هذه الشاشة — أو مباشرة إلى الأطفال إذا ضغطت «وافِق تلقائيًا». يعرض YouTube أحدث 15 فيديو فقط من كلٍّ منها — للفيديو القديم، الصق رابطه.';

  @override
  String get paisPlayStore => 'متجر Play';

  @override
  String get paisPlayStoreDetalhe => 'تنزيل تطبيقات جديدة';

  @override
  String get paisAjustesDoAndroid => 'إعدادات Android';

  @override
  String get paisAjustesDoAndroidDetalhe => 'Wi-Fi والحسابات والنظام';

  @override
  String get paisTodosOsApps => 'كل التطبيقات';

  @override
  String get paisTodosOsAppsDetalhe => 'التي لا يراها الطفل';

  @override
  String get paisNadaParaControlar => 'لا شيء للتحكم فيه على هذا الجهاز.';

  @override
  String get paisAppsNovos => 'تطبيقات جديدة';

  @override
  String get paisAppsNovosExplicacao =>
      'ثُبّتت على هذا الجهاز منذ زيارتك الأخيرة. لا يرى الطفل إلا ما تسمح له به.';

  @override
  String get paisDeixarEscondido => 'إبقاؤه مخفيًا';

  @override
  String paisLiberadoPara(Object nome) {
    return 'مسموح لـ $nome';
  }

  @override
  String paisLiberarPara(Object nome) {
    return 'اسمح لـ $nome';
  }

  @override
  String get paisRecebidos => 'المستلمة';

  @override
  String get paisRecebidosExplicacao =>
      'أرسلتها عبر «مشاركة». لا يظهر شيء للأطفال قبل موافقتك.';

  @override
  String get paisSeguir => 'متابعة';

  @override
  String get paisDescartar => 'تجاهل';

  @override
  String get paisAdicionarVideos => 'إضافة فيديوهات';

  @override
  String get paisColeLinksTv =>
      'الصق روابط YouTube — فيديو أو قناة أو قائمة تشغيل. يمكن لصق عدة روابط معًا، مفصولة بـ ; أو رابط في كل سطر.';

  @override
  String paisColeLinks(Object app) {
    return 'الصق روابط YouTube — فيديو أو قناة أو قائمة تشغيل، عدة روابط معًا. أو في تطبيق YouTube اضغط «مشاركة» واختر $app.';
  }

  @override
  String get paisAdicionar => 'إضافة';

  @override
  String get paisColar => 'لصق';

  @override
  String get paisPlaylist => 'قائمة تشغيل';

  @override
  String get paisCanal => 'قناة';

  @override
  String get paisFonteLiberaSozinho => 'يوافق تلقائيًا على ما يصل';

  @override
  String get paisFonteVoceRevisa => 'تراجع بنفسك ما يصل';

  @override
  String get paisRevisarAntes => 'المراجعة أولًا';

  @override
  String get paisLiberarSozinho => 'وافِق تلقائيًا';

  @override
  String get paisPararDeSeguir => 'إلغاء المتابعة';

  @override
  String get paisAindaNaoProcurado => 'لم يتم البحث بعد';

  @override
  String get paisProcuradoAgora => 'تم البحث الآن';

  @override
  String paisProcuradoHaMinutos(Object n) {
    return 'تم البحث قبل $n د';
  }

  @override
  String paisProcuradoHaHoras(Object n) {
    return 'تم البحث قبل $n س';
  }

  @override
  String paisProcuradoHaDias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تم البحث قبل $n يوم',
      many: 'تم البحث قبل $n يومًا',
      few: 'تم البحث قبل $n أيام',
      two: 'تم البحث قبل يومين',
      one: 'تم البحث قبل يوم',
    );
    return '$_temp0';
  }

  @override
  String get criancasPerfis => 'الملفات الشخصية';

  @override
  String get criancasTempoDeTela => 'وقت الشاشة';

  @override
  String get criancasTempoDeTelaDetalhe => 'الحد والمواعيد والاستراحات';

  @override
  String get criancasHistorico => 'السجل';

  @override
  String get criancasHistoricoDetalhe => 'ما شاهدوه';

  @override
  String get criancasGaleria => 'المعرض في السمات';

  @override
  String get criancasGaleriaLiberada => 'مسموح';

  @override
  String get criancasGaleriaBloqueada => 'محظور';

  @override
  String get criancasGaleriaLiberadaTexto =>
      'في شاشة السمات، يختار الطفل صورة من معرض هذا الجهاز لتكون خلفيته دون طلب رمز PIN.';

  @override
  String get criancasGaleriaBloqueadaTexto =>
      'في شاشة السمات، يتطلب استخدام صورة من المعرض رمز PIN الخاص بك. اسمح به ليختار الطفل بنفسه.';

  @override
  String get criancasBloquearGaleria => 'حظر المعرض';

  @override
  String get criancasLiberarGaleria => 'السماح بالمعرض';

  @override
  String get sincDriveEmDia => 'Google Drive محدّث.';

  @override
  String get sincDriveNaoSincronizou =>
      'لم تتم مزامنة Google Drive الآن: راجع بطاقته بالأسفل.';

  @override
  String get sincPareieNaAbaControle =>
      'لكي تستلم الأجهزة اللوحية فورًا، اقرنها من تبويب «التحكم».';

  @override
  String get sincAtualizarAparelhos => 'تحديث الأجهزة';

  @override
  String get sincAtualizarAparelhosTexto =>
      'يرسل الآن ما غيّرته هنا ويطلب من الأجهزة اللوحية القريبة جلبه فورًا. من دونه، تجلبه بنفسها خلال بضع دقائق.';

  @override
  String get sincAtualizando => 'جارٍ التحديث…';

  @override
  String get sincAtualizarAgora => 'حدّث الآن';

  @override
  String get sincGoogleDrive => 'Google Drive';

  @override
  String get sincIndisponivelAqui => 'غير متاح هنا';

  @override
  String get sincSemServicosDoGoogle =>
      'لا يحتوي هذا الجهاز على خدمات Google (مثل Fire TV). لنقل الكتالوج، استخدم الملف النصي.';

  @override
  String get sincArquivoDeTexto => 'ملف نصي (.txt)';

  @override
  String get sincArquivoDeTextoTexto =>
      'يدويًا ومن دون Google: يتحول الكتالوج إلى نص يمكنك نسخه أو حفظه أو إرساله عبر WhatsApp، ويتحقق منه الجهاز الآخر قبل حفظه. يصلح للتلفزيون. لا يُرسل رمز PIN معه.';

  @override
  String get sincEnviar => 'إرسال';

  @override
  String get sincReceber => 'استلام';

  @override
  String get senhaTrocada => 'تم تغيير الرمز. استخدم الجديد في المرة القادمة.';

  @override
  String get senhaContinua => 'يبقى الرمز كما هو.';

  @override
  String get ajustesLingua => 'اللغة';

  @override
  String get ajustesLinguaTexto =>
      'يتغيّر التطبيق كله فورًا، هنا وعلى شاشات الطفل. على هذا الجهاز فقط.';

  @override
  String get senhaDosPais => 'رمز PIN للوالدين';

  @override
  String get senhaDosPaisTexto =>
      'هو ما يقفل هذه المنطقة ويمنح وقت شاشة إضافيًا. إذا رآك أحد وأنت تكتبه، فغيّره.';

  @override
  String get senhaTrocar => 'تغيير الرمز';

  @override
  String get senhaComoFunciona => 'كيف يعمل';

  @override
  String get senhaComoFuncionaTexto =>
      'أين باب الوالدين، وكيف تضيف فيديوهات، وكيف ترسل فيديو من YouTube مباشرة إلى هنا.';

  @override
  String get senhaVerPassoAPasso => 'عرض الدليل خطوة بخطوة';

  @override
  String senhaSobreOApp(Object app) {
    return 'فقط الفيديوهات التي اخترتها. يبقى الكتالوج على هذا الجهاز، وإذا فعّلت المزامنة ففي Google Drive الخاص بك: لا حساب في $app، ولا خادم، ولا إعلانات. $app تطبيق مستقل لا علاقة له بـ YouTube أو Google.';
  }

  @override
  String controleNaoAchou(Object app) {
    return 'لم أجد الجهاز اللوحي. يجب أن يكون قريبًا، و$app مفتوحًا عليه، وعلى شبكة Wi-Fi نفسها (أو على نقطة اتصال هذا الهاتف).';
  }

  @override
  String get controleSemResposta =>
      'لم يستجب الجهاز اللوحي. اقترب وحاول مجددًا.';

  @override
  String get controleDesconhecido =>
      'لم يعد الجهاز اللوحي يتعرّف على هذا الهاتف. اقرنهما مجددًا.';

  @override
  String get controleRecusado =>
      'رفض الجهاز اللوحي الطلب. إذا تكرر ذلك، اقرنهما مجددًا.';

  @override
  String controleAvisoNaoAchou(Object nome, Object app) {
    return 'لم أجد «$nome» بالقرب (يجب أن يكون $app مفتوحًا عليه).';
  }

  @override
  String controleAvisoNaoRespondeu(Object nome) {
    return 'لم يستجب «$nome».';
  }

  @override
  String controleAvisoAtualizando(Object nome) {
    return '«$nome» قيد التحديث.';
  }

  @override
  String controleAvisoSemDrive(Object nome) {
    return '«$nome» غير متصل بـ Google Drive: فعّله من تبويب «المزامنة» في منطقة الوالدين على ذلك الجهاز.';
  }

  @override
  String controleAvisoVersaoVelha(Object nome, Object app) {
    return 'يحتاج «$nome» إلى الإصدار الجديد من $app.';
  }

  @override
  String get controleNenhumTablet =>
      'لا يوجد بعد. اقرن الجهاز اللوحي للطفل مرة واحدة وسيظهر زر الإيقاف هنا.';

  @override
  String get controleParearTablet => 'اقتران جهاز لوحي';

  @override
  String get controleQuemControla => 'من يتحكم في هذا الجهاز';

  @override
  String get controleCelularPode =>
      'يمكنه إيقاف هذا الجهاز مؤقتًا وتغيير مستوى صوته الأقصى.';

  @override
  String get controleEsquecer => 'نسيان';

  @override
  String get controleNinguem =>
      'لا أحد. افعل ذلك على الجهاز اللوحي للطفل وهاتفك بجانبه.';

  @override
  String get controleDeixarCelularControlar =>
      'السماح لهاتف بالتحكم في هذا الجهاز';

  @override
  String get controleProcurandoTablet => 'جارٍ البحث عن الجهاز اللوحي…';

  @override
  String get controleSemNoticias => 'لا جديد.';

  @override
  String get controlePausado => 'متوقف مؤقتًا';

  @override
  String get controleLiberado => 'يعمل';

  @override
  String get controleVolumeSemLimite => 'الصوت بلا حد';

  @override
  String controleVolumeAte(Object volume) {
    return 'الصوت حتى $volume%';
  }

  @override
  String get controleProcurar => 'بحث';

  @override
  String get controlePausar => 'إيقاف مؤقت';

  @override
  String get controleSemLimite => 'بلا حد';

  @override
  String get controleLimitar => 'تحديد';

  @override
  String get controleTirarLimite => 'إزالة الحد';

  @override
  String get controleAtualizarVideos => 'تحديث الفيديوهات';

  @override
  String get controlePareamentoNaoConfirmado =>
      'لم يتم تأكيد الاقتران على الجهاز اللوحي.';

  @override
  String get controleConfiraNumero =>
      'تأكد من أن الجهاز اللوحي يعرض الرقم نفسه، ثم اضغط «الرقمان متطابقان» على الجهاز اللوحي.';

  @override
  String get controleNumeroOutro =>
      'إذا كان الرقم مختلفًا، اضغط «غير متطابقين» على الجهاز اللوحي: قد يكون هناك من يتدخل في الاتصال.';

  @override
  String get controleNoTabletAbra =>
      'على الجهاز اللوحي للطفل، افتح منطقة الوالدين ← التحكم ← «السماح لهاتف بالتحكم في هذا الجهاز». سيظهر هنا.';

  @override
  String get controleProcurando => 'جارٍ البحث…';

  @override
  String get controleNenhumEsperando => 'لا يوجد جهاز لوحي ينتظر بالقرب.';

  @override
  String get controleProcurarDeNovo => 'ابحث مجددًا';

  @override
  String get controleDeixarCelular => 'السماح لهاتف بالتحكم';

  @override
  String get controleObedece => 'تم! أصبح هذا الجهاز يستجيب للهاتف المقترن.';

  @override
  String get controleNenhumPareou => 'لم يقترن أي هاتف في الوقت المحدد.';

  @override
  String get controleEsperarDeNovo => 'انتظر مجددًا';

  @override
  String get controleNoCelularAbra =>
      'على هاتفك، افتح منطقة الوالدين ← التحكم ← «اقتران جهاز لوحي» واختر هذا الجهاز. يجب أن يكون الجهازان قريبين، على شبكة Wi-Fi نفسها أو مع اتصال هذا الجهاز بنقطة اتصال الهاتف.';

  @override
  String get controleEsperandoCelular => 'في انتظار الهاتف…';

  @override
  String controleQuerControlar(Object nome) {
    return 'يريد «$nome» التحكم في هذا الجهاز. هل الرقم أدناه هو نفسه الظاهر على الهاتف؟';
  }

  @override
  String get controleNumerosBatem => 'الرقمان متطابقان';

  @override
  String get controleNaoBatem => 'غير متطابقين';

  @override
  String get protecaoVoltouTelaInicial =>
      'عاد الجهاز إلى الشاشة الرئيسية السابقة.';

  @override
  String protecaoTelaInicialRecusada(Object app) {
    return 'لا تزال الشاشة الرئيسية هي السابقة. لاستخدام $app، اضغط مجددًا وأكّد سؤال Android.';
  }

  @override
  String protecaoTelaInicialAjustes(Object app) {
    return 'اختر $app من قائمة الشاشات الرئيسية في Android ثم عُد إلى هنا.';
  }

  @override
  String protecaoTelaInicialTravado(Object app) {
    return 'عندما يكون $app مثبّتًا على الشاشة، لا يسمح Android بتغيير الشاشة الرئيسية. أوقف القفل أولًا.';
  }

  @override
  String get protecaoTelaInicialIndisponivel =>
      'لم يسمح هذا الجهاز بتغيير الشاشة الرئيسية.';

  @override
  String get protecaoTravarAgora => 'اقفل الآن';

  @override
  String get protecaoSemSenhaDeTela =>
      'تنبيه: لا يوجد قفل شاشة على هذا الجهاز، لذا يمكن لأي شخص فك القفل بالضغط مطولًا على «رجوع» و«نظرة عامة» (أو بالسحب من الأسفل للأعلى مع الإمساك). أنشئ قفل شاشة من إعدادات Android.';

  @override
  String get protecaoPedeSenhaParaSoltar =>
      'لفك القفل، يطلب Android قفل شاشة الجهاز — حتى عند إيقاف القفل من هنا.';

  @override
  String get protecaoFaltaUmPasso =>
      'بقيت خطوة: في إعدادات Android ابحث عن «تثبيت التطبيق» وفعّل خيار طلب رقم PIN قبل إلغاء التثبيت. من دونه، الضغط مطولًا على «رجوع» و«نظرة عامة» يفك القفل بلا كلمة مرور.';

  @override
  String get protecaoConfiraFixacao =>
      'تحقق في إعدادات Android، ضمن «تثبيت التطبيق»، من أن خيار طلب رقم PIN قبل إلغاء التثبيت مفعّل. هذا ما يمنع الطفل من فك القفل بنفسه.';

  @override
  String get protecaoLigada => 'مفعّلة';

  @override
  String get protecaoDesligada => 'متوقفة';

  @override
  String get protecaoPararDeUsar => 'إيقاف الاستخدام';

  @override
  String get protecaoUsarComoTelaInicial => 'استخدامه كشاشة رئيسية';

  @override
  String protecaoAppsBarrados(Object app) {
    return 'التطبيقات التي لم تسمح بها تبقى محظورة: إذا وصل الطفل إلى أحدها — متجر Play الذي فتحه إعلان، أو إعدادات Android من لوحة الإشعارات — يعود $app فورًا. لا يُفتح متجر Play إلا من منطقة الوالدين.';
  }

  @override
  String protecaoFaltaAcessoAoUso(Object app) {
    return 'بقيت خطوة واحدة لحظر التطبيقات التي لم تسمح بها، مثل متجر Play الذي يفتحه إعلان: يحتاج $app إلى معرفة التطبيق الظاهر على الشاشة. اضغط «السماح» وفعّل $app في القائمة التي تظهر.';
  }

  @override
  String get protecaoPermitir => 'السماح';

  @override
  String get protecaoFaltaPermitir => 'يحتاج إلى إذن';

  @override
  String get protecaoAntesDeLigar =>
      'على جهاز الطفل، لا على جهازك. قبل التفعيل: أوقف المساعد الصوتي في إعدادات Android لأنه يفتح التطبيقات بالصوت، واطلب كلمة مرور للمشتريات في متجر Play.';

  @override
  String get protecaoOuvidos => 'حماية الأذنين';

  @override
  String protecaoAte(Object limite) {
    return 'حتى $limite%';
  }

  @override
  String get protecaoVolumeSemLimiteTexto =>
      'اختر الحد الأقصى للصوت في الفيديوهات. تتوقف أزرار الصوت عنده مهما ضغط الطفل، ويُحفظ الحد على هذا الجهاز.';

  @override
  String get protecaoVolumeComLimiteTexto =>
      'في الفيديوهات، تتوقف أزرار الصوت عند الحد المحدد مهما ضغط الطفل. اضغط على شريط لتغييره.';

  @override
  String get protecaoLimitarVolume => 'تحديد الصوت';

  @override
  String protecaoSemSair(Object app) {
    return 'من دون الخروج من $app';
  }

  @override
  String get protecaoTravadoAgora => 'مقفل الآن';

  @override
  String get protecaoSoltoAgora => 'غير مقفل الآن';

  @override
  String protecaoTravaDesligadaTexto(Object app) {
    return 'لا يستطيع الطفل الخروج من التطبيق بنفسه: يتوقف زرا الصفحة الرئيسية والتطبيقات الأخيرة عن العمل. في كل مرة يُفتح فيها $app، يسأل Android إن كان يمكنه تثبيت الشاشة، ويؤكد شخص بالغ.';
  }

  @override
  String protecaoTravaTravadaTexto(Object app) {
    return 'لا يستطيع الطفل الخروج من التطبيق بنفسه. في كل مرة يُفتح فيها $app، يسأل Android إن كان يمكنه تثبيت الشاشة: أكّد قبل تسليم الجهاز.';
  }

  @override
  String get protecaoTravaSoltaTexto =>
      'القفل مفعّل، لكن التطبيق غير مثبّت الآن. سيطلب التثبيت في المرة القادمة التي يُفتح فيها.';

  @override
  String get protecaoDesligarTrava => 'إيقاف القفل';

  @override
  String get protecaoLigarTrava => 'تفعيل القفل';

  @override
  String get protecaoTravaRapida => 'القفل السريع';

  @override
  String protecaoTravaRapidaLigadaTexto(Object app) {
    return 'في شاشة «من سيشاهد اليوم؟»، اضغط مطولًا على قفل «الوالدين» لمدة ثانية: تمتلئ حلقة حوله ويُقفل $app فورًا. وعندما يكون مقفلًا، تطلب الحركة نفسها رمز PIN وتفتحه.';
  }

  @override
  String protecaoTravaRapidaDesligadaTexto(Object app) {
    return 'اقفل $app دون فتح الإعدادات: اضغط مطولًا على قفل «الوالدين» لمدة ثانية. ولفتحه، الحركة نفسها ورمز PIN.';
  }

  @override
  String get protecaoDesligarAtalho => 'إيقاف الاختصار';

  @override
  String get protecaoLigarAtalho => 'تفعيل الاختصار';

  @override
  String protecaoMesmaTrava(Object app) {
    return 'إنه القفل نفسه في «من دون الخروج من $app». لا يزال Android يسأل إن كان يمكنه تثبيت الشاشة: أكّد قبل تسليم الجهاز.';
  }

  @override
  String get protecaoAppsDaCrianca => 'تطبيقات الطفل';

  @override
  String get protecaoBarra => 'شريط Android';

  @override
  String get protecaoBarraEscondidaTexto =>
      'يبقى شريط Android مخفيًا في التطبيق كله. اسحب من حافة الشاشة ليظهر للحظة.';

  @override
  String get protecaoBarraVisivelTexto =>
      'يظهر شريط Android في الأعلى والأسفل، إلا أثناء الفيديوهات.';

  @override
  String get protecaoMostrarBarra => 'إظهار شريط Android';

  @override
  String get protecaoEsconderBarra => 'إخفاء شريط Android';

  @override
  String protecaoLimiteDoVolume(Object limite) {
    return 'حد الصوت: $limite%';
  }

  @override
  String get protecaoFoneDeOuvido => 'مع سماعات الرأس يُطبّق حد أقل.';

  @override
  String get comumCancelar => 'إلغاء';

  @override
  String comumListaDe2(Object a, Object b) {
    return '$a و$b';
  }

  @override
  String comumListaDe3(Object a, Object b, Object c) {
    return '$a و$b و$c';
  }

  @override
  String get protecaoNomeTelaInicial => 'الشاشة الرئيسية';

  @override
  String get protecaoNomeTrava => 'القفل';

  @override
  String get protecaoNomeVolume => 'الصوت';

  @override
  String get protecaoTudoLigado => 'الكل مفعّل';

  @override
  String protecaoLigadasDe(Object ligadas, Object total) {
    return '$ligadas من $total مفعّلة';
  }

  @override
  String get protecaoSubtituloNenhuma => 'للجهاز الذي يستخدمه الطفل';

  @override
  String get protecaoSubtituloTodas => 'كل شيء مفعّل على هذا الجهاز';

  @override
  String protecaoSubtituloAlgumas(Object ligadas, Object total) {
    return '$ligadas من $total من وسائل الحماية مفعّلة';
  }

  @override
  String get trocaCopiado =>
      'تم النسخ. الصقه في منطقة الوالدين على الجهاز الآخر.';

  @override
  String trocaParteCopiada(Object parte) {
    return 'تم نسخ الجزء $parte. الصقه هناك قبل أن تعود لأخذ الجزء التالي.';
  }

  @override
  String trocaNaoSalvou(Object erro) {
    return 'تعذّر حفظ الملف ($erro). لا يزال النسخ واللصق يعمل.';
  }

  @override
  String trocaSalvo(Object arquivo, Object caminho) {
    return 'تم الحفظ: $arquivo. على الجهاز الآخر، افتح «استلام» واختر الملف. من الكمبيوتر: adb pull $caminho';
  }

  @override
  String trocaParteRecebida(Object parte, Object total, Object faltando) {
    return 'تم استلام الجزء $parte من $total. بقي لصق: $faltando.';
  }

  @override
  String trocaParteRecebidaRepetida(
    Object parte,
    Object total,
    Object faltando,
  ) {
    return 'تم استلام الجزء $parte من $total (وصل من قبل). بقي لصق: $faltando.';
  }

  @override
  String trocaArquivoEhParte(Object arquivo, Object parte, Object total) {
    return '$arquivo هو الجزء $parte من $total فقط — الأجزاء مخصصة للصق على التلفزيون. استخدم الملف الذي ينشئه «حفظ الملف»، فهو كامل.';
  }

  @override
  String get trocaArquivoDescartado => 'تم تجاهل الملف. لم يُحفظ شيء.';

  @override
  String get trocaColagemDescartada => 'تم تجاهل النص الملصق. لم يُحفظ شيء.';

  @override
  String get trocaNadaMudou =>
      'لم يتغير شيء: هذا الجهاز محدّث بالفعل بهذا الملف.';

  @override
  String trocaItensEntraram(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تم. دخل $n عنصر إلى كتالوج هذا الجهاز.',
      many: 'تم. دخل $n عنصرًا إلى كتالوج هذا الجهاز.',
      few: 'تم. دخلت $n عناصر إلى كتالوج هذا الجهاز.',
      two: 'تم. دخل عنصران إلى كتالوج هذا الجهاز.',
      one: 'تم. دخل عنصر واحد إلى كتالوج هذا الجهاز.',
    );
    return '$_temp0';
  }

  @override
  String get trocaEnviarParaOutro => 'إرسال إلى جهاز آخر';

  @override
  String get trocaVaiNesteTexto => 'يُرسل في هذا النص';

  @override
  String get trocaCopieECole =>
      'انسخ النص والصقه في منطقة الوالدين على الجهاز الآخر.';

  @override
  String trocaCatalogoGrande(Object n) {
    return 'الكتالوج كبير، لذا خرج في $n أجزاء. انسخ والصق جزءًا واحدًا في كل مرة — وسيخبرك الجهاز الآخر بما تبقى.';
  }

  @override
  String get trocaCopiarTexto => 'نسخ النص';

  @override
  String trocaCopiarParte(Object parte, Object total) {
    return 'نسخ الجزء $parte من $total';
  }

  @override
  String get trocaProximaParte => 'الجزء التالي';

  @override
  String get trocaSalvarArquivo => 'حفظ الملف';

  @override
  String get trocaReceberDeOutro => 'استلام من جهاز آخر';

  @override
  String get trocaColeAqui =>
      'الصق هنا النص الذي أنشأه الجهاز الآخر. على التلفزيون، افتح الحقل وامسح رمز QR بالهاتف: يمكنك اللصق من هناك.';

  @override
  String get trocaColarCatalogo => 'لصق الكتالوج';

  @override
  String get trocaConferir => 'تحقّق';

  @override
  String get trocaImportar => 'استيراد';

  @override
  String get trocaIstoVaiEntrar => 'هذا ما سيدخل إلى هذا الجهاز';

  @override
  String trocaLinhasDeFora(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'بقي $n من الأسطر خارجًا:',
      two: 'بقي سطران خارجًا:',
      one: 'بقي سطر واحد خارجًا:',
    );
    return '$_temp0';
  }

  @override
  String trocaEMais(Object n) {
    return 'و$n أخرى…';
  }

  @override
  String get trocaOuAbraArquivo => 'أو افتح ملفًا من هذا الجهاز';

  @override
  String trocaNenhumArquivo(Object pasta) {
    return 'لا توجد ملفات بعد. من الكمبيوتر: adb push burrow-YYYY-MM-DD.txt $pasta/';
  }

  @override
  String trocaBytes(Object n) {
    return '$n بايت';
  }

  @override
  String get trocaArquivoDeTexto => 'ملف نصي';

  @override
  String get trocaNadaAinda => 'لا شيء بعد.';

  @override
  String get comumAgoraNao => 'ليس الآن';

  @override
  String get driveNadaMudou => 'لم يتغير شيء: لا يزال هذا الجهاز بلا مزامنة.';

  @override
  String get driveDesconectado =>
      'تم قطع الاتصال. يبقى كتالوج هذا الجهاز وكتالوج Drive كما كانا؛ وتستمر الأجهزة الأخرى في المزامنة.';

  @override
  String driveExplicacao(Object app) {
    return 'يتزامن تلقائيًا: ما توافق عليه في هاتفك يظهر على الجهاز اللوحي للطفل خلال دقائق. يُحفظ في مجلد مخفي في Google Drive الخاص بك لا يفتحه إلا $app. لا يُرسل رمز PIN معه.';
  }

  @override
  String get driveConectando => 'جارٍ الاتصال…';

  @override
  String get driveConectar => 'الاتصال بـ Google';

  @override
  String get drivePrecisaDeVoce => 'يحتاج إليك';

  @override
  String get driveLigado => 'مفعّل';

  @override
  String get driveComProblema => 'توجد مشكلة';

  @override
  String get driveConectarDeNovo => 'اتصل مجددًا';

  @override
  String get driveDesconectar => 'قطع الاتصال';

  @override
  String get driveConecteOsOutros =>
      'اربط الأجهزة الأخرى بالحساب نفسه. لا يحتوي Fire TV على خدمات Google: استخدم له الملف النصي بالأسفل.';

  @override
  String get driveJaTemCatalogo => 'يوجد كتالوج في Drive بالفعل';

  @override
  String driveJuntarPergunta(Object email, Object app) {
    return 'يحتفظ الحساب $email بكتالوج من $app بالفعل. هل تدمجه مع كتالوج هذا الجهاز؟ ما يوجد هنا فقط يُرفع إلى Drive، وما يوجد هناك فقط يصل إلى هنا، ولا يُحذف شيء.';
  }

  @override
  String driveJuntarPerguntaGravado(Object email, Object app, Object quando) {
    return 'يحتفظ الحساب $email بكتالوج من $app بالفعل، محفوظ $quando. هل تدمجه مع كتالوج هذا الجهاز؟ ما يوجد هنا فقط يُرفع إلى Drive، وما يوجد هناك فقط يصل إلى هنا، ولا يُحذف شيء.';
  }

  @override
  String get driveJuntar => 'دمج';

  @override
  String driveConectadoComo(Object email) {
    return 'متصل باسم $email.';
  }

  @override
  String get driveSincronizando => 'جارٍ المزامنة…';

  @override
  String driveEmDia(Object quando) {
    return 'محدّث $quando.';
  }

  @override
  String driveSemInternet(Object app) {
    return 'لا يوجد اتصال بالإنترنت الآن؛ سيحاول $app مجددًا تلقائيًا.';
  }

  @override
  String get driveReconectar =>
      'طلبت Google الاتصال مجددًا. حتى ذلك الحين، لن يستلم هذا الجهاز أي تغييرات ولن يرسلها.';

  @override
  String driveContaDiferente(Object email) {
    return 'ردّت Google بحساب آخر غير $email. اتصل مجددًا واختر ذلك الحساب.';
  }

  @override
  String get driveCheio =>
      'لا توجد مساحة في Google Drive الخاص بك. حرّر بعض المساحة واضغط «حدّث الآن».';

  @override
  String driveLimite(Object app) {
    return 'طلبت Google استراحة؛ سيحاول $app مجددًا بعد بضع دقائق.';
  }

  @override
  String driveAtualizarApp(Object app) {
    return 'يستخدم جهاز آخر إصدارًا أحدث من $app. حدّث التطبيق على هذا الجهاز لمواصلة المزامنة.';
  }

  @override
  String driveFalha(Object app) {
    return 'تعذّرت المزامنة الآن. سيحاول $app مجددًا بعد بضع دقائق.';
  }

  @override
  String driveFalhaDetalhe(Object detalhe, Object app) {
    return 'تعذّرت المزامنة الآن ($detalhe). سيحاول $app مجددًا بعد بضع دقائق.';
  }

  @override
  String driveRecusouApp(Object app) {
    return 'رفضت Google هذا التطبيق (إعداد $app في Google Cloud غير موجود). لم يُرسل شيء.';
  }

  @override
  String get driveConexaoNaoTerminou =>
      'لم يكتمل الاتصال بـ Google، ولم يُرسل شيء. اضغط «الاتصال بـ Google» للمحاولة مجددًا.';

  @override
  String get driveSemInternetTente =>
      'لا يوجد اتصال بالإنترنت الآن. اربط الجهاز بالإنترنت وحاول مجددًا.';

  @override
  String driveCatalogoMaisNovo(Object app) {
    return 'جاء الكتالوج في Drive من إصدار أحدث من $app. حدّث التطبيق وحاول مجددًا.';
  }

  @override
  String get driveCheioTente =>
      'لا توجد مساحة في Google Drive الخاص بك. حرّر بعض المساحة وحاول مجددًا.';

  @override
  String get driveNaoDeuParaFalar =>
      'تعذّر الاتصال بـ Google Drive الآن. حاول مجددًا.';

  @override
  String driveQuandoHoje(Object hora) {
    return 'الساعة $hora';
  }

  @override
  String driveQuandoOutroDia(Object dia, Object mes, Object hora) {
    return 'يوم $dia/$mes الساعة $hora';
  }

  @override
  String get comumVoltar => 'رجوع';

  @override
  String comumDiaEMes(Object dia, Object mes) {
    return '$dia/$mes';
  }

  @override
  String get diaDomingo => 'الأحد';

  @override
  String get diaSegunda => 'الاثنين';

  @override
  String get diaTerca => 'الثلاثاء';

  @override
  String get diaQuarta => 'الأربعاء';

  @override
  String get diaQuinta => 'الخميس';

  @override
  String get diaSexta => 'الجمعة';

  @override
  String get diaSabado => 'السبت';

  @override
  String get diaSiglaDomingo => 'أحد';

  @override
  String get diaSiglaSegunda => 'اثنين';

  @override
  String get diaSiglaTerca => 'ثلاثاء';

  @override
  String get diaSiglaQuarta => 'أربعاء';

  @override
  String get diaSiglaQuinta => 'خميس';

  @override
  String get diaSiglaSexta => 'جمعة';

  @override
  String get diaSiglaSabado => 'سبت';

  @override
  String get homeSeloVoltou => 'عاد!';

  @override
  String get rodizioPrateleiraTrocada => 'تم تبديل الرف.';

  @override
  String rodizioTitulo(Object categoria) {
    return 'التناوب — $categoria';
  }

  @override
  String rodizioExplicacao(Object etiqueta) {
    return 'عدد قليل من الفيديوهات معروض في كل مرة. ترتاح البقية وتعود بعد أسابيع مع علامة «$etiqueta» — مثل تدوير الألعاب.';
  }

  @override
  String get rodizioMostrarPoucos => 'عرض عدد قليل في كل مرة';

  @override
  String get rodizioQuantosAVista => 'كم فيديو معروض';

  @override
  String get rodizioTrocarToda => 'التبديل كل';

  @override
  String rodizioResumoGirando(
    Object aVista,
    Object guardados,
    Object dia,
    Object data,
  ) {
    return '$aVista على الرف هذا الأسبوع · $guardados محفوظة · التبديل التالي $dia، $data';
  }

  @override
  String rodizioResumoParado(int n, Object porVez) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'يوجد $n من الفيديوهات الموافَق عليها — يبدأ التناوب عندما يتجاوز العدد $porVez.',
      one:
          'يوجد فيديو واحد موافَق عليه — يبدأ التناوب عندما يتجاوز العدد $porVez.',
    );
    return '$_temp0';
  }

  @override
  String get rodizioTrocarAgora => 'بدّل الآن';

  @override
  String get rodizioCategoriaVazia => 'لا تحتوي هذه الفئة على فيديوهات بعد.';

  @override
  String get rodizioNaoLiberado => 'غير موافَق عليه — خارج التناوب';

  @override
  String get rodizioAVista => 'معروض';

  @override
  String get rodizioVoltouEstaSemana => 'عاد هذا الأسبوع';

  @override
  String get rodizioNovo => 'جديد، معروض لبضعة أيام';

  @override
  String get rodizioGuardadoProximaTroca => 'محفوظ — يعود في التبديل التالي';

  @override
  String rodizioGuardadoSemanas(Object semanas) {
    return 'محفوظ — يعود بعد $semanas أسابيع';
  }

  @override
  String get rodizioGuardado => 'محفوظ';

  @override
  String get tempoNenhumPerfil =>
      'لا توجد ملفات شخصية بعد. أنشئ واحدًا في «الملفات الشخصية» لتحديد وقته.';

  @override
  String get tempoExplicacao =>
      'يُحتسب الوقت فقط أثناء تشغيل الفيديو فعلًا — الإيقاف المؤقت والقوائم لا تُحتسب. قبل الانتهاء بدقيقتين يظهر تنبيه فوق الفيديو؛ وعند الانتهاء يتوقف فورًا ولا يعود إلا برمز PIN. الاستراحة بعد عدة فيديوهات لا تقفل شيئًا: إنها فقط تُنهي السلسلة وتعيد الطفل إلى الشاشة الرئيسية.';

  @override
  String get tempoPorDia => 'في اليوم';

  @override
  String tempoMinutos(Object n) {
    return '$n د';
  }

  @override
  String get tempoHorario => 'المواعيد';

  @override
  String get tempoTirarHorario => 'إزالة المواعيد';

  @override
  String get tempoPorHorario => 'تحديد المواعيد';

  @override
  String get tempoComeca => 'يبدأ';

  @override
  String get tempoTermina => 'ينتهي';

  @override
  String tempoHora(Object hora) {
    return '$hora:00';
  }

  @override
  String tempoAtravessaMeiaNoite(Object inicio, Object fim) {
    return 'هذه الفترة تتجاوز منتصف الليل: من $inicio:00 حتى $fim:00 من اليوم التالي.';
  }

  @override
  String get tempoPausaApos => 'استراحة بعد';

  @override
  String tempoVideos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فيديو',
      few: '$n فيديوهات',
      two: 'فيديوهان',
      one: 'فيديو واحد',
    );
    return '$_temp0';
  }

  @override
  String tempoAssistiuHoje(Object usados) {
    return 'شاهد $usados د اليوم';
  }

  @override
  String tempoUsouHoje(Object usados) {
    return 'استخدم $usados د اليوم';
  }

  @override
  String tempoAssistiuDeHoje(Object usados, Object total) {
    return 'شاهد $usados من $total د اليوم';
  }

  @override
  String tempoUsouDeHoje(Object usados, Object total) {
    return 'استخدم $usados من $total د اليوم';
  }

  @override
  String tempoEmJogos(Object n) {
    return '($n في الألعاب)';
  }

  @override
  String tempoExtrasLiberados(Object n) {
    return '+$n د إضافية';
  }

  @override
  String get historicoNenhumPerfil =>
      'لا توجد ملفات شخصية بعد. أنشئ واحدًا في «الملفات الشخصية».';

  @override
  String get historicoNadaAssistido =>
      'لم تتم مشاهدة شيء على هذا الجهاز في آخر 7 أيام.';

  @override
  String get historicoSoNesteAparelho =>
      'يعرض فقط ما شوهد على هذا الجهاز. لا يُرسل السجل مع الملف النصي.';

  @override
  String get historicoHoje => 'اليوم';

  @override
  String get historicoOntem => 'أمس';

  @override
  String historicoDiaDaSemana(Object dia, Object data) {
    return '$dia، $data';
  }

  @override
  String get historicoMenosDeUmMinuto => 'أقل من دقيقة';

  @override
  String historicoHorasEMinutos(Object h, Object m) {
    return '$h س $m د';
  }

  @override
  String get historicoAteOFim => 'حتى النهاية';

  @override
  String get historicoBloqueadoDepois => 'حُظر بعد ذلك';

  @override
  String get seletorBotaoPais => 'الوالدان';

  @override
  String get tutorialPinCriado => 'تم إنشاء رمز PIN!';

  @override
  String get tutorialPinCriadoTexto =>
      'به تعود إلى هنا. من دون رمز PIN، لا يدخل أحد.';

  @override
  String get tutorialAreaTrancada =>
      'منطقة الوالدين مقفلة برمز PIN. من دونه، لا يدخل أحد.';

  @override
  String tutorialProcurePais(Object pais) {
    return 'ابحث عن «$pais» في شاشة اختيار الملف الشخصي';
  }

  @override
  String get tutorialProcurePaisTexto =>
      'يوجد بجانب ملفات الأطفال الشخصية. على التلفزيون، انتقل إليه بالأسهم واضغط OK.';

  @override
  String get tutorialDigiteOPinCriado => 'أدخل رمز PIN الذي أنشأته للتو';

  @override
  String get tutorialDigiteOPin => 'أدخل رمز PIN';

  @override
  String get tutorialPortaVisivel =>
      'الباب ظاهر عمدًا لتجده من بعيد. ما يقفله هو رمز PIN.';

  @override
  String get tutorialColeOsLinks => 'في الداخل، الصق روابط الفيديوهات';

  @override
  String get tutorialColeOsLinksTexto =>
      'يمكنك لصق عدة روابط معًا، مفصولة بفاصلة منقوطة ( ; ) أو رابط في كل سطر. يتحقق التطبيق بنفسه من أن كل فيديو يعمل ويوافق عليه للأطفال.';

  @override
  String get tutorialCompartilhe => 'وجدت فيديو جيدًا على YouTube؟ شاركه';

  @override
  String tutorialCompartilheTexto(Object app) {
    return 'اضغط «مشاركة» واختر $app. ينتظر الرابط في «المستلمة» ولا يظهر للأطفال إلا بعد موافقتك.';
  }

  @override
  String get tutorialAProvaDeCrianca => 'اجعل الجهاز محميًا من عبث الأطفال';

  @override
  String tutorialAProvaDeCriancaTexto(Object app) {
    return 'في منطقة الوالدين، تبويب «هذا الجهاز»: يصبح $app الشاشة الرئيسية، ويقفل الخروج من التطبيق، ويضع حدًّا للصوت. هذا لجهاز الطفل، لا لجهازك.';
  }

  @override
  String get tutorialEntendi => 'فهمت';

  @override
  String get categoriasDesteVideo => 'فئات هذا الفيديو';

  @override
  String get categoriasNenhuma => 'لا توجد فئات بعد. أنشئ أولها في الأعلى.';

  @override
  String get categoriasNova => 'فئة جديدة';

  @override
  String get categoriasNomeDica => 'الاسم (مثلًا: موسيقى)';

  @override
  String get categoriasCriar => 'إنشاء';

  @override
  String get categoriasVazia => 'فارغة';

  @override
  String categoriasRodizioPorVez(Object n) {
    return 'تناوب $n في كل مرة';
  }

  @override
  String get categoriasTirar => 'إزالة';

  @override
  String get categoriasPorAqui => 'ضعه هنا';

  @override
  String get categoriasRodizio => 'التناوب';

  @override
  String get categoriasRemover => 'حذف';

  @override
  String get perfisEscrevaONome => 'اكتب اسم الطفل قبل الإنشاء.';

  @override
  String get perfisNenhum => 'لا توجد ملفات شخصية بعد. أنشئ أولها في الأعلى.';

  @override
  String get perfisRemoverExplicacao =>
      'الحذف يزيل الملف الشخصي من شاشة الاختيار. وتبقى الفيديوهات الموافَق عليها متاحة للملفات الأخرى.';

  @override
  String get perfisNovo => 'ملف شخصي جديد';

  @override
  String get perfisNomeDaCrianca => 'اسم الطفل';

  @override
  String get perfisCor => 'اللون';

  @override
  String get perfisTemCerteza => 'هل أنت متأكد؟';

  @override
  String get perfisSimRemover => 'نعم، احذف';

  @override
  String get seletorPinMaisTempo => 'رمز PIN لمنح وقت إضافي';

  @override
  String get seletorNenhumPerfil => 'لا توجد ملفات شخصية بعد';

  @override
  String get seletorQuemVaiAssistir => 'من سيشاهد اليوم؟';

  @override
  String seletorResponsavel(Object pais) {
    return 'للكبار: اضغط على القفل ($pais) لإضافة فيديوهات وإنشاء الملفات الشخصية. ستنشئ رمز PIN في المرة الأولى.';
  }

  @override
  String get bloqueioForaDoDia => 'اليوم ليس يوم مشاهدة';

  @override
  String get bloqueioForaDaJanela => 'ليس هذا وقت المشاهدة';

  @override
  String get bloqueioAcabouOTempo => 'انتهى وقت اليوم';

  @override
  String bloqueioVoltaNoDia(Object nome) {
    return 'يمكن لـ$nome العودة في اليوم المتفق عليه.';
  }

  @override
  String bloqueioVoltaNoHorario(Object nome) {
    return 'يمكن لـ$nome العودة في الوقت المتفق عليه.';
  }

  @override
  String bloqueioJaAssistiuTudo(Object nome) {
    return 'شاهد $nome كل ما يمكن مشاهدته اليوم.';
  }

  @override
  String get bloqueioMaisTempo => 'وقت إضافي';

  @override
  String get homeJogos => 'الألعاب';

  @override
  String get homeCameraEFotos => 'الكاميرا والصور';

  @override
  String get homeBuscar => 'بحث';

  @override
  String get homeTemas => 'السمات';

  @override
  String get homeProcurarDica => 'ابحث عن رسوم متحركة، أغانٍ...';

  @override
  String get homeFecharBusca => 'إغلاق البحث';

  @override
  String get homeNadaEncontrado => 'لم نجد شيئًا — جرّب البحث عن شيء آخر!';

  @override
  String get homeResultados => 'النتائج';

  @override
  String get homeContinuarAssistindo => 'تابع المشاهدة';

  @override
  String get homeEscolhidosPraVoce => 'مختارة لك';

  @override
  String get homeSemVideo => 'لا توجد فيديوهات هنا بعد.';

  @override
  String get homePecaAdicionar => 'اطلب من شخص كبير إضافتها!';

  @override
  String get homeFotos => 'الصور';

  @override
  String appsExplicacao(Object fotos, Object jogos, Object app) {
    return 'تظهر التطبيقات المحددة في شاشة الطفل: الكاميرا والمعرض في «$fotos»، والبقية في «$jogos». تُفتح فوق $app، ويعيد زر الصفحة الرئيسية الطفل إليه. ينطبق الاختيار على هذا الجهاز فقط.';
  }

  @override
  String appsTravaLigada(Object app) {
    return 'القفل في $app مفعّل: معه لا يسمح Android بفتح تطبيق آخر، وتبقى التطبيقات مخفية عن الطفل حتى توقف القفل من الإعدادات.';
  }

  @override
  String get appsNenhumPerfil =>
      'لا توجد ملفات شخصية بعد. أنشئ واحدًا في «الملفات الشخصية» لاختيار تطبيقاته.';

  @override
  String get appsNenhumApp =>
      'لم أجد تطبيقات على هذا الجهاز غير التي يستخدمها الوالدان فقط، مثل متجر Play وإعدادات Android.';

  @override
  String appsEm(Object secao) {
    return 'في $secao';
  }

  @override
  String get appsEscondido => 'مخفي';

  @override
  String get temaArcoIris => 'قوس قزح';

  @override
  String get temaGatinhos => 'قطط صغيرة';

  @override
  String get temaCachorrinhos => 'جراء صغيرة';

  @override
  String get temaBosque => 'الغابة';

  @override
  String get temaFundoDoMar => 'أعماق البحر';

  @override
  String get temaEspaco => 'الفضاء';

  @override
  String get temaDinossauros => 'الديناصورات';

  @override
  String get temaMonsterTrucks => 'الشاحنات العملاقة';

  @override
  String get temaObras => 'ورشة البناء';

  @override
  String get temaTrenzinho => 'القطار الصغير';

  @override
  String get temaCorrida => 'السباق';

  @override
  String get temaDoces => 'أرض الحلوى';

  @override
  String get temaBale => 'الباليه';

  @override
  String get temaCasaNaArvore => 'بيت الشجرة';

  @override
  String get temaAurora => 'الثلج';

  @override
  String get temaSavana => 'السافانا';

  @override
  String get temaCidade => 'المدينة';

  @override
  String get temaBorboletas => 'الفراشات';

  @override
  String get temaCampo => 'الريف';

  @override
  String get temaEstradinha => 'الطريق الصغير';

  @override
  String get temaAmanhecer => 'الشروق';

  @override
  String get temaCeuDeBolinhas => 'سماء منقطة';

  @override
  String get temaJardim => 'الحديقة';

  @override
  String get temaOficina => 'الورشة';

  @override
  String get temaJanela => 'ليلة من النافذة';

  @override
  String get temaNeon => 'نيون';

  @override
  String get temaOndasRosa => 'أمواج وردية';

  @override
  String get temaOndasAzuis => 'أمواج زرقاء';

  @override
  String get temasPinParaFoto => 'رمز PIN لاستخدام صورة';

  @override
  String get temasEscolhaOFundo => 'اختر خلفيتك';

  @override
  String get temasMinhaFoto => 'صورتي';

  @override
  String get temasFoto => 'صورة';

  @override
  String get temasOutraFoto => 'صورة أخرى';

  @override
  String pinMuitasTentativas(Object segundos) {
    return 'محاولات كثيرة. انتظر $segundos ث.';
  }

  @override
  String get pinIncorreto => 'رمز PIN غير صحيح.';

  @override
  String get pinEsqueci => 'نسيت رمز PIN';

  @override
  String todosAppsNaoAbriu(Object app) {
    return 'لم يفتح Android $app. ربما أُلغي تثبيته.';
  }

  @override
  String todosAppsExplicacao(Object app) {
    return 'تُفتح التطبيقات فوق $app ولا تبقى في التطبيقات الأخيرة، حتى لا يجدها الطفل لاحقًا. للعودة، استخدم زر الصفحة الرئيسية.';
  }

  @override
  String get todosAppsNenhum => 'لم أجد تطبيقات أخرى على هذا الجهاز.';

  @override
  String get todosAppsNesteAparelho => 'على هذا الجهاز';

  @override
  String playerFaltamMinutos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'بقيت $n دقيقة',
      few: 'بقيت $n دقائق',
      two: 'بقيت دقيقتان',
      one: 'بقيت دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get playerHoraDeUmaPausa => 'وقت الاستراحة';

  @override
  String get pinCrie => 'أنشئ رمز PIN من 4 أرقام';

  @override
  String get pinConfirme => 'أدخله مجددًا للتأكيد';

  @override
  String pinQuantoE(Object a, Object b) {
    return 'للتأكيد فقط: كم يساوي $a + $b؟';
  }

  @override
  String get pinNaoFoiEssa => 'ليست هذه — حاول مجددًا.';

  @override
  String adicionarA(Object categoria) {
    return 'إضافة إلى $categoria';
  }

  @override
  String get adicionarSemCategoria => 'فيديوهات ليست في أي فئة بعد';

  @override
  String get adicionarDesmarcarTodos => 'إلغاء تحديد الكل';

  @override
  String get adicionarMarcarTodos => 'تحديد الكل';

  @override
  String adicionarContagem(Object n) {
    return 'إضافة ($n)';
  }

  @override
  String get adicionarTodosJaEstao =>
      'كل الفيديوهات الموافَق عليها موجودة في فئة ما بالفعل.';

  @override
  String get marcaSlogan => 'فقط الفيديوهات التي اخترتها.';

  @override
  String get pausaPinParaTirar => 'رمز PIN لإنهاء الاستراحة';

  @override
  String get pausaHora => 'وقت الاستراحة!';

  @override
  String get pausaOsPaisPediram => 'طلب والداك استراحة قصيرة.';

  @override
  String pausaSegureParaTirar(Object pais) {
    return '$pais: اضغط مطولًا لإنهاء الاستراحة برمز PIN';
  }

  @override
  String get travaTravando => 'جارٍ القفل…';

  @override
  String get travaConfirmeNoAndroid => 'أكّد سؤال Android';

  @override
  String travaTravadoNo(Object app) {
    return 'مقفل في $app!';
  }

  @override
  String get travaParaDestravar => 'لفتح القفل: الحركة نفسها ورمز PIN';

  @override
  String get travaDestravado => 'تم فتح القفل!';

  @override
  String get travaSenhaDeTela => 'إذا طلب Android، أدخل قفل الشاشة';

  @override
  String get travaPinParaDestravar => 'رمز PIN لفتح القفل';

  @override
  String get preVooOk => 'تم التحميل في وضع cue ويسمح بالتضمين.';

  @override
  String preVooNaoConfirmou(Object segundos) {
    return 'لم يتأكد خلال $segundos ث. غالبًا يكون قيدًا عمريًا لا يُطلق خطأ — يبقى المشغّل متوقفًا فقط.';
  }

  @override
  String preVooNaoComecou(Object segundos) {
    return 'لم يبدأ التشغيل خلال $segundos ث. غالبًا يكون قيدًا عمريًا أو شبكة بطيئة.';
  }

  @override
  String get preVooErro2 =>
      'معامل غير صالح (2): المعرّف لا يحتوي على 11 حرفًا صالحًا.';

  @override
  String get preVooErro5 =>
      'خطأ في مشغّل HTML5 (5). غير حاسم — تستحق المحاولة مجددًا.';

  @override
  String get preVooErro100 => 'الفيديو غير موجود أو خاص (100).';

  @override
  String get preVooErro105 => 'لم يتم العثور على الفيديو (105).';

  @override
  String get preVooErro101 => 'عطّل المالك التضمين (101).';

  @override
  String get preVooErro150 =>
      'رُفض التضمين (150). قد يكون حظرًا من المالك أو معرّفًا غير موجود — راجع نتيجة oEmbed.';

  @override
  String get preVooErro152 => 'عطّل المالك التضمين (152).';

  @override
  String get preVooErroDesconhecido => 'رمز خطأ غير معروف. غير حاسم.';

  @override
  String get aptidaoOk => 'يعمل';

  @override
  String get aptidaoSemEmbed => 'على YouTube فقط';

  @override
  String get aptidaoIndisponivel => 'غير متاح';

  @override
  String get aptidaoNaoVerificado => 'لم يُتحقق منه';

  @override
  String get playerPecaAdulto => 'اطلب من شخص كبير الضغط على OK';

  @override
  String get playerIndisponivel => 'هذا الفيديو غير متاح';

  @override
  String get playerASeguir => 'التالي';

  @override
  String get playerSemMaisVideos => 'لا مزيد من الفيديوهات هنا';

  @override
  String playerCortadoEm(Object ponto, Object duracao) {
    return 'قُطع عند $ponto من $duracao — لم تُرسم شبكة YouTube أبدًا';
  }

  @override
  String get playerVerDeNovo => 'شاهد مجددًا';

  @override
  String get playerTocar => 'تشغيل';

  @override
  String resumoPerfis(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ملفًا شخصيًا',
      few: '$n ملفات شخصية',
      two: 'ملفان شخصيان',
      one: 'ملف شخصي واحد',
    );
    return '$_temp0';
  }

  @override
  String resumoCategorias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فئة',
      few: '$n فئات',
      two: 'فئتان',
      one: 'فئة واحدة',
    );
    return '$_temp0';
  }

  @override
  String resumoAprovados(Object n) {
    return 'موافَق عليها: $n';
  }

  @override
  String resumoBloqueados(Object n) {
    return 'محظورة: $n';
  }

  @override
  String resumoEsperandoRevisao(Object n) {
    return 'بانتظار المراجعة: $n';
  }

  @override
  String resumoFontes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n من القنوات وقوائم التشغيل المسجلة',
      one: 'قناة أو قائمة تشغيل واحدة مسجلة',
    );
    return '$_temp0';
  }

  @override
  String resumoRemocoes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n من عمليات الحذف — أشياء أُزيلت في الجهاز الآخر وستختفي هنا أيضًا',
      one: 'حذف واحد — أشياء أُزيلت في الجهاز الآخر وستختفي هنا أيضًا',
    );
    return '$_temp0';
  }

  @override
  String get resumoSemLimite => 'بلا حد زمني';

  @override
  String resumoMinutosPorDia(Object n) {
    return '$n د/يوم';
  }

  @override
  String resumoDasAs(Object inicio, Object fim) {
    return 'من $inicio:00 إلى $fim:00';
  }

  @override
  String trocaRecusaLinha(Object linha, Object motivo) {
    return 'السطر $linha — $motivo';
  }

  @override
  String get trocaTextoGrandeDemais => 'النص كبير جدًا';

  @override
  String get trocaNaoVeioNada => 'لم يصل شيء';

  @override
  String get trocaLinhasDemais => 'أسطر كثيرة جدًا';

  @override
  String trocaParteIncompleta(Object parte) {
    return 'وصل الجزء $parte ناقصًا أو معدّلًا. الصقه مجددًا من البداية إلى النهاية.';
  }

  @override
  String get trocaParteDeOutraExportacao =>
      'هذا الجزء من تصدير آخر. استخدم أجزاء تصدير واحد فقط، أو ابدأ من جديد.';

  @override
  String get trocaParteNaoCombina =>
      'هذا الجزء لا يتوافق مع الأجزاء التي لُصقت.';

  @override
  String get trocaAindaFaltamPartes => 'لا تزال هناك أجزاء ناقصة';

  @override
  String trocaRegistrosNaoBatem(Object registros, Object chegaram) {
    return 'يقول الملف إن فيه $registros سجلًا ووصل $chegaram. ابدأ اللصق من جديد.';
  }

  @override
  String get trocaConjuntoNaoConfere =>
      'المجموعة غير متطابقة. ابدأ اللصق من جديد، أو صدّر مجددًا.';

  @override
  String get trocaArquivoGrandeDemais => 'الملف كبير جدًا على كتالوج';

  @override
  String get trocaArquivoNaoETexto => 'الملف ليس نصًا. هل حفظه هذا التطبيق؟';

  @override
  String get trocaArquivoNaoAbriu => 'تعذّر فتح الملف. هل لا يزال في المجلد؟';

  @override
  String trocaLinhaApontaPara(String tipo) {
    String _temp0 = intl.Intl.selectLogic(tipo, {
      'video': 'يشير سطر إلى فيديو لم يأتِ في الملف ولا يوجد هنا',
      'categoria': 'يشير سطر إلى فئة لم تأتِ في الملف ولا توجد هنا',
      'fonte': 'يشير سطر إلى مصدر لم يأتِ في الملف ولا يوجد هنا',
      'perfil': 'يشير سطر إلى ملف شخصي لم يأتِ في الملف ولا يوجد هنا',
      'other': 'يشير سطر إلى شيء لم يأتِ في الملف ولا يوجد هنا',
    });
    return '$_temp0';
  }

  @override
  String get trocaOrigemNaoExiste =>
      'وصل فيديو بعلامة مصدر غير موجود هنا؛ سيدخل من دون المصدر';

  @override
  String get driveMuitasMudancas =>
      'تغييرات كثيرة في الوقت نفسه على جهاز آخر. ستتم المحاولة مجددًا بعد قليل.';

  @override
  String formatoLinhaLonga(Object n) {
    return 'السطر طويل جدًا ($n حرفًا)';
  }

  @override
  String formatoJsonInvalido(Object erro) {
    return 'ليس JSON صالحًا: $erro';
  }

  @override
  String get formatoEsperavaObjeto => 'كان المتوقع كائن JSON';

  @override
  String get formatoFaltaTipo => 'الحقل «t» الذي يحدد نوع السطر غير موجود';

  @override
  String formatoTipoDesconhecido(Object tipo) {
    return 'نوع سطر غير معروف: «$tipo»';
  }

  @override
  String get formatoCabecalhoLongo => 'الترويسة طويلة جدًا';

  @override
  String get formatoPrimeiraLinhaNaoEJson =>
      'السطر الأول ليس JSON. هل بدأ النص من المكان الصحيح؟';

  @override
  String get formatoCabecalhoNaoEObjeto => 'الترويسة ليست كائن JSON';

  @override
  String formatoDesconhecido(Object formato) {
    return 'تنسيق غير معروف: $formato';
  }

  @override
  String formatoCabecalhoSem(Object campo) {
    return 'الترويسة بلا «$campo» صالح';
  }

  @override
  String formatoVersaoMaisNova(Object esquema, Object local) {
    return 'ملف من إصدار أحدث من التطبيق (المخطط $esquema، وهذا الجهاز يقرأ حتى $local). حدّث التطبيق.';
  }

  @override
  String get formatoNumeracaoInvalida => 'ترقيم الأجزاء غير صالح';

  @override
  String get formatoParteSemLote =>
      'جزء بلا «lote»: لا يمكن معرفة التصدير الذي جاء منه';

  @override
  String formatoParteSem(Object campo) {
    return 'جزء بلا «$campo»';
  }

  @override
  String validadorIdDeFonte(Object id, Object tipo) {
    return '«$id» ليس معرّفًا صالحًا لمصدر من نوع $tipo';
  }

  @override
  String validadorCampo(Object campo, Object problema) {
    return 'الحقل «$campo»: $problema';
  }

  @override
  String get validadorFaltando => 'مفقود';

  @override
  String get validadorEsperavaTexto => 'كان المتوقع نصًا';

  @override
  String get validadorVazio => 'فارغ';

  @override
  String validadorPassaDe(Object max) {
    return 'يتجاوز $max حرفًا';
  }

  @override
  String validadorNaoParece(Object oQueEra, Object valor) {
    return 'لا يبدو $oQueEra: «$valor»';
  }

  @override
  String get validadorIdDeVideo => 'معرّف فيديو على YouTube';

  @override
  String get validadorIdDeCanal => 'معرّف قناة';

  @override
  String get validadorUmTema => 'سمة';

  @override
  String get validadorNomeDeFoto => 'اسم صورة';

  @override
  String get validadorEsperavaInteiro => 'كان المتوقع عددًا صحيحًا';

  @override
  String validadorForaDaFaixa(Object min, Object max) {
    return 'خارج النطاق $min…$max';
  }

  @override
  String get validadorEsperavaBooleano => 'كان المتوقع true أو false';

  @override
  String validadorValorDesconhecido(Object valor) {
    return 'قيمة غير معروفة «$valor»';
  }

  @override
  String get validadorEsperavaData => 'كان المتوقع تاريخًا نصيًا';

  @override
  String validadorDataIlegivel(Object valor) {
    return 'تاريخ غير مقروء «$valor»';
  }

  @override
  String validadorDataVelha(Object valor) {
    return 'تاريخ قديم جدًا ($valor)';
  }

  @override
  String validadorDataNoFuturo(Object valor) {
    return 'تاريخ في المستقبل ($valor)';
  }

  @override
  String get validadorNaoEUrlDoYoutube => 'ليس عنوان https من YouTube';

  @override
  String get validadorEsperavaDias => 'كان المتوقع قائمة أيام';

  @override
  String validadorDiaInvalido(Object dia) {
    return 'يوم غير صالح «$dia» (0 = الأحد، 6 = السبت)';
  }

  @override
  String get validadorDiasVazio => 'قائمة الأيام فارغة';

  @override
  String get ingestaoSemConexao => 'تعذّر الاتصال بـ YouTube الآن.';

  @override
  String get ingestaoExistePublico =>
      'موجود وعام. بقي أن يؤكد الفحص المسبق التضمين.';

  @override
  String get ingestaoSemTitulo => 'بلا عنوان';

  @override
  String get ingestaoRespostaIlegivel => 'ردّ YouTube بشيء تعذّرت قراءته.';

  @override
  String get ingestaoEmbedDesativado => 'عطّل المالك تضمين هذا الفيديو.';

  @override
  String get ingestaoPrivadoOuApagado => 'فيديو خاص أو محذوف.';

  @override
  String ingestaoInconclusivo(Object status) {
    return 'ردّ YouTube بـ $status. غير حاسم — تستحق المحاولة مجددًا لاحقًا.';
  }

  @override
  String get ingestaoNaoEraFeed =>
      'لم يكن الرد خلاصة. ربما لم تعد القناة أو قائمة التشغيل موجودة.';

  @override
  String get ingestaoNaoEraFeedDoYoutube => 'لم يكن الرد خلاصة من YouTube.';

  @override
  String get ingestaoFeedVazio =>
      'جاءت الخلاصة فارغة — قناة بلا فيديوهات عامة، أو قائمة تشغيل بلا عناصر.';

  @override
  String get ingestaoEhFonte => 'إنها قناة أو قائمة تشغيل. أضفها كمصدر.';

  @override
  String get ingestaoVideoEPlaylist =>
      'يحتوي هذا الرابط على فيديو وقائمة تشغيل. أيهما تريد؟';

  @override
  String ingestaoTituloProvisorio(Object id) {
    return 'فيديو $id';
  }

  @override
  String get ingestaoAoVivo =>
      'تمت الإضافة، لكنه بث مباشر — مدته تتغير ومحتواه لم يُراجع قبل بثه.';

  @override
  String get linkVazio => 'رابط فارغ.';

  @override
  String get linkNaoParece => 'لا يبدو رابطًا.';

  @override
  String linkHostDeFora(Object host) {
    return '$host ليس عنوانًا من YouTube.';
  }

  @override
  String get linkSemVideo => 'رابط بلا فيديو.';

  @override
  String get linkSemNada => 'رابط بلا فيديو أو قائمة تشغيل أو قناة.';

  @override
  String get linkVideoSemId => 'رابط فيديو بلا معرّف.';

  @override
  String get linkSemId => 'رابط بلا معرّف.';

  @override
  String get linkPlaylistSemId => 'رابط قائمة تشغيل بلا معرّف.';

  @override
  String get linkSemCanal => 'رابط بلا قناة.';

  @override
  String linkIdDeCanalInvalido(Object id) {
    return '«$id» ليس معرّف قناة.';
  }

  @override
  String get linkNaoReconhecido => 'لم أتعرّف على عنوان YouTube هذا.';

  @override
  String linkIdDeVideoInvalido(Object id) {
    return '«$id» ليس معرّف فيديو.';
  }

  @override
  String linkListaRecusada(String tipo) {
    String _temp0 = intl.Intl.selectLogic(tipo, {
      'WL': 'قائمة «المشاهدة لاحقًا»، فهي تتغير وحدها',
      'LL': 'قائمة الفيديوهات التي أعجبتك، فهي تتغير وحدها',
      'FL': 'قائمة المفضلة، فهي تتغير وحدها',
      'other': 'المزيج الذي ينشئه YouTube تلقائيًا',
    });
    return 'لا يمكن استخدام $_temp0.';
  }

  @override
  String get recebidoAoVivo => 'بث مباشر';

  @override
  String get recebidoVideo => 'فيديو';

  @override
  String recebidoPlaylist(Object secao) {
    return 'قائمة التشغيل كاملة — تصل الفيديوهات الجديدة إلى «$secao»';
  }

  @override
  String recebidoCanal(Object secao) {
    return 'القناة كاملة — تصل الفيديوهات الجديدة إلى «$secao»';
  }

  @override
  String get controleAparelhoSemNome => 'جهاز';

  @override
  String historicoHoras(Object h) {
    return '$h س';
  }

  @override
  String get paisAbaEsteAparelho => 'هذا الجهاز';

  @override
  String get paisAbaEsteAparelhoDescricao =>
      'ما يحمي هذا الجهاز وهو في يد الطفل';

  @override
  String get paisListaParaAprovar => 'بانتظار الموافقة';

  @override
  String get paisListaCanais => 'القنوات';

  @override
  String get paisListaPlaylists => 'قوائم التشغيل';

  @override
  String get paisNadaNesteAparelho => 'لا شيء لحمايته على هذا الجهاز.';

  @override
  String get paisNadaParaAprovar =>
      'لا شيء بانتظارك. ما تشاركه من YouTube وما يصل من القنوات يظهر هنا.';

  @override
  String get paisPlaylistsVazio =>
      'الصق رابط قائمة تشغيل في المربع بالأعلى لمتابعتها. تصل الفيديوهات الجديدة إلى «بانتظار الموافقة».';

  @override
  String paisAprovarTodos(Object n) {
    return 'الموافقة على الكل ($n)';
  }

  @override
  String paisAprovadosContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تمت الموافقة على $n فيديو.',
      one: 'تمت الموافقة على فيديو واحد.',
    );
    return '$_temp0';
  }

  @override
  String paisNaoTocamContagem(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فيديو لا تعمل خارج YouTube وانتقلت إلى «لا يمكن تشغيلها».',
      one: 'فيديو واحد لا يعمل خارج YouTube وانتقل إلى «لا يمكن تشغيلها».',
    );
    return '$_temp0';
  }

  @override
  String get controlePorPertoCurto =>
      'أوقف الأجهزة اللوحية مؤقتًا أو غيّر صوتها من هنا دون أن تتحرك. يجب أن تكون قريبة: على شبكة Wi-Fi نفسها أو على نقطة اتصال هذا الهاتف.';

  @override
  String get controleForaDeAlcance => 'خارج النطاق';

  @override
  String get controleLiberarTablet => 'استئناف';

  @override
  String get controleMais => 'المزيد';

  @override
  String get controleMenos => 'أقل';

  @override
  String get controleOutroTablet => 'هل في العائلة جهاز لوحي آخر؟ اقرنه أيضًا.';

  @override
  String get criancasAdicionar => 'إضافة طفل';

  @override
  String get criancasApps => 'التطبيقات';

  @override
  String get criancasGerenciar => 'إضافة أطفال أو إزالتهم';

  @override
  String get criancasHistoricoDaCrianca => 'ما شاهده';

  @override
  String get criancasNenhumaTitulo => 'لا يوجد أطفال بعد';

  @override
  String get criancasNenhuma =>
      'أنشئ ملفًا شخصيًا لكل طفل: يحصل كل منهم على شاشته ووقته وسجله.';

  @override
  String criancasAppsLiberados(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مسموحة',
      one: 'تطبيق واحد مسموح',
      zero: 'لا شيء مسموح',
    );
    return '$_temp0';
  }

  @override
  String criancasTempoHoje(Object minutos, Object limite) {
    return '$minutos من $limite دقيقة اليوم';
  }

  @override
  String criancasTempoSemLimite(Object minutos) {
    return 'بلا حد · $minutos دقيقة اليوم';
  }

  @override
  String get protecaoBeneficioApps => 'لا تُفتح إلا التطبيقات التي توافق عليها';

  @override
  String get protecaoBeneficioLoja =>
      'متجر Play والإعدادات برمز PIN الخاص بك فقط';

  @override
  String protecaoBeneficioInicio(Object app) {
    return 'يعود زر الصفحة الرئيسية دائمًا إلى $app';
  }

  @override
  String get protecaoBeneficioTempo => 'يُحتسب وقت الألعاب ضمن حد اليوم';

  @override
  String get protecaoEscondida => 'مخفي';

  @override
  String get protecaoVisivel => 'ظاهر';

  @override
  String get protecaoSoParaVoce => 'لك وحدك';

  @override
  String protecaoHeroiTitulo(Object app) {
    return 'حوِّل هذا الجهاز إلى $app';
  }

  @override
  String protecaoHeroiTituloLigada(Object app) {
    return 'هذا الجهاز أصبح $app';
  }

  @override
  String protecaoHeroiTexto(Object app) {
    return 'مع $app كشاشة رئيسية، لا يجد الطفل إلا العالم الذي صنعته له. والخروج منه يكون معك فقط.';
  }

  @override
  String protecaoHeroiTextoLigada(Object app) {
    return 'لا يجد الطفل إلا ما وافقت عليه، ويعود $app تلقائيًا إذا حاول الخروج.';
  }

  @override
  String get sincEmDia => 'محدَّث';

  @override
  String get sincSincronizar => 'مزامنة';
}
