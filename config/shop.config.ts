import type { ImageSourcePropType } from 'react-native';

import type { PlanType } from '../brand/brand.tokens';

/**
 * White-label deployment config. Change only this file per shop / EAS profile.
 * Values should align with the matching row in `public.shops` (see supabase/schema.sql).
 */
export const shopConfig = {
  /** UUID of the shop row in Supabase `shops.id` */
  shopId: '00000000-0000-0000-0000-000000000001',

  shopName: "Matt's Barbershop",

  shopSlug: 'matts-barbershop',

  primaryColor: '#1A56FF',

  secondaryColor: '#F5A800',

  /** Master or shop-specific logo bundled with the app */
  logoAsset: require('../assets/KLiPD-Logo.png') as ImageSourcePropType,

  plan: 'basic' as PlanType,
} as const;

export type ShopConfig = typeof shopConfig;
