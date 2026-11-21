import React from 'react';
import {cor} from './cores';
import {fonte} from './fontes';
import type {VideoFicticio} from './catalogo';

/**
 * Card como o do app (lib/kid/video_card.dart): fundo branco, borda colorida,
 * miniatura 16:9 pastel com emoji, selo de duração, título em Nunito 800.
 */
export const CardDeVideo: React.FC<{video: VideoFicticio; largura?: number; destaque?: number}> = ({
  video,
  largura = 190,
  destaque = 0,
}) => {
  const k = largura / 190;
  return (
    <div
      style={{
        width: largura,
        background: '#fff',
        borderRadius: 18 * k,
        border: `${3 * k}px solid ${destaque ? cor.ink : video.cor}`,
        boxShadow: `0 ${5 * k}px 0 rgba(160,140,180,.18)`,
        overflow: 'hidden',
        transform: `scale(${1 + destaque * 0.06})`,
        flexShrink: 0,
      }}
    >
      <div style={{height: (largura - 6 * k) * (9 / 16), background: video.cor, position: 'relative', display: 'flex', alignItems: 'center', justifyContent: 'center'}}>
        <span style={{fontSize: 52 * k, fontFamily: fonte.emoji, lineHeight: 1}}>{video.emoji}</span>
        <span
          style={{
            position: 'absolute',
            right: 6 * k,
            bottom: 6 * k,
            background: 'rgba(74,68,88,.75)',
            color: '#fff',
            borderRadius: 999,
            padding: `${1 * k}px ${7 * k}px`,
            fontFamily: fonte.corpo,
            fontWeight: 800,
            fontSize: 10 * k,
          }}
        >
          {video.duracao}
        </span>
      </div>
      <div style={{padding: `${7 * k}px ${9 * k}px ${9 * k}px`, fontFamily: fonte.corpo, fontWeight: 800, fontSize: 13 * k, lineHeight: 1.25, color: cor.ink, height: 2 * 13 * k * 1.25, overflow: 'hidden'}}>
        {video.titulo}
      </div>
    </div>
  );
};

/** Ficha em pé (dominó) — cena ilustrada, fora da interface. */
export const FichaDomino: React.FC<{
  titulo: string;
  emoji: string;
  fundo: string;
  cinza?: boolean;
  dessatura?: number;
  largura?: number;
  altura?: number;
}> = ({titulo, emoji, fundo, cinza = false, dessatura = 0, largura = 260, altura = 400}) => {
  const k = largura / 260;
  return (
    <div
      style={{
        width: largura,
        height: altura,
        borderRadius: 36 * k,
        background: cinza ? cor.foraMedio : '#fff',
        border: `${6 * k}px solid ${cinza ? '#6B6975' : fundo}`,
        boxShadow: cinza ? '0 8px 0 rgba(0,0,0,.25)' : '0 8px 0 rgba(160,140,180,.2)',
        overflow: 'hidden',
        display: 'flex',
        flexDirection: 'column',
        filter: dessatura ? `saturate(${1 - dessatura})` : undefined,
      }}
    >
      <div
        style={{
          height: altura * 0.62,
          background: cinza ? '#3B3A44' : fundo,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
        }}
      >
        <span style={{fontSize: 130 * k, fontFamily: fonte.emoji, lineHeight: 1, filter: cinza ? 'grayscale(1) brightness(.85)' : undefined}}>{emoji}</span>
      </div>
      <div
        style={{
          flex: 1,
          display: 'flex',
          alignItems: 'center',
          padding: `0 ${18 * k}px`,
          fontFamily: cinza ? fonte.titulo : fonte.corpo,
          fontWeight: 800,
          fontSize: (cinza ? 30 : 32) * k,
          lineHeight: 1.05,
          color: cinza ? '#D8D6DE' : cor.ink,
        }}
      >
        {titulo}
      </div>
    </div>
  );
};
