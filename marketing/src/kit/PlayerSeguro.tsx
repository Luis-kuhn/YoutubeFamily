import React from 'react';
import {interpolate, useCurrentFrame, useVideoConfig} from 'remotion';
import {cor} from './cores';
import {fonte} from './fontes';
import {TELA_DEITADA} from './Celular';
import type {VideoFicticio} from './catalogo';

/**
 * "Vídeo" fictício: formas simples animadas sobre a cor do card. Não imita
 * nenhum programa real — é só para a tela ter movimento.
 */
export const TelaDoVideo: React.FC<{video: VideoFicticio; frame: number}> = ({video, frame}) => {
  const pulo = Math.abs(Math.sin(frame / 7)) * 46;
  return (
    <div style={{position: 'absolute', inset: 0, background: video.cor, overflow: 'hidden'}}>
      {/* chão / arcos */}
      <div style={{position: 'absolute', left: -60, right: -60, bottom: -140, height: 240, borderRadius: '50%', background: 'rgba(255,255,255,.45)'}} />
      {[0, 1, 2].map((i) => (
        <span
          key={i}
          style={{
            position: 'absolute',
            left: 120 + i * 230 + Math.sin((frame + i * 20) / 12) * 20,
            top: 60 + ((frame * 1.4 + i * 50) % 160),
            fontSize: 34,
            opacity: 0.7,
            fontFamily: fonte.emoji,
          }}
        >
          {i % 2 ? '🎵' : '✨'}
        </span>
      ))}
      <span
        style={{
          position: 'absolute',
          left: '50%',
          bottom: 70 + pulo,
          transform: `translateX(-50%) rotate(${Math.sin(frame / 7) * 8}deg)`,
          fontSize: 150,
          lineHeight: 1,
          fontFamily: fonte.emoji,
        }}
      >
        {video.emoji}
      </span>
    </div>
  );
};

/**
 * Player do app em tela cheia (paisagem). `progresso` 0–1 da barra rosa.
 * O app pausa ANTES da tela final do YouTube (lib/player/end_guard.dart), então
 * nunca existe grade de sugestões: quem aparece é o <CartaoDeFim>.
 */
export const PlayerSeguro: React.FC<{video: VideoFicticio; progresso: number; frameDoVideo: number}> = ({video, progresso, frameDoVideo}) => {
  const {largura, altura} = TELA_DEITADA;
  return (
    <div style={{width: largura, height: altura, position: 'relative', background: '#14121A', overflow: 'hidden'}}>
      <TelaDoVideo video={video} frame={frameDoVideo} />
      <div style={{position: 'absolute', left: 22, right: 22, bottom: 16, height: 7, borderRadius: 999, background: 'rgba(255,255,255,.45)'}}>
        <div style={{width: `${progresso * 100}%`, height: '100%', borderRadius: 999, background: cor.pinkDeep}} />
        <div
          style={{
            position: 'absolute',
            left: `calc(${progresso * 100}% - 8px)`,
            top: -5,
            width: 17,
            height: 17,
            borderRadius: 999,
            background: '#fff',
            boxShadow: '0 2px 0 rgba(0,0,0,.2)',
          }}
        />
      </div>
    </div>
  );
};

/**
 * Cartão de fim como o do código (`_cardDeFim` com fila): 🐰, "A seguir",
 * título do próximo e três pontos pulsando no rosa forte. Depois o próximo começa.
 */
export const CartaoDeFim: React.FC<{proximo: VideoFicticio}> = ({proximo}) => {
  const frame = useCurrentFrame();
  const {fps} = useVideoConfig();
  const {largura, altura} = TELA_DEITADA;
  return (
    <div
      style={{
        width: largura,
        height: altura,
        background: '#1B1822',
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        justifyContent: 'center',
        fontFamily: fonte.corpo,
      }}
    >
      {/* Proporções do código ampliadas ~1,5× — a tela do celular ocupa só parte do vídeo vertical. */}
      <span style={{fontSize: 84, lineHeight: 1, fontFamily: fonte.emoji}}>🐰</span>
      <div style={{color: 'rgba(255,255,255,.7)', fontSize: 24, marginTop: 14, fontWeight: 700}}>A seguir</div>
      <div style={{color: '#fff', fontSize: 42, fontWeight: 800, marginTop: 2}}>{proximo.titulo}</div>
      <div style={{display: 'flex', gap: 14, marginTop: 20}}>
        {[0, 1, 2].map((i) => {
          const s = interpolate(Math.sin((frame / fps) * 2 * Math.PI * 1.4 - i * 0.9), [-1, 1], [0.6, 1.15]);
          return <div key={i} style={{width: 16, height: 16, borderRadius: 999, background: cor.pinkDeep, transform: `scale(${s})`}} />;
        })}
      </div>
    </div>
  );
};
