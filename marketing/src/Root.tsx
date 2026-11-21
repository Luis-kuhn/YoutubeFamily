import React from 'react';
import {Composition} from 'remotion';
import {V01, duracaoV01} from './videos/V01';

// Um <Composition> por vídeo do plano (docs/marketing/INDICE.md): id "VNN".
export const Root: React.FC = () => (
  <>
    <Composition id="V01" component={V01} durationInFrames={duracaoV01} fps={30} width={1080} height={1920} />
  </>
);
