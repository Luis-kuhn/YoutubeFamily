import React from 'react';
import {AbsoluteFill, useCurrentFrame} from 'remotion';
import {cor} from './cores';
import {fonte} from './fontes';
import {entrada} from './movimento';
import {Mascote} from './Mascote';
import {Fundo} from './Fundo';

/**
 * C1 — cartão do coelho (§9). "Baixe grátis" só quando o preço estiver
 * confirmado; até lá, `rodape` diz apenas onde baixar.
 */
export const CtaCoelho: React.FC<{rodape?: string}> = ({rodape = 'Baixe pelo link na bio'}) => {
  const frame = useCurrentFrame();
  const a = entrada(frame, 0);
  const b = entrada(frame, 5);
  const c = entrada(frame, 10);
  const d = entrada(frame, 15);
  return (
    <Fundo cor={cor.pink} opacidadeNuvens={0.55}>
      <AbsoluteFill style={{alignItems: 'center', fontFamily: fonte.titulo}}>
        <div style={{position: 'absolute', top: 330, fontWeight: 800, fontSize: 128, color: cor.ink, transform: `scale(${a})`, letterSpacing: -2}}>
          SafeYoutube
        </div>
        <div style={{position: 'absolute', top: 520, transform: `scale(${b})`}}>
          <Mascote tamanho={420} disco="rgba(255,255,255,.55)" />
        </div>
        <div
          style={{
            position: 'absolute',
            top: 1000,
            background: '#fff',
            borderRadius: 999,
            padding: '26px 52px 20px',
            fontWeight: 800,
            fontSize: 62,
            color: cor.ink,
            boxShadow: '0 8px 0 rgba(160,140,180,.3)',
            transform: `scale(${c}) rotate(-1.5deg)`,
          }}
        >
          Você escolhe. Eles assistem.
        </div>
        <div style={{position: 'absolute', top: 1170, fontFamily: fonte.corpo, fontWeight: 800, fontSize: 46, color: cor.ink, opacity: d}}>
          {rodape}
        </div>
      </AbsoluteFill>
    </Fundo>
  );
};
