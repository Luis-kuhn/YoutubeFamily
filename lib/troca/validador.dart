/// A barreira entre o arquivo e o banco — §5 do plano.
///
/// O arquivo chega por WhatsApp, pendrive ou colado do celular: pode ter sido
/// editado por qualquer um. **Nada dele vira registro sem passar por aqui**, e
/// aqui é Dart puro — sem Flutter, sem Drift — porque é exatamente este código
/// que o servidor vai precisar rodar na borda quando a sincronização existir.
///
/// A regra que atravessa o arquivo inteiro: **tipo é conferido, nunca
/// convertido**. `"minutosPorDia": "60"` é recusa, não `int.parse`. Um cast
/// que estoura vira crash na cara do pai; um cast que passa por acaso vira
/// lixo no banco.
library;

import '../dados/enums.dart';
import '../ingestao/cliente_youtube.dart';
import '../l10n/idioma.dart';
import 'formato.dart';

/// Nenhum carimbo de sincronização pode ser mais velho que isto — nem mais
/// novo que [_folgaNoFuturo] a partir de agora.
///
/// **É a barreira mais importante do arquivo.** A mesclagem é
/// last-write-wins por `atualizadoEm`: uma linha com `atualizadoEm` em 2999
/// ganha TODA mesclagem futura, para sempre. É o jeito silencioso de fixar um
/// vídeo aprovado que ninguém mais consegue bloquear.
final _pisoDeSync = DateTime.utc(2020);
const _folgaNoFuturo = Duration(hours: 24);

/// Vídeo do YouTube existe desde 2005; `publicadoEm` é metadado de conteúdo,
/// não carimbo de sincronização, e legitimamente é antigo.
final _pisoDeConteudo = DateTime.utc(2005);

const _limiteDeNome = 80;
const _limiteDeTitulo = 200;
const _limiteDeMotivo = 500;

final _idDeVideo = RegExp(r'^[A-Za-z0-9_-]{11}$');
final _idDeCanal = RegExp(r'^UC[A-Za-z0-9_-]{10,60}$');
final _id = RegExp(r'^[A-Za-z0-9_-]{1,64}$');
final _controle = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]');
final _hostDoYoutube = RegExp(
  r'(^|\.)(youtube\.com|youtu\.be|youtube-nocookie\.com)$',
);

/// Valida uma linha já lida. Devolve um [Registro] ou uma [Recusa].
Object validarLinha(LinhaLida linha, {DateTime? agora}) {
  final v = _Verificador(linha.json, linha.numero, agora ?? DateTime.now());
  try {
    return switch (linha.tipo) {
      TipoDeRegistro.video => _video(v),
      TipoDeRegistro.permissao => _permissao(v),
      TipoDeRegistro.fonte => _fonte(v),
      TipoDeRegistro.videoDaFonte => _videoDaFonte(v),
      TipoDeRegistro.perfil => _perfil(v),
      TipoDeRegistro.colecao => _colecao(v),
      TipoDeRegistro.itemDaColecao => _itemDaColecao(v),
      TipoDeRegistro.acessoDoPerfil => _acessoDoPerfil(v),
      TipoDeRegistro.regraDeTempo => _regraDeTempo(v),
      TipoDeRegistro.fundo => _fundo(v),
    };
  } on _Invalido catch (e) {
    return Recusa(linha.numero, e.motivo);
  }
}

RegistroDeVideo _video(_Verificador v) {
  final youtubeId = v.youtubeId('youtubeId');
  return RegistroDeVideo(
    youtubeId: youtubeId,
    titulo: v.texto('titulo', max: _limiteDeTitulo, obrigatorio: true)!,
    // Thumb de host desconhecido NÃO descarta o vídeo: é trocada pela
    // canônica. Um `thumbUrl` arbitrário é a home da criança buscando imagem
    // no servidor de um estranho — mas o vídeo em si não tem culpa disso.
    thumbUrl: v.thumb('thumbUrl', youtubeId),
    duracaoSeg: v.inteiro('duracaoSeg', min: 0, max: 86400),
    canalId: v.padrao('canalId', _idDeCanal, Idioma.textos.validadorIdDeCanal),
    canalTitulo: v.texto('canalTitulo', max: _limiteDeTitulo),
    publicadoEm: v.data('publicadoEm', piso: _pisoDeConteudo),
    aptidao: v.enumerado('aptidao', Aptidao.values, (e) => e.name),
    motivoInapto: v.texto('motivoInapto', max: _limiteDeMotivo),
    atualizadoEm: v.data('atualizadoEm'),
    deletadoEm: v.data('deletadoEm'),
  );
}

RegistroDePermissao _permissao(_Verificador v) => RegistroDePermissao(
  youtubeId: v.youtubeId('youtubeId'),
  estado: v.enumerado('estado', EstadoDoVideo.values, (e) => e.name),
  origemFonteId: v.padrao('origemFonteId', _id, 'id'),
  aprovadoEm: v.data('aprovadoEm'),
  atualizadoEm: v.data('atualizadoEm'),
  deletadoEm: v.data('deletadoEm'),
);

RegistroDeFonte _fonte(_Verificador v) {
  final tipo = v.enumerado('tipo', TipoDeFonte.values, (e) => e.name);
  final youtubeId = v.texto('youtubeId', max: 64, obrigatorio: true)!;

  // O id de uma fonte é conferido pelo TIPO dela: um canal precisa do `UC…`
  // canônico, porque é o que o RSS exige (§6.2) — handle não serve, e um
  // handle gravado aqui viraria fonte que nunca sincroniza.
  final valido = switch (tipo) {
    TipoDeFonte.canal => _idDeCanal.hasMatch(youtubeId),
    TipoDeFonte.video => _idDeVideo.hasMatch(youtubeId),
    TipoDeFonte.playlist || TipoDeFonte.colagem => _id.hasMatch(youtubeId),
  };
  if (!valido) {
    throw _Invalido(Idioma.textos.validadorIdDeFonte(youtubeId, tipo.rotulo));
  }

  return RegistroDeFonte(
    id: v.padraoObrigatorio('id', _id, 'id'),
    tipoDeFonte: tipo,
    youtubeId: youtubeId,
    urlOriginal: v.urlDoYoutube('urlOriginal'),
    titulo: v.texto('titulo', max: _limiteDeTitulo),
    thumbUrl: v.thumb('thumbUrl', null),
    autoAprovar: v.booleano('autoAprovar') ?? false,
    ativo: v.booleano('ativo') ?? true,
    atualizadoEm: v.data('atualizadoEm'),
    deletadoEm: v.data('deletadoEm'),
  );
}

RegistroDeVideoDaFonte _videoDaFonte(_Verificador v) => RegistroDeVideoDaFonte(
  fonteId: v.padraoObrigatorio('fonteId', _id, 'id'),
  youtubeId: v.youtubeId('youtubeId'),
  posicao: v.inteiro('posicao', min: 0, max: 100000) ?? 0,
  atualizadoEm: v.data('atualizadoEm'),
  deletadoEm: v.data('deletadoEm'),
);

RegistroDePerfil _perfil(_Verificador v) => RegistroDePerfil(
  id: v.padraoObrigatorio('id', _id, 'id'),
  nome: v.texto('nome', max: _limiteDeNome, obrigatorio: true)!,
  avatar: v.texto('avatar', max: 40),
  corTema: v.texto('corTema', max: 16),
  ativo: v.booleano('ativo') ?? true,
  atualizadoEm: v.data('atualizadoEm'),
  deletadoEm: v.data('deletadoEm'),
);

RegistroDeColecao _colecao(_Verificador v) => RegistroDeColecao(
  id: v.padraoObrigatorio('id', _id, 'id'),
  nome: v.texto('nome', max: _limiteDeNome, obrigatorio: true)!,
  icone: v.texto('icone', max: 40),
  ordem: v.inteiro('ordem', min: 0, max: 100000) ?? 0,
  // Valor fora da faixa recusa a linha com o número dela, como `ordem`.
  rodizioPorVez: v.inteiro('rodizioPorVez', min: 1, max: 500),
  rodizioDia: v.inteiro('rodizioDia', min: 0, max: 6) ?? 1,
  rodizioDesde: v.data('rodizioDesde'),
  atualizadoEm: v.data('atualizadoEm'),
  deletadoEm: v.data('deletadoEm'),
);

RegistroDeItemDaColecao _itemDaColecao(_Verificador v) =>
    RegistroDeItemDaColecao(
      colecaoId: v.padraoObrigatorio('colecaoId', _id, 'id'),
      youtubeId: v.youtubeId('youtubeId'),
      ordem: v.inteiro('ordem', min: 0, max: 100000) ?? 0,
      atualizadoEm: v.data('atualizadoEm'),
      deletadoEm: v.data('deletadoEm'),
    );

RegistroDeAcessoDoPerfil _acessoDoPerfil(_Verificador v) =>
    RegistroDeAcessoDoPerfil(
      perfilId: v.padraoObrigatorio('perfilId', _id, 'id'),
      colecaoId: v.padraoObrigatorio('colecaoId', _id, 'id'),
      atualizadoEm: v.data('atualizadoEm'),
      deletadoEm: v.data('deletadoEm'),
    );

RegistroDeRegraDeTempo _regraDeTempo(_Verificador v) => RegistroDeRegraDeTempo(
  id: v.padraoObrigatorio('id', _id, 'id'),
  perfilId: v.padraoObrigatorio('perfilId', _id, 'id'),
  minutosPorDia: v.inteiro('minutosPorDia', min: 0, max: 1440),
  horaInicio: v.inteiro('horaInicio', min: 0, max: 23),
  horaFim: v.inteiro('horaFim', min: 0, max: 23),
  diasSemana: v.diasSemana('diasSemana'),
  videosPorSessao: v.inteiro('videosPorSessao', min: 1, max: 100),
  atualizadoEm: v.data('atualizadoEm'),
  deletadoEm: v.data('deletadoEm'),
);

/// O id de um tema de `lib/kid/temas.dart`. Tema que este app não conhece
/// passa (pode ser de uma versão mais nova): a tela cai no cenário de sempre.
final _idDeTema = RegExp(r'^[a-z0-9-]{1,40}$');

/// O nome de uma foto de fundo na pasta dos fundos: nada de barra nem de
/// "..", para a linha nunca apontar para fora da pasta.
final _nomeDeFoto = RegExp(
  r'^[A-Za-z0-9_-]{1,100}\.(jpg|jpeg|png|webp|gif|heic|heif)$',
);

RegistroDeFundo _fundo(_Verificador v) => RegistroDeFundo(
  perfilId: v.padraoObrigatorio('perfilId', _id, 'id'),
  tema: v.padrao('tema', _idDeTema, Idioma.textos.validadorUmTema),
  foto: v.padrao('foto', _nomeDeFoto, Idioma.textos.validadorNomeDeFoto),
  usaFoto: v.booleano('usaFoto') ?? false,
  atualizadoEm: v.data('atualizadoEm'),
  deletadoEm: v.data('deletadoEm'),
);

class _Invalido implements Exception {
  _Invalido(this.motivo);
  final String motivo;
}

/// Leitor de campo com tipo estrito.
///
/// Todo acesso ao JSON passa por aqui. Não existe `as int` solto no arquivo:
/// ou o valor é do tipo certo e da faixa certa, ou a linha é recusada com um
/// motivo escrito para uma pessoa ler.
class _Verificador {
  _Verificador(this.json, this.linha, this.agora);

  final Map<String, Object?> json;
  final int linha;
  final DateTime agora;

  Never _erro(String campo, String problema) =>
      throw _Invalido(Idioma.textos.validadorCampo(campo, problema));

  String? texto(String campo, {required int max, bool obrigatorio = false}) {
    final bruto = json[campo];
    if (bruto == null) {
      if (obrigatorio) _erro(campo, Idioma.textos.validadorFaltando);
      return null;
    }
    if (bruto is! String) _erro(campo, Idioma.textos.validadorEsperavaTexto);
    final limpo = bruto.replaceAll(_controle, '').trim();
    if (limpo.isEmpty) {
      if (obrigatorio) _erro(campo, Idioma.textos.validadorVazio);
      return null;
    }
    if (limpo.length > max) {
      _erro(campo, Idioma.textos.validadorPassaDe(max));
    }
    return limpo;
  }

  String? padrao(String campo, RegExp padrao, String oQueEra) {
    final t = texto(campo, max: 64);
    if (t == null) return null;
    if (!padrao.hasMatch(t)) {
      _erro(campo, Idioma.textos.validadorNaoParece(oQueEra, t));
    }
    return t;
  }

  String padraoObrigatorio(String campo, RegExp p, String oQueEra) {
    final t = texto(campo, max: 64, obrigatorio: true)!;
    if (!p.hasMatch(t)) {
      _erro(campo, Idioma.textos.validadorNaoParece(oQueEra, t));
    }
    return t;
  }

  String youtubeId(String campo) =>
      padraoObrigatorio(campo, _idDeVideo, Idioma.textos.validadorIdDeVideo);

  int? inteiro(String campo, {required int min, required int max}) {
    final bruto = json[campo];
    if (bruto == null) return null;
    // `bool` não é `int` em Dart, e `2.0` é `double`: os dois caem aqui.
    // `1e309` vira `Infinity` (double) e cai aqui também.
    if (bruto is! int) _erro(campo, Idioma.textos.validadorEsperavaInteiro);
    if (bruto < min || bruto > max) {
      _erro(campo, Idioma.textos.validadorForaDaFaixa(min, max));
    }
    return bruto;
  }

  bool? booleano(String campo) {
    final bruto = json[campo];
    if (bruto == null) return null;
    if (bruto is! bool) _erro(campo, Idioma.textos.validadorEsperavaBooleano);
    return bruto;
  }

  T enumerado<T>(String campo, List<T> valores, String Function(T) nome) {
    final t = texto(campo, max: 40, obrigatorio: true)!;
    for (final v in valores) {
      if (nome(v) == t) return v;
    }
    // Valor desconhecido recusa a linha; não cai num padrão. Um `estado`
    // ilegível que virasse "pendente" mudaria decisão que o pai já tomou.
    _erro(campo, Idioma.textos.validadorValorDesconhecido(t));
  }

  /// Data de sincronização: janela apertada de propósito. Ver [_pisoDeSync].
  DateTime? data(String campo, {DateTime? piso}) {
    final bruto = json[campo];
    if (bruto == null) return null;
    if (bruto is! String) _erro(campo, Idioma.textos.validadorEsperavaData);
    final d = DateTime.tryParse(bruto);
    if (d == null) _erro(campo, Idioma.textos.validadorDataIlegivel(bruto));
    final utc = d.toUtc();
    if (utc.isBefore(piso ?? _pisoDeSync)) {
      _erro(campo, Idioma.textos.validadorDataVelha(bruto));
    }
    if (utc.isAfter(agora.toUtc().add(_folgaNoFuturo))) {
      _erro(campo, Idioma.textos.validadorDataNoFuturo(bruto));
    }
    return utc;
  }

  /// Thumb de host fora da allowlist não descarta nada: cai para a canônica
  /// quando há [youtubeIdDoVideo], e some quando não há.
  String? thumb(String campo, String? youtubeIdDoVideo) {
    final bruto = json[campo];
    if (bruto == null) return null;
    if (bruto is! String) _erro(campo, Idioma.textos.validadorEsperavaTexto);
    if (ClienteYoutube.hostDeThumbPermitido(bruto)) return bruto;
    return youtubeIdDoVideo == null
        ? null
        : ClienteYoutube.thumb(youtubeIdDoVideo);
  }

  String urlDoYoutube(String campo) {
    final t = texto(campo, max: 300, obrigatorio: true)!;
    final uri = Uri.tryParse(t);
    if (uri == null ||
        uri.scheme != 'https' ||
        !_hostDoYoutube.hasMatch(uri.host.toLowerCase())) {
      _erro(campo, Idioma.textos.validadorNaoEUrlDoYoutube);
    }
    return t;
  }

  /// Array de inteiros 0…6. Ausente = a semana inteira, que é o padrão da
  /// coluna.
  List<int> diasSemana(String campo) {
    final bruto = json[campo];
    if (bruto == null) return const [0, 1, 2, 3, 4, 5, 6];
    if (bruto is! List) _erro(campo, Idioma.textos.validadorEsperavaDias);
    final dias = <int>{};
    for (final d in bruto) {
      if (d is! int || d < 0 || d > 6) {
        _erro(campo, Idioma.textos.validadorDiaInvalido('$d'));
      }
      dias.add(d);
    }
    if (dias.isEmpty) _erro(campo, Idioma.textos.validadorDiasVazio);
    return dias.toList()..sort();
  }
}
