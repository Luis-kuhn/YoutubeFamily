import React from 'react';
import {interpolate, spring, useCurrentFrame, useVideoConfig} from 'remotion';

/**
 * Marcador de toque (§5): círculo branco 85% com anel. Chega ao alvo antes do
 * toque, afunda 1→0.8→1 em 8 quadros e solta uma onda.
 */
export const Dedo: React.FC<{
  de: {x: number; y: number};
  para: {x: number; y: number};
  chegaEm: number;
  tocaEm: number;
  saiEm?: number;
  tamanho?: number;
}> = ({de, para, chegaEm, tocaEm, saiEm, tamanho = 70}) => {
  const frame = useCurrentFrame();
  const {fps} = useVideoConfig();
  const ida = spring({frame: frame - chegaEm, fps, config: {damping: 16, stiffness: 120}});
  const x = interpolate(ida, [0, 1], [de.x, para.x]);
  const y = interpolate(ida, [0, 1], [de.y, para.y]);
  const aperto = interpolate(frame, [tocaEm, tocaEm + 4, tocaEm + 8], [1, 0.8, 1], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
  const onda = interpolate(frame, [tocaEm, tocaEm + 14], [0, 1], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
  const visivel = frame >= chegaEm - 1 && (saiEm === undefined || frame < saiEm);
  const some = saiEm === undefined ? 1 : interpolate(frame, [saiEm - 6, saiEm], [1, 0], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
  if (!visivel) return null;
  return (
    <div style={{position: 'absolute', left: x - tamanho / 2, top: y - tamanho / 2, width: tamanho, height: tamanho, opacity: some, pointerEvents: 'none'}}>
      {frame >= tocaEm && onda < 1 && (
        <div
          style={{
            position: 'absolute',
            inset: 0,
            borderRadius: 999,
            border: '5px solid #fff',
            transform: `scale(${1 + onda * 1.4})`,
            opacity: 1 - onda,
          }}
        />
      )}
      <div
        style={{
          position: 'absolute',
          inset: 0,
          borderRadius: 999,
          background: 'rgba(255,255,255,.85)',
          border: '4px solid rgba(74,68,88,.55)',
          boxShadow: '0 6px 0 rgba(74,68,88,.2)',
          transform: `scale(${aperto})`,
        }}
      />
    </div>
  );
};
