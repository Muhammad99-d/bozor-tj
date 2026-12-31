import { Platform } from 'react-native';
import { AdminStats, ChatMessage, Listing, User } from './types';

// Android emulator uses 10.0.2.2 to reach host localhost; web & iOS simulator use localhost
export const API_BASE =
  Platform.OS === 'android' ? 'http://10.0.2.2:4000/api' : 'http://localhost:4000/api';

async function request<T>(path: string, options?: RequestInit): Promise<T> {
  const res = await fetch(`${API_BASE}${path}`, {
    headers: { 'Content-Type': 'application/json' },
    ...options,
  });
  const data = await res.json();
  if (!res.ok) {
    throw new Error(data.error || 'Request failed');
  }
  return data as T;
}

export const api = {
  login: (phone: string, password: string) =>
    request<{ user: User; token: string }>('/auth/login', {
      method: 'POST',
      body: JSON.stringify({ phone, password }),
    }),

  register: (name: string, phone: string, password: string, city: string) =>
    request<{ user: User; token: string }>('/auth/register', {
      method: 'POST',
      body: JSON.stringify({ name, phone, password, city }),
    }),

  getListings: (params: Record<string, string | undefined> = {}) => {
    const qs = new URLSearchParams();
    Object.entries(params).forEach(([k, v]) => {
      if (v !== undefined && v !== '') qs.append(k, v);
    });
    const query = qs.toString();
    return request<{ listings: Listing[] }>(`/listings${query ? `?${query}` : ''}`);
  },

  createListing: (payload: Partial<Listing>) =>
    request<{ listing: Listing }>('/listings', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  updateListing: (id: string, payload: Partial<Listing>) =>
    request<{ listing: Listing }>(`/listings/${id}`, {
      method: 'PATCH',
      body: JSON.stringify(payload),
    }),

  deleteListing: (id: string) =>
    request<{ deleted: boolean }>(`/listings/${id}`, { method: 'DELETE' }),

  getFavorites: (userId: string) =>
    request<{ favorites: string[] }>(`/favorites/${userId}`),

  toggleFavorite: (userId: string, listingId: string) =>
    request<{ favorites: string[] }>(`/favorites/${userId}/toggle`, {
      method: 'POST',
      body: JSON.stringify({ listingId }),
    }),

  getMessages: (userId: string) =>
    request<{ messages: ChatMessage[] }>(`/messages/${userId}`),

  sendMessage: (payload: Omit<ChatMessage, 'id' | 'createdAt'>) =>
    request<{ message: ChatMessage }>('/messages', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  getAdminStats: () => request<AdminStats>('/admin/stats'),
};
