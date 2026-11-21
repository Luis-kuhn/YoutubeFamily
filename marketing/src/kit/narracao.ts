import {FPS} from './movimento';

export type Palavra = {texto: string; ini: number; fim: number};
export type Trecho = {id: string; arquivo: string; palavras: Palavra[]};

export const fimDaFala = (t: Trecho) => (t.palavras.length ? t.palavras[t.palavras.length - 1].fim : 0);

/** Quadros que a cena precisa: a fala inteira + folga (o guia pede ≥ 6 quadros). */
export const quadrosDaFala = (t: Trecho, folga = 9, minimo = 0) =>
  Math.max(minimo, Math.ceil(fimDaFala(t) * FPS) + folga);

/** n-ésima ocorrência (0 = primeira) de uma palavra, em segundos. */
export const quando = (t: Trecho, palavra: string, n = 0, campo: 'ini' | 'fim' = 'ini') => {
  const achadas = t.palavras.filter((p) => p.texto.toLowerCase() === palavra.toLowerCase());
  if (!achadas[n]) throw new Error(`"${palavra}" #${n} não está na fala ${t.id}`);
  return achadas[n][campo];
};

export const porId = (todos: Trecho[], id: string) => {
  const t = todos.find((x) => x.id === id);
  if (!t) throw new Error(`fala ${id} não existe`);
  return t;
};
