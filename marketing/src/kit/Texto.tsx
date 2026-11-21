import React from 'react';
import {useCurrentFrame} from 'remotion';
import {cor} from './cores';
import {fonte} from './fontes';
import {entrada} from './movimento';
import type {Trecho} from './narracao';

/**
 * Gancho: título Baloo 2. Cada linha é uma lista de pedaços; um pedaço com
 * `pilula` ganha fundo colorido girado −2°. `animar=false` deixa tudo pronto no
 * quadro 0 — o primeiro quadro é a capa e precisa estar legível.
 */
export type Pedaco = {t: string; pilula?: string; corTexto?: string};

export const Gancho: React.FC<{
  linhas: Pedaco[][];
  tamanho?: number;
  corTexto?: string;
  animar?: boolean;
  inicio?: number;
  alinhar?: 'center' | 'left';
}> = ({linhas, tamanho = 118, corTexto = cor.ink, animar = true, inicio = 0, alinhar = 'center'}) => {
  const frame = useCurrentFrame();
  let k = 0;
  return (
    <div style={{fontFamily: fonte.titulo, fontWeight: 800, fontSize: tamanho, lineHeight: 0.98, color: corTexto, textAlign: alinhar}}>
      {linhas.map((linha, li) => (
        <div key={li} style={{display: 'flex', justifyContent: alinhar === 'center' ? 'center' : 'flex-start', flexWrap: 'wrap', gap: `0 ${tamanho * 0.24}px`, marginTop: li ? tamanho * 0.06 : 0}}>
          {linha.flatMap((p, pi) => {
            const palavras = p.pilula ? [p.t] : p.t.split(' ');
            return palavras.map((w, wi) => {
              const s = animar ? entrada(frame, inicio + 3 * k++) : 1;
              return (
                <span
                  key={`${pi}-${wi}`}
                  style={{
                    display: 'inline-block',
                    transform: `translateY(${(1 - s) * 40}px) scale(${0.7 + 0.3 * s})${p.pilula ? ' rotate(-2deg)' : ''}`,
                    opacity: Math.min(1, s * 1.4),
                    color: p.corTexto ?? corTexto,
                    ...(p.pilula
                      ? {background: p.pilula, borderRadius: 24, padding: `${tamanho * 0.02}px ${tamanho * 0.18}px ${tamanho * 0.06}px`, boxShadow: '0 6px 0 rgba(160,140,180,.25)'}
                      : {}),
                  }}
                >
                  {w}
                </span>
              );
            });
          })}
        </div>
      ))}
    </div>
  );
};

/** Pílula de texto de tela (rótulos, etiquetas). */
export const Pilula: React.FC<{texto: string; fundo: string; corTexto?: string; tamanho?: number; girar?: number; escala?: number}> = ({
  texto,
  fundo,
  corTexto = cor.ink,
  tamanho = 54,
  girar = 0,
  escala = 1,
}) => (
  <div
    style={{
      display: 'inline-block',
      background: fundo,
      color: corTexto,
      fontFamily: fonte.titulo,
      fontWeight: 800,
      fontSize: tamanho,
      lineHeight: 1,
      padding: `${tamanho * 0.3}px ${tamanho * 0.55}px ${tamanho * 0.22}px`,
      borderRadius: 999,
      transform: `rotate(${girar}deg) scale(${escala})`,
      boxShadow: '0 8px 0 rgba(0,0,0,.14)',
      whiteSpace: 'nowrap',
    }}
  >
    {texto}
  </div>
);

/**
 * Legenda palavra a palavra (§5): Nunito 800 58 px, cream com contorno ink,
 * palavra ativa em sun, centrada em y=1380. Mostra a frase em grupos de até
 * 3 palavras, quebrando também nas pausas da fala.
 */
export const Legenda: React.FC<{trecho: Trecho; fps: number; y?: number}> = ({trecho, fps, y = 1380}) => {
  const frame = useCurrentFrame();
  const t = frame / fps;
  const ps = trecho.palavras;
  if (!ps.length) return null;

  const grupos: number[][] = [];
  ps.forEach((p, i) => {
    const g = grupos[grupos.length - 1];
    const pausa = i > 0 && p.ini - ps[i - 1].fim > 0.16;
    if (!g || g.length >= 3 || pausa) grupos.push([i]);
    else g.push(i);
  });
  const atual = ps.reduce((acc, p, i) => (p.ini <= t + 0.02 ? i : acc), -1);
  if (atual < 0 || t > ps[ps.length - 1].fim + 0.35) return null;
  const grupo = grupos.find((g) => g.includes(atual))!;

  return (
    <div style={{position: 'absolute', left: 60, right: 150, top: y - 60, height: 120, display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 30, flexWrap: 'wrap'}}>
      {grupo.map((i) => {
        const ativa = i === atual && t <= ps[i].fim + 0.1;
        return (
          <span
            key={i}
            style={{
              fontFamily: fonte.corpo,
              fontWeight: 800,
              fontSize: 62,
              color: ativa ? cor.sun : cor.cream,
              WebkitTextStroke: `11px ${cor.ink}`,
              paintOrder: 'stroke fill',
              transform: `scale(${ativa ? 1.06 : 1})`,
              display: 'inline-block',
              lineHeight: 1.1,
            }}
          >
            {ps[i].texto}
          </span>
        );
      })}
    </div>
  );
};
