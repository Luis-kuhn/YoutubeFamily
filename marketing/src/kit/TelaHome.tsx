import React from 'react';
import {cor} from './cores';
import {fonte} from './fontes';
import {Mascote} from './Mascote';
import {CardDeVideo} from './CardDeVideo';
import type {VideoFicticio} from './catalogo';
import {TELA_DEITADA} from './Celular';

export type Prateleira = {titulo: string; videos: VideoFicticio[]};

/**
 * Home da criança em paisagem, recriada de lib/telas/home_crianca.dart:
 * rail lateral branco (🔍 Buscar · 🙂 Perfil), "Oi, {nome}! 🌈" + mascote,
 * "O que vamos assistir hoje?", busca e prateleiras.
 * `destaque` = [prateleira, card] que está sendo tocado (escala + borda ink).
 */
export const TelaHome: React.FC<{
  nome: string;
  prateleiras: Prateleira[];
  destaque?: [number, number, number]; // [prateleira, card, intensidade 0–1]
}> = ({nome, prateleiras, destaque}) => {
  const {largura, altura} = TELA_DEITADA;
  return (
    <div style={{width: largura, height: altura, position: 'relative', background: cor.cream, fontFamily: fonte.corpo}}>
      {/* rail lateral */}
      <div
        style={{
          position: 'absolute',
          left: 10,
          top: 10,
          bottom: 10,
          width: 64,
          background: '#fff',
          borderRadius: 22,
          boxShadow: '0 6px 18px rgba(120,100,150,.22)',
          display: 'flex',
          flexDirection: 'column',
          alignItems: 'center',
          paddingTop: 16,
          gap: 12,
        }}
      >
        {[
          {e: '🔍', c: cor.sky},
          {e: '🙂', c: cor.pink},
        ].map((i) => (
          <div key={i.e} style={{width: 44, height: 44, borderRadius: 999, background: i.c, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 22}}>
            {i.e}
          </div>
        ))}
      </div>

      <div style={{position: 'absolute', left: 94, right: 0, top: 14}}>
        <div style={{display: 'flex', alignItems: 'flex-start', paddingRight: 18}}>
          <div style={{flex: 1}}>
            <div style={{fontWeight: 800, fontSize: 28, color: cor.ink, lineHeight: 1.1}}>Oi, {nome}! 🌈</div>
            <div style={{fontWeight: 800, fontSize: 15, color: cor.inkSoft, marginTop: 2}}>O que vamos assistir hoje?</div>
            <div
              style={{
                marginTop: 9,
                height: 34,
                width: 380,
                borderRadius: 999,
                background: '#fff',
                display: 'flex',
                alignItems: 'center',
                gap: 8,
                padding: '0 14px',
                boxShadow: '0 4px 0 rgba(160,140,180,.13)',
              }}
            >
              <span style={{fontSize: 15}}>🔍</span>
              <span style={{fontWeight: 700, fontSize: 14, color: '#C9C2D6'}}>Procurar desenhos, músicas...</span>
            </div>
          </div>
          <Mascote tamanho={62} />
        </div>

        {prateleiras.map((p, pi) => (
          <div key={p.titulo} style={{marginTop: pi === 0 ? 14 : 18}}>
            <div style={{fontWeight: 800, fontSize: 19, color: cor.ink, marginBottom: 7}}>{p.titulo}</div>
            <div style={{display: 'flex', gap: 14, paddingLeft: 2}}>
              {p.videos.map((v, vi) => (
                <CardDeVideo key={v.titulo} video={v} largura={176} destaque={destaque && destaque[0] === pi && destaque[1] === vi ? destaque[2] : 0} />
              ))}
            </div>
          </div>
        ))}
      </div>
      <div style={{position: 'absolute', left: 0, right: 0, top: altura, height: 1}} />
    </div>
  );
};

/** Posição (em px da tela deitada) do centro de um card da home — para o <Dedo> mirar. */
export const centroDoCard = (prateleira: number, card: number) => ({
  x: 94 + 2 + card * (176 + 14) + 88,
  y: 14 + 108 + 14 + 26 + prateleira * 172 + 50,
});
