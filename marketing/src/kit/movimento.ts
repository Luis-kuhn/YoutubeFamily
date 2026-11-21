import {Easing, interpolate, spring} from 'remotion';

export const FPS = 30;

/** Entrada padrão do guia: spring com leve overshoot. */
export const entrada = (frame: number, inicio = 0, fps = FPS) =>
  spring({frame: frame - inicio, fps, config: {damping: 12, stiffness: 180}});

/** Saída padrão: 6 quadros, cúbica de entrada. */
export const saida = (frame: number, inicio: number, quadros = 6) =>
  interpolate(frame, [inicio, inicio + quadros], [1, 0], {
    easing: Easing.in(Easing.cubic),
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
  });

/** Zoom lento 100→104% de cena parada. */
export const zoomLento = (frame: number, duracao: number) =>
  interpolate(frame, [0, duracao], [1, 1.04], {extrapolateRight: 'clamp'});

export const seg = (s: number) => Math.round(s * FPS);
