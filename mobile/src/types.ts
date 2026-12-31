export type Language = 'ru' | 'tj' | 'en';

export type CategoryId =
  | 'all'
  | 'transport'
  | 'real_estate'
  | 'electronics'
  | 'home'
  | 'jobs'
  | 'services';

export type PromotionType = 'none' | 'top' | 'vip';
export type ListingStatus = 'approved' | 'pending' | 'rejected';
export type ItemCondition = 'new' | 'used';

export interface User {
  id: string;
  name: string;
  phone: string;
  city: string;
  role: 'user' | 'admin';
  createdAt: string;
}

export interface Listing {
  id: string;
  title: string;
  description: string;
  price: number;
  currency: 'TJS';
  category: Exclude<CategoryId, 'all'>;
  city: string;
  condition: ItemCondition;
  images: string[];
  sellerId: string;
  sellerName: string;
  sellerPhone: string;
  promotion: PromotionType;
  status: ListingStatus;
  views: number;
  createdAt: string;
}

export interface ChatMessage {
  id: string;
  listingId: string;
  listingTitle: string;
  senderId: string;
  senderName: string;
  receiverId: string;
  receiverName: string;
  text: string;
  createdAt: string;
}

export interface AdminStats {
  totalListings: number;
  approvedListings: number;
  pendingListings: number;
  vipListings: number;
  topListings: number;
  totalUsers: number;
  totalMessages: number;
}
