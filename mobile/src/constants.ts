import { CategoryId } from './types';

export const COLORS = {
  primary: '#FF6B00', // Somon-inspired vibrant orange
  primaryDark: '#E05A00',
  primarySoft: '#FFF2E8',
  vipGold: '#F59E0B',
  vipBg: '#FEF3C7',
  topBlue: '#2563EB',
  topBg: '#DBEAFE',
  bg: '#F4F6F8',
  card: '#FFFFFF',
  text: '#111827',
  textMuted: '#6B7280',
  border: '#E5E7EB',
  success: '#16A34A',
  danger: '#DC2626',
};

export const CITIES = [
  'Dushanbe',
  'Khujand',
  'Bokhtar',
  'Kulob',
  'Istaravshan',
  'Tursunzoda',
  'Khorog',
  'Panjakent',
];

export const CATEGORIES: { id: CategoryId; icon: string }[] = [
  { id: 'all', icon: 'apps' },
  { id: 'transport', icon: 'car-sport' },
  { id: 'real_estate', icon: 'home' },
  { id: 'electronics', icon: 'phone-portrait' },
  { id: 'home', icon: 'bed' },
  { id: 'jobs', icon: 'briefcase' },
  { id: 'services', icon: 'construct' },
];

export function formatPriceTJS(price: number): string {
  return `${price.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ' ')} сомони`;
}
