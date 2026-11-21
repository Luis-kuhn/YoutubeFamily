// Paleta do app — mesmos hex de lib/kid/cores.dart (§4 do guia).
export const cor = {
  cream: '#FFF7EC',
  pink: '#FFB4C6',
  pinkDeep: '#FF8FAE',
  sky: '#9FE0E8',
  skyDeep: '#6FCBD8',
  sun: '#FFD866',
  sunDeep: '#FFC233',
  mint: '#B7EAC0',
  mintDeep: '#8EDD9E',
  grape: '#D9BCEF',
  grapeDeep: '#C79BE6',
  ink: '#4A4458',
  inkSoft: '#7A7288',
  branco: '#FFFFFF',
  // "Lá fora" — só nas cenas do problema, nunca dentro do app.
  foraEscuro: '#2B2A33',
  foraMedio: '#55535F',
  alerta: '#E5484D',
} as const;

export type NomeDaCor = keyof typeof cor;

/** Sombra-adesivo: sólida, sem blur. */
export const sombra = (y = 6, escuro = false) =>
  escuro ? `0 ${y + 2}px 0 rgba(0,0,0,.25)` : `0 ${y}px 0 rgba(160,140,180,.13)`;
