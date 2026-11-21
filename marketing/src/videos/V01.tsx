/**
 * Vídeo 01 — O vídeo que vem depois.
 * Roteiro: docs/marketing/videos/01-o-video-que-vem-depois.md
 *
 * A duração de cada cena sai da narração (public/v01/narracao.json, gerada por
 * scripts/narrar.py), e as quedas dos dominós caem exatamente nas palavras
 * "próximo"/"sozinho" da fala.
 */
import React from 'react';
import {
  AbsoluteFill,
  Audio,
  Easing,
  Sequence,
  Series,
  interpolate,
  interpolateColors,
  spring,
  staticFile,
  useCurrentFrame,
  useVideoConfig,
} from 'remotion';
import narracaoJson from '../../public/v01/narracao.json';
import {cor} from '../kit/cores';
import {Fundo} from '../kit/Fundo';
import {FichaDomino} from '../kit/CardDeVideo';
import {catalogo, laFora} from '../kit/catalogo';
import {Gancho, Legenda, Pilula} from '../kit/Texto';
import {Celular} from '../kit/Celular';
import {TelaHome, centroDoCard} from '../kit/TelaHome';
import {CartaoDeFim, PlayerSeguro} from '../kit/PlayerSeguro';
import {Dedo} from '../kit/Dedo';
import {CtaCoelho} from '../kit/CTA';
import {entrada, seg, zoomLento} from '../kit/movimento';
import {porId, quadrosDaFala, quando, type Trecho} from '../kit/narracao';

const narracao = narracaoJson as Trecho[];
const F = {
  gancho: porId(narracao, 'gancho'),
  domino: porId(narracao, 'domino'),
  ninguem: porId(narracao, 'ninguem'),
  virada: porId(narracao, 'virada'),
  cta: porId(narracao, 'cta'),
};

const LOOP = 10; // quadros finais que devolvem a imagem do quadro 0
export const D = {
  gancho: quadrosDaFala(F.gancho, 8),
  domino: quadrosDaFala(F.domino, 14),
  ninguem: quadrosDaFala(F.ninguem, 12),
  wipe: 26,
  virada: quadrosDaFala(F.virada, 14, 185),
  cta: Math.max(quadrosDaFala(F.cta, 20), 84) + LOOP,
};
export const duracaoV01 = Object.values(D).reduce((a, b) => a + b, 0);

const SFX = 0.5;
const sfx = (nome: string) => staticFile(`sfx/${nome}.wav`);

// ---------- dominós ----------

const CHAO = 1250;
const FICHA = {w: 240, h: 400, esp: 360};
const fichas = [
  {titulo: catalogo.sapinho.titulo, emoji: catalogo.sapinho.emoji, fundo: cor.mint},
  {titulo: catalogo.fazenda.titulo, emoji: catalogo.fazenda.emoji, fundo: cor.mint},
  {titulo: 'Surpresa Colorida', emoji: '🎁', fundo: cor.sky, dessatura: 0.55},
  {titulo: laFora[0].titulo, emoji: laFora[0].emoji, fundo: cor.foraMedio, cinza: true},
  {titulo: laFora[1].titulo, emoji: laFora[1].emoji, fundo: cor.foraMedio, cinza: true},
];

/**
 * Ângulo de cada ficha: ao cair ela se apoia na seguinte (~17°); quando a
 * seguinte cai, ela vai junto. A última não tem onde se apoiar e deita.
 */
const angulos = (frame: number, quedas: number[]) => {
  const n = quedas.length;
  const a: number[] = new Array(n).fill(0);
  for (let i = n - 1; i >= 0; i--) {
    const alvo = i === n - 1 ? 90 : 17;
    const proprio = interpolate(frame, [quedas[i], quedas[i] + 9], [0, alvo], {
      easing: Easing.in(Easing.quad),
      extrapolateLeft: 'clamp',
      extrapolateRight: 'clamp',
    });
    a[i] = i === n - 1 ? proprio : Math.min(88, proprio + (proprio > 0 ? 0.8 * a[i + 1] : 0));
  }
  return a;
};

const Fileira: React.FC<{quedas: number[]; offsetX: number; cenaGancho?: boolean}> = ({quedas, offsetX, cenaGancho}) => {
  const frame = useCurrentFrame();
  const a = angulos(frame, quedas);
  const balanco = cenaGancho ? Math.sin(frame / 6) * 1.6 : 0;
  return (
    <AbsoluteFill style={{transform: `translateX(${offsetX}px)`}}>
      {fichas.map((f, i) => (
        <div
          key={i}
          style={{
            position: 'absolute',
            left: 540 + i * FICHA.esp - FICHA.w / 2,
            top: CHAO - FICHA.h,
            transformOrigin: '100% 100%',
            transform: `rotate(${a[i] + (i === 0 ? balanco : 0)}deg)`,
          }}
        >
          <FichaDomino {...f} largura={FICHA.w} altura={FICHA.h} />
        </div>
      ))}
    </AbsoluteFill>
  );
};

const LINHAS_GANCHO = [[{t: 'Você escolheu'}], [{t: 'o 1º vídeo.'}], [{t: 'Quem escolheu'}], [{t: 'o'}, {t: '5º?', pilula: cor.sun}]];

/** Quadro do gancho — também é a imagem para onde o fim do vídeo volta (loop). */
const ImagemDoGancho: React.FC<{animarFicha?: boolean}> = ({animarFicha = true}) => (
  <Fundo cor={cor.cream}>
    <div style={{position: 'absolute', top: 290, left: 60, right: 60}}>
      <Gancho linhas={LINHAS_GANCHO} animar={false} tamanho={122} />
    </div>
    {/* só a primeira ficha aparece: as outras estão fora do quadro, à direita */}
    <Fileira quedas={[1e9, 1e9, 1e9, 1e9, 1e9]} offsetX={0} cenaGancho={animarFicha} />
  </Fundo>
);

const CenaGancho: React.FC = () => {
  const {fps} = useVideoConfig();
  return (
    <AbsoluteFill>
      <ImagemDoGancho />
      <Legenda trecho={F.gancho} fps={fps} />
      <Audio src={staticFile('v01/gancho.mp3')} />
    </AbsoluteFill>
  );
};

const CenaDomino: React.FC = () => {
  const frame = useCurrentFrame();
  const {fps} = useVideoConfig();
  const t = F.domino;
  const quedas = [
    quando(t, 'próximo', 0),
    quando(t, 'sozinho'),
    quando(t, 'próximo', 1),
    quando(t, 'próximo', 2),
    quando(t, 'próximo', 2, 'fim') + 0.3,
  ].map((s) => seg(s));
  const caidas = quedas.filter((q) => frame >= q).length;
  // a câmera segue a ficha que está para cair
  const alvo = quedas.reduce((acc, q, i) => acc + spring({frame: frame - q, fps, config: {damping: 18, stiffness: 90}}) * (i < 4 ? 1 : 0), 0);
  const offsetX = -alvo * FICHA.esp;
  const escuro = interpolate(frame, [quedas[1], quedas[4] + 8], [0, 1], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
  const n = Math.min(5, caidas + 1);
  const pulo = spring({frame: frame - (caidas ? quedas[caidas - 1] : 0), fps, config: {damping: 10, stiffness: 220}});

  return (
    <AbsoluteFill style={{background: interpolateColors(escuro, [0, 1], [cor.cream, cor.foraEscuro])}}>
      <Fundo cor="transparent" opacidadeNuvens={0.7 * (1 - escuro)} />
      <Fileira quedas={quedas} offsetX={offsetX} />
      <div
        style={{
          position: 'absolute',
          top: 300,
          left: 0,
          right: 0,
          textAlign: 'center',
          transform: `scale(${0.85 + 0.15 * pulo})`,
        }}
      >
        {/* cor por degrau, não interpolada: no meio do caminho o contraste sumia */}
        <Pilula
          texto={`vídeo ${n}`}
          fundo={n <= 2 ? cor.mint : n === 3 ? cor.sun : cor.alerta}
          corTexto={n <= 3 ? cor.ink : '#fff'}
          tamanho={96}
          girar={-2}
        />
      </div>
      <Legenda trecho={t} fps={fps} />
      <Audio src={staticFile('v01/domino.mp3')} />
      {quedas.map((q, i) => (
        <Sequence key={i} from={q + 8}>
          <Audio src={sfx('pop-grave')} volume={SFX * (i === 4 ? 1.2 : 0.9)} />
        </Sequence>
      ))}
    </AbsoluteFill>
  );
};

const CenaNinguem: React.FC = () => {
  const frame = useCurrentFrame();
  const {fps, durationInFrames} = useVideoConfig();
  const t = F.ninguem;
  const fEtiqueta = seg(quando(t, 'reprodução'));
  const e = entrada(frame, fEtiqueta);
  // tique-taque acelerando: intervalo de 0,55 s caindo para 0,18 s
  const tiques: number[] = [];
  for (let s = 0.2, k = 0; s < durationInFrames / fps - 0.2; k++) {
    tiques.push(seg(s));
    s += 0.55 - 0.37 * (s / (durationInFrames / fps));
  }
  return (
    <AbsoluteFill style={{background: cor.foraEscuro}}>
      <AbsoluteFill style={{transform: `scale(${zoomLento(frame, durationInFrames)})`}}>
        <div style={{position: 'absolute', top: 300, left: 60, right: 60}}>
          <Gancho linhas={[[{t: 'Ninguém'}], [{t: 'escolheu'}], [{t: 'esses.'}]]} tamanho={160} corTexto={cor.cream} inicio={2} />
        </div>
        <div style={{position: 'absolute', top: 860, left: 0, right: 0, textAlign: 'center', opacity: Math.min(1, e * 2)}}>
          <Pilula texto="reprodução automática" fundo={cor.alerta} corTexto="#fff" tamanho={70} girar={-2} escala={0.6 + 0.4 * e} />
        </div>
        {/* a corrente caída, apagada, lembra de onde vieram esses vídeos */}
        <div style={{position: 'absolute', left: 0, right: 0, top: 1060, display: 'flex', justifyContent: 'center', gap: 26, opacity: 0.32}}>
          {laFora.slice(0, 4).map((f, i) => (
            <div key={i} style={{transform: `rotate(${i % 2 ? 6 : -5}deg)`}}>
              <FichaDomino titulo={f.titulo} emoji={f.emoji} fundo={cor.foraMedio} cinza largura={150} altura={230} />
            </div>
          ))}
        </div>
      </AbsoluteFill>
      <Legenda trecho={t} fps={fps} />
      <Audio src={staticFile('v01/ninguem.mp3')} />
      {tiques.map((q, i) => (
        <Sequence key={i} from={q} durationInFrames={6}>
          <Audio src={sfx(i % 2 ? 'toque' : 'tique')} volume={SFX * 0.7} />
        </Sequence>
      ))}
    </AbsoluteFill>
  );
};

const CenaWipe: React.FC = () => {
  const frame = useCurrentFrame();
  const r = interpolate(frame, [3, 22], [0, 1250], {easing: Easing.out(Easing.cubic), extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
  return (
    <AbsoluteFill style={{background: cor.foraEscuro}}>
      <div style={{position: 'absolute', left: 540 - r, top: 960 - r, width: 2 * r, height: 2 * r, borderRadius: 9999, background: cor.sky}} />
      <Audio src={sfx('disco-arranhando')} volume={SFX * 1.1} />
    </AbsoluteFill>
  );
};

const CELULAR = {x: 100, y: 540};
const fichasDaLista = [catalogo.sapinho, catalogo.cores, catalogo.trem, catalogo.hello, catalogo.lua];

const CenaVirada: React.FC = () => {
  const frame = useCurrentFrame();
  const {fps} = useVideoConfig();
  const t = F.virada;
  const fToque = seg(quando(t, 'vídeo') - 0.15);
  const fPlay = fToque + 7;
  const fCard = Math.max(fPlay + 45, seg(quando(t, 'montou')));
  const fProximo = fCard + 30;

  const aparece = entrada(frame, 0);
  const abre = spring({frame: frame - fPlay, fps, config: {damping: 15, stiffness: 160}});
  const toque = interpolate(frame, [fToque - 6, fToque, fToque + 8], [0, 1, 0.4], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
  const alvo = centroDoCard(0, 0);
  const tela = {x: CELULAR.x + 12, y: CELULAR.y + 12};

  let conteudo: React.ReactNode;
  if (frame < fPlay) {
    conteudo = (
      <TelaHome
        nome="Nina"
        prateleiras={[
          {titulo: '🎵 Músicas', videos: [catalogo.sapinho, catalogo.cores, catalogo.trem, catalogo.hello]},
          {titulo: '🌙 Hora de dormir', videos: [catalogo.lua, catalogo.respira, catalogo.ceu, catalogo.dinos]},
        ]}
        destaque={[0, 0, toque]}
      />
    );
  } else if (frame < fCard) {
    const p = interpolate(frame, [fPlay, fCard], [0.32, 0.985], {extrapolateRight: 'clamp'});
    conteudo = (
      <div style={{transformOrigin: `${alvo.x}px ${alvo.y}px`, transform: `scale(${0.25 + 0.75 * abre})`, opacity: Math.min(1, abre * 2)}}>
        <PlayerSeguro video={catalogo.sapinho} progresso={p} frameDoVideo={frame} />
      </div>
    );
  } else if (frame < fProximo) {
    conteudo = <CartaoDeFim proximo={catalogo.cores} />;
  } else {
    const p = interpolate(frame, [fProximo, fProximo + 90], [0, 0.3], {extrapolateRight: 'clamp'});
    conteudo = <PlayerSeguro video={catalogo.cores} progresso={p} frameDoVideo={frame - fProximo} />;
  }

  // corrente de baixo: agora só cartões da lista, caindo em ordem
  const fCorrente = fCard - 4;
  const surge = entrada(frame, fCorrente - 12);
  const quedasLista = fichasDaLista.map((_, i) => fCorrente + 8 + i * 11);
  const ang = angulos(frame, quedasLista);
  const rotuloB = frame >= fCard;
  const eRotulo = entrada(frame, rotuloB ? fCard : 8);

  return (
    <Fundo cor={cor.sky}>
      <div style={{position: 'absolute', top: 330, left: 0, right: 0, textAlign: 'center', transform: `scale(${eRotulo})`}}>
        {rotuloB ? (
          <Pilula texto="o próximo? da SUA lista ✓" fundo={cor.sun} tamanho={66} girar={-2} />
        ) : (
          <Pilula texto="a lista da Nina 🦄" fundo="#fff" tamanho={62} girar={2} />
        )}
      </div>

      <div style={{position: 'absolute', left: CELULAR.x, top: CELULAR.y, transform: `scale(${0.85 + 0.15 * aparece}) rotate(-1.5deg)`, opacity: Math.min(1, aparece * 1.5)}}>
        <Celular>{conteudo}</Celular>
      </div>
      <Dedo de={{x: 900, y: 1150}} para={{x: tela.x + alvo.x + 10, y: tela.y + alvo.y + 16}} chegaEm={fToque - 20} tocaEm={fToque} saiEm={fPlay + 6} tamanho={64} />

      <div style={{position: 'absolute', left: 0, right: 0, top: 0, bottom: 0, opacity: surge, transform: `translateY(${(1 - surge) * 80}px)`}}>
        {fichasDaLista.map((v, i) => (
          <div
            key={i}
            style={{
              position: 'absolute',
              left: 170 + i * 165 - 55,
              top: 1270 - 180,
              transformOrigin: '100% 100%',
              transform: `rotate(${ang[i]}deg)`,
            }}
          >
            <FichaDomino titulo={v.titulo} emoji={v.emoji} fundo={v.cor} largura={110} altura={180} />
          </div>
        ))}
      </div>

      <Legenda trecho={t} fps={fps} />
      <Audio src={staticFile('v01/virada.mp3')} />
      <Sequence from={fToque}>
        <Audio src={sfx('tap')} volume={SFX} />
      </Sequence>
      <Sequence from={fPlay - 2}>
        <Audio src={sfx('whoosh')} volume={SFX * 0.6} />
      </Sequence>
      <Sequence from={fCard}>
        <Audio src={sfx('ding')} volume={SFX * 0.8} />
      </Sequence>
      {quedasLista.map((q, i) => (
        <Sequence key={i} from={q + 8} durationInFrames={10}>
          <Audio src={sfx('pop')} volume={SFX * 0.45} playbackRate={1 + i * 0.08} />
        </Sequence>
      ))}
    </Fundo>
  );
};

const CenaCta: React.FC = () => {
  const frame = useCurrentFrame();
  const {durationInFrames} = useVideoConfig();
  const volta = interpolate(frame, [durationInFrames - LOOP, durationInFrames - 1], [0, 1], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
  return (
    <AbsoluteFill>
      <CtaCoelho />
      <Audio src={sfx('plim-estrela')} volume={SFX} />
      <Sequence from={6}>
        <Audio src={staticFile('v01/cta.mp3')} />
      </Sequence>
      {volta > 0 && (
        <AbsoluteFill style={{opacity: volta}}>
          <ImagemDoGancho animarFicha={false} />
        </AbsoluteFill>
      )}
    </AbsoluteFill>
  );
};

export const V01: React.FC = () => {
  const ateVirada = D.gancho + D.domino + D.ninguem;
  const inicioM1 = ateVirada + D.wipe;
  const fimM1 = duracaoV01 - inicioM1;
  return (
    <AbsoluteFill style={{background: cor.cream}}>
      <Series>
        <Series.Sequence durationInFrames={D.gancho}>
          <CenaGancho />
        </Series.Sequence>
        <Series.Sequence durationInFrames={D.domino}>
          <CenaDomino />
        </Series.Sequence>
        <Series.Sequence durationInFrames={D.ninguem}>
          <CenaNinguem />
        </Series.Sequence>
        <Series.Sequence durationInFrames={D.wipe}>
          <CenaWipe />
        </Series.Sequence>
        <Series.Sequence durationInFrames={D.virada}>
          <CenaVirada />
        </Series.Sequence>
        <Series.Sequence durationInFrames={D.cta}>
          <CenaCta />
        </Series.Sequence>
      </Series>

      {/* Trilhas PROVISÓRIAS (scripts/sintetizar_audio.py): M3 até o arranhão, M1 depois. */}
      <Sequence durationInFrames={ateVirada + 2}>
        <Audio
          src={staticFile('musica/m3.wav')}
          volume={(f) => 0.3 * interpolate(f, [ateVirada - 4, ateVirada + 2], [1, 0], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'})}
        />
      </Sequence>
      <Sequence from={inicioM1}>
        <Audio
          src={staticFile('musica/m1.wav')}
          volume={(f) =>
            0.26 *
            interpolate(f, [0, 6], [0, 1], {extrapolateRight: 'clamp'}) *
            interpolate(f, [fimM1 - 18, fimM1], [1, 0], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'})
          }
        />
      </Sequence>
    </AbsoluteFill>
  );
};
