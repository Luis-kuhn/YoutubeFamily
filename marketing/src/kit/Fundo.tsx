import React from 'react';
import {AbsoluteFill, useCurrentFrame, useVideoConfig} from 'remotion';
import {noise2D} from '@remotion/noise';

/** Nuvem: três círculos fundidos, branca a 70%. */
export const Nuvem: React.FC<{largura: number; opacidade?: number}> = ({largura, opacidade = 0.7}) => {
  const a = largura;
  return (
    <div style={{position: 'relative', width: a, height: a * 0.5, opacity: opacidade}}>
      <div style={{position: 'absolute', left: 0, bottom: 0, width: a * 0.42, height: a * 0.32, borderRadius: 999, background: '#fff'}} />
      <div style={{position: 'absolute', left: a * 0.2, bottom: 0, width: a * 0.46, height: a * 0.48, borderRadius: 999, background: '#fff'}} />
      <div style={{position: 'absolute', right: 0, bottom: 0, width: a * 0.48, height: a * 0.34, borderRadius: 999, background: '#fff'}} />
      <div style={{position: 'absolute', left: a * 0.08, right: a * 0.06, bottom: 0, height: a * 0.2, borderRadius: 999, background: '#fff'}} />
    </div>
  );
};

const NUVENS = [
  {x: 60, y: 210, w: 260, v: 14},
  {x: 720, y: 330, w: 200, v: 18},
  {x: 380, y: 1520, w: 300, v: 12},
  {x: 820, y: 1680, w: 220, v: 16},
  {x: -80, y: 1180, w: 180, v: 20},
];

/** Fundo chapado + nuvens derivando 12–20 px/s (§5). */
export const Fundo: React.FC<{cor: string; nuvens?: boolean; opacidadeNuvens?: number; children?: React.ReactNode}> = ({
  cor,
  nuvens = true,
  opacidadeNuvens = 0.7,
  children,
}) => {
  const frame = useCurrentFrame();
  const {fps, width} = useVideoConfig();
  const t = frame / fps;
  return (
    <AbsoluteFill style={{background: cor, overflow: 'hidden'}}>
      {nuvens &&
        NUVENS.map((n, i) => {
          const volta = width + n.w + 200;
          const x = ((n.x + n.v * t + 100 + n.w) % volta) - n.w - 100;
          const y = n.y + noise2D(`nuvem${i}`, t * 0.15, 0) * 14;
          return (
            <div key={i} style={{position: 'absolute', left: x, top: y}}>
              <Nuvem largura={n.w} opacidade={opacidadeNuvens} />
            </div>
          );
        })}
      {children}
    </AbsoluteFill>
  );
};
