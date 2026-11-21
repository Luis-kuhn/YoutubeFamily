import React from 'react';
import {useCurrentFrame, useVideoConfig} from 'remotion';

export type Expressao = 'feliz' | 'surpreso' | 'sono' | 'bravo';

/**
 * Coelhinho — formas copiadas ponto a ponto de lib/kid/mascote.dart (viewBox 100×100).
 * `bob`: sobe 8 px e gira −2°→2° em ciclo de 2,6 s. Pisca sozinho a cada ~3 s.
 */
export const Mascote: React.FC<{
  tamanho?: number;
  expressao?: Expressao;
  bob?: boolean;
  disco?: string;
  piscar?: boolean;
}> = ({tamanho = 200, expressao = 'feliz', bob = true, disco, piscar = true}) => {
  const frame = useCurrentFrame();
  const {fps} = useVideoConfig();
  const fase = ((frame / fps) % 2.6) / 2.6;
  const sobe = bob ? -8 * (tamanho / 200) * (0.5 - 0.5 * Math.cos(fase * 2 * Math.PI)) : 0;
  const gira = bob ? -2 + 4 * (0.5 - 0.5 * Math.cos(fase * 2 * Math.PI)) : 0;
  const piscando = piscar && expressao === 'feliz' && frame % 95 >= 90;
  const orelha = expressao === 'surpreso' ? 6 : 0;

  const olho = (cx: number) =>
    expressao === 'sono' ? (
      <path d={`M${cx - 5} ${52} Q${cx} ${56} ${cx + 5} ${52}`} stroke="#4A4458" strokeWidth={2.4} fill="none" strokeLinecap="round" />
    ) : piscando ? (
      <path d={`M${cx - 4.5} 52 L${cx + 4.5} 52`} stroke="#4A4458" strokeWidth={3} strokeLinecap="round" />
    ) : (
      <>
        <circle cx={cx} cy={52} r={4.5} fill="#4A4458" />
        <circle cx={cx + 1.5} cy={50.5} r={1.3} fill="#fff" />
      </>
    );

  return (
    <div style={{width: tamanho, height: tamanho, transform: `translateY(${sobe}px) rotate(${gira}deg)`, position: 'relative'}}>
      {disco && (
        <div style={{position: 'absolute', inset: '6%', borderRadius: 999, background: disco}} />
      )}
      <svg viewBox="0 0 100 100" width={tamanho} height={tamanho} style={{position: 'absolute', inset: 0, overflow: 'visible'}}>
        <g transform={`rotate(${-orelha} 35 40)`}>
          <ellipse cx={35} cy={18} rx={9} ry={22} fill="#FFD6E1" />
          <ellipse cx={35} cy={18} rx={5} ry={16} fill="#FF9FB8" />
        </g>
        <g transform={`rotate(${orelha} 63 36)`}>
          <ellipse cx={63} cy={14} rx={9} ry={22} fill="#FFD6E1" />
          <ellipse cx={63} cy={14} rx={5} ry={16} fill="#FF9FB8" />
        </g>
        <circle cx={50} cy={55} r={34} fill="#FFF3F6" />
        {olho(38)}
        {olho(62)}
        {expressao === 'bravo' && (
          <>
            <path d="M32 43 L42 46" stroke="#4A4458" strokeWidth={2.2} strokeLinecap="round" />
            <path d="M68 43 L58 46" stroke="#4A4458" strokeWidth={2.2} strokeLinecap="round" />
          </>
        )}
        <ellipse cx={30} cy={63} rx={5} ry={3.4} fill="#FFC2D1" />
        <ellipse cx={70} cy={63} rx={5} ry={3.4} fill="#FFC2D1" />
        <ellipse cx={50} cy={60} rx={4} ry={3} fill="#FF8FAE" />
        {expressao === 'surpreso' ? (
          <circle cx={50} cy={68} r={3} fill="#4A4458" />
        ) : (
          <path d="M46 66 Q50 71 54 66" stroke="#4A4458" strokeWidth={2.2} fill="none" strokeLinecap="round" />
        )}
      </svg>
    </div>
  );
};
