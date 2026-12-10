import * as z from 'zod';

/** Useful BYOND type: for typepaths */
export const typepath = z.stringFormat(
  'typepath',
  /^(\/[_a-zA-Z][_a-zA-Z0-9]*)(\/[_a-zA-Z][_a-zA-Z0-9]*)*$/,
);

/** Useful BYOND type: for refs */
export const ref = z.stringFormat('ref', /^\[0x[0-9a-f]+\]$/);
