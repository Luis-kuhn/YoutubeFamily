import {loadFont as baloo} from '@remotion/google-fonts/Baloo2';
import {loadFont as nunito} from '@remotion/google-fonts/Nunito';

const EMOJI = '"Apple Color Emoji", "Noto Color Emoji", "Segoe UI Emoji"';

const b = baloo('normal', {weights: ['800'], subsets: ['latin', 'latin-ext']});
const n = nunito('normal', {weights: ['700', '800'], subsets: ['latin', 'latin-ext']});

export const fonte = {
  titulo: `${b.fontFamily}, ${EMOJI}`,
  corpo: `${n.fontFamily}, ${EMOJI}`,
  emoji: EMOJI,
};
