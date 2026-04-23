// ════════════════════════════════════════════════════
// KLiPD by BMG — Brand Tokens (JS/TS)
// Use in React Native and Next.js components.
// Import: import { colors, fonts, spacing } from '@/brand/brand.tokens'
// Logo asset: assets/KLiPD-Logo.png (repo root)
// ════════════════════════════════════════════════════

export const colors = {
  // Core brand
  blue:        '#1A56FF',
  blueDark:    '#1238CC',
  blueLight:   '#2F6AFF',
  bluePale:    '#EEF3FF',

  orange:      '#F5A800',
  orangeDark:  '#D48C00',
  orangePale:  '#FFF8E6',

  white:       '#FFFFFF',
  offWhite:    '#F5F7FF',

  // Neutrals
  text:        '#0D1B4B',
  textMuted:   '#7A88B8',
  border:      '#DDE3F7',
  surface:     '#FFFFFF',

  // Status
  green:       '#22C55E',
  red:         '#EF4444',
  yellow:      '#FBBF24',

  // Shop overrides (set per deployment via config)
  shopPrimary:   '#1A56FF',
  shopSecondary: '#F5A800',
} as const;

export const fonts = {
  display: 'BarlowCondensed',   // Headers, logo, stats
  body:    'DMSans',            // All body copy and UI text
} as const;

export const fontSizes = {
  xs:   10,
  sm:   12,
  base: 14,
  md:   16,
  lg:   18,
  xl:   22,
  '2xl': 28,
  '3xl': 36,
} as const;

export const fontWeights = {
  light:    '300',
  regular:  '400',
  medium:   '500',
  semibold: '600',
  bold:     '700',
  extrabold: '800',
} as const;

export const spacing = {
  1:  4,
  2:  8,
  3:  12,
  4:  16,
  5:  20,
  6:  24,
  8:  32,
  10: 40,
  12: 48,
} as const;

export const radii = {
  sm:   8,
  md:   12,
  lg:   16,
  xl:   24,
  full: 9999,
} as const;

export const shadows = {
  sm: {
    shadowColor:   '#1A56FF',
    shadowOffset:  { width: 0, height: 2 },
    shadowOpacity: 0.08,
    shadowRadius:  8,
    elevation: 2,
  },
  md: {
    shadowColor:   '#1A56FF',
    shadowOffset:  { width: 0, height: 4 },
    shadowOpacity: 0.12,
    shadowRadius:  20,
    elevation: 4,
  },
  lg: {
    shadowColor:   '#1A56FF',
    shadowOffset:  { width: 0, height: 8 },
    shadowOpacity: 0.18,
    shadowRadius:  40,
    elevation: 8,
  },
} as const;

export const zIndex = {
  base:    1,
  nav:     100,
  overlay: 290,
  sheet:   300,
  modal:   400,
  toast:   500,
} as const;

// Plan tiers — used for feature gating
export const plans = {
  basic: {
    label:       'Basic',
    maxBarbers:  6,
    whiteLabel:  false,
    layoutEditor: false,
    analytics:   false,
    smsReminders: false,
    barberLogins: false,
  },
  premium: {
    label:       'Premium',
    maxBarbers:  Infinity,
    whiteLabel:  true,
    layoutEditor: true,
    analytics:   true,
    smsReminders: true,
    barberLogins: true,
  },
} as const;

export type PlanType = keyof typeof plans;
export type ColorKey = keyof typeof colors;
