import React from 'react';
import {cor} from './cores';

/** Tamanho útil da tela do celular deitado — as telas recriadas desenham nesse espaço. */
export const TELA_DEITADA = {largura: 856, altura: 396};

/**
 * Moldura de celular. O app só roda DEITADO (lib/main.dart trava em paisagem),
 * então toda interface recriada usa `deitado` (padrão). Em pé só para cena ilustrada.
 */
export const Celular: React.FC<{deitado?: boolean; children?: React.ReactNode; fundoTela?: string}> = ({
  deitado = true,
  children,
  fundoTela = cor.cream,
}) => {
  const borda = 12;
  const w = deitado ? TELA_DEITADA.largura + borda * 2 : 620;
  const h = deitado ? TELA_DEITADA.altura + borda * 2 : 1280;
  return (
    <div
      style={{
        width: w,
        height: h,
        borderRadius: deitado ? 56 : 64,
        background: cor.ink,
        padding: borda,
        boxShadow: '0 14px 0 rgba(74,68,88,.22)',
        position: 'relative',
      }}
    >
      <div
        style={{
          width: '100%',
          height: '100%',
          borderRadius: deitado ? 44 : 52,
          overflow: 'hidden',
          background: fundoTela,
          position: 'relative',
        }}
      >
        {children}
      </div>
      {/* câmera frontal, na borda curta */}
      <div
        style={{
          position: 'absolute',
          ...(deitado ? {left: 4, top: h / 2 - 7} : {top: 4, left: w / 2 - 7}),
          width: 8,
          height: 8,
          borderRadius: 999,
          background: '#2E2A38',
        }}
      />
    </div>
  );
};
