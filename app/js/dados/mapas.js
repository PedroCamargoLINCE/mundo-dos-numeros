// Junta os mapas de todas as regiões. Símbolos do chão em docs/PLANO.md.
import { VILA, POMAR, PONTE } from './regioes/vila.js';
export const MAPAS = { ...VILA, ...POMAR, ...PONTE };
