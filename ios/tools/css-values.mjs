// Reads the CSS values tokens.json is written in: a length in px, a hex colour,
// and a box-shadow. Each gives back plain numbers and strings.

/**
 * A length in px as a number: `"16px"` is 16.
 *
 * Used by: generate-tokens.mjs, for type sizes, spacing, radii and sizes; and
 * shadowLayers.
 */
export const px = (v) => Number(String(v).replace('px', ''));

/**
 * A hex colour as the components a colour set writes: `#1d1a160f` is red `0x1D`,
 * green `0x1A`, blue `0x16` and alpha `0.059`.
 *
 * Used by: generate-tokens.mjs, for the colour sets; and shadowLayers.
 */
export function colorComponents(hex) {
  const h = hex.replace('#', '');
  const p = h.length === 3 ? h.split('').map((c) => c + c) : h.match(/../g);
  return {
    red: `0x${p[0].toUpperCase()}`,
    green: `0x${p[1].toUpperCase()}`,
    blue: `0x${p[2].toUpperCase()}`,
    alpha: p[3] ? (parseInt(p[3], 16) / 255).toFixed(3) : '1.000',
  };
}

// A layer of a CSS box-shadow: `x y blur [spread] #colour`, in px. The first
// layer of a shadow is drawn on top.
const SHADOW_LAYER =
  /^(-?\d+(?:px)?)\s+(-?\d+(?:px)?)\s+(\d+(?:px)?)(?:\s+(-?\d+(?:px)?))?\s+(#[0-9a-f]{6}(?:[0-9a-f]{2})?)$/i;

/**
 * Reads one CSS box-shadow into its layers, and throws on a layer it can't read,
 * such as `inset` or an `rgba()` colour. `"0 1px 2px #1d1a160f"` is one layer
 * with spread 0.
 *
 * Used by: generate-tokens.mjs, for MidadShadow.swift; and
 * generate-tokens.test.mjs.
 */
export function shadowLayers(css) {
  // A comma always separates layers here: a colour written with rgba() would
  // fail the pattern instead of being split.
  return css.split(',').map((part) => {
    const m = part.trim().match(SHADOW_LAYER);
    if (!m) throw new Error(`can't read the shadow layer "${part.trim()}"`);
    return {
      x: px(m[1]),
      y: px(m[2]),
      blur: px(m[3]),
      // CSS leaves the spread out when it is 0.
      spread: m[4] === undefined ? 0 : px(m[4]),
      color: colorComponents(m[5]),
    };
  });
}
