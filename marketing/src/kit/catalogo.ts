import {cor} from './cores';

// Catálogo fictício do guia (§11). Nada de canal real.
export type VideoFicticio = {titulo: string; emoji: string; cor: string; duracao: string};

export const catalogo = {
  sapinho: {titulo: 'A Dança do Sapinho', emoji: '🐸', cor: cor.mint, duracao: '3:12'},
  cores: {titulo: 'Canção das Cores', emoji: '🌈', cor: cor.pink, duracao: '2:48'},
  lua: {titulo: 'Boa Noite, Lua', emoji: '🌙', cor: cor.grape, duracao: '4:05'},
  ceu: {titulo: 'Por Que o Céu é Azul?', emoji: '☁️', cor: cor.sky, duracao: '5:30'},
  gato: {titulo: 'Como Desenhar um Gato', emoji: '🐱', cor: cor.sun, duracao: '6:14'},
  fazenda: {titulo: 'Os Bichos da Fazenda', emoji: '🐮', cor: cor.mint, duracao: '3:40'},
  hello: {titulo: 'Hello, Colors!', emoji: '🎨', cor: cor.sky, duracao: '2:21'},
  respira: {titulo: 'Respira Comigo', emoji: '🫧', cor: cor.grape, duracao: '3:00'},
  trem: {titulo: 'O Trem dos Números', emoji: '🚂', cor: cor.sun, duracao: '4:32'},
  dinos: {titulo: 'Dinossauros de Verdade', emoji: '🦖', cor: cor.mint, duracao: '7:08'},
} satisfies Record<string, VideoFicticio>;

/** Títulos genéricos "lá fora" — sempre em cinza. */
export const laFora = [
  {titulo: 'ABRINDO 100 OVOS SURPRESA!!!', emoji: '🥚'},
  {titulo: 'DESAFIO PROIBIDO 😱', emoji: '😱'},
  {titulo: 'NÃO ASSISTA À NOITE', emoji: '🌚'},
  {titulo: 'PEGADINHA NO IRMÃO', emoji: '🤡'},
  {titulo: 'COMPREI TUDO DA LOJA', emoji: '🛒'},
];
