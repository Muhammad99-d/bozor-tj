import React from 'react';
import {
  Alert,
  Image,
  Linking,
  Modal,
  ScrollView,
  StyleSheet,
  Text,
  TouchableOpacity,
  View,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { COLORS, formatPriceTJS } from '../constants';
import { I18N } from '../i18n';
import { Language, Listing, User } from '../types';

interface Props {
  listing: Listing | null;
  lang: Language;
  currentUser: User | null;
  isFavorite: boolean;
  onClose: () => void;
  onToggleFavorite: (id: string) => void;
  onMessageSeller: (listing: Listing) => void;
  onPromoteVip: (id: string) => void;
}

export function ListingDetailModal({
  listing,
  lang,
  currentUser,
  isFavorite,
  onClose,
  onToggleFavorite,
  onMessageSeller,
  onPromoteVip,
}: Props) {
  if (!listing) return null;
  const t = I18N[lang];
  const isOwner = currentUser?.id === listing.sellerId;

  const handleCall = () => {
    const tel = `tel:${listing.sellerPhone.replace(/\s+/g, '')}`;
    Linking.openURL(tel).catch(() =>
      Alert.alert(t.callSeller, listing.sellerPhone)
    );
  };

  return (
    <Modal visible={!!listing} animationType="slide">
      <View style={styles.container}>
        <View style={styles.topBar}>
          <TouchableOpacity onPress={onClose} style={styles.iconBtn}>
            <Ionicons name="arrow-back" size={22} color={COLORS.text} />
          </TouchableOpacity>
          <Text style={styles.topTitle} numberOfLines={1}>
            {t.categories[listing.category]}
          </Text>
          <TouchableOpacity
            onPress={() => onToggleFavorite(listing.id)}
            style={styles.iconBtn}
          >
            <Ionicons
              name={isFavorite ? 'heart' : 'heart-outline'}
              size={22}
              color={isFavorite ? COLORS.danger : COLORS.text}
            />
          </TouchableOpacity>
        </View>

        <ScrollView contentContainerStyle={styles.scroll}>
          <Image
            source={{ uri: listing.images[0] }}
            style={styles.hero}
            resizeMode="cover"
          />

          <View style={styles.content}>
            <View style={styles.priceRow}>
              <Text style={styles.price}>{formatPriceTJS(listing.price)}</Text>
              {listing.promotion !== 'none' && (
                <View
                  style={[
                    styles.badge,
                    listing.promotion === 'vip' ? styles.vipBadge : styles.topBadge,
                  ]}
                >
                  <Text style={styles.badgeText}>
                    {listing.promotion.toUpperCase()}
                  </Text>
                </View>
              )}
            </View>

            <Text style={styles.title}>{listing.title}</Text>

            <View style={styles.metaRow}>
              <View style={styles.metaPill}>
                <Ionicons name="location-outline" size={14} color={COLORS.textMuted} />
                <Text style={styles.metaText}>
                  {t.cities[listing.city] || listing.city}
                </Text>
              </View>
              <View style={styles.metaPill}>
                <Ionicons name="pricetag-outline" size={14} color={COLORS.textMuted} />
                <Text style={styles.metaText}>{t[listing.condition]}</Text>
              </View>
              <View style={styles.metaPill}>
                <Ionicons name="eye-outline" size={14} color={COLORS.textMuted} />
                <Text style={styles.metaText}>
                  {listing.views} {t.views}
                </Text>
              </View>
            </View>

            <Text style={styles.desc}>{listing.description}</Text>

            <View style={styles.sellerCard}>
              <View style={styles.avatar}>
                <Ionicons name="person" size={22} color={COLORS.primary} />
              </View>
              <View style={{ flex: 1 }}>
                <Text style={styles.sellerLabel}>{t.seller}</Text>
                <Text style={styles.sellerName}>{listing.sellerName}</Text>
                <Text style={styles.sellerPhone}>{listing.sellerPhone}</Text>
              </View>
            </View>

            {isOwner && listing.promotion !== 'vip' && (
              <TouchableOpacity
                style={styles.vipBtn}
                onPress={() => onPromoteVip(listing.id)}
              >
                <Ionicons name="star" size={18} color="#FFFFFF" />
                <Text style={styles.vipBtnText}>{t.promoteVip}</Text>
              </TouchableOpacity>
            )}
          </View>
        </ScrollView>

        <View style={styles.footer}>
          <TouchableOpacity style={styles.callBtn} onPress={handleCall}>
            <Ionicons name="call" size={18} color="#FFFFFF" />
            <Text style={styles.footerBtnText}>{t.callSeller}</Text>
          </TouchableOpacity>
          <TouchableOpacity
            style={styles.chatBtn}
            onPress={() => onMessageSeller(listing)}
          >
            <Ionicons name="chatbubble-ellipses" size={18} color="#FFFFFF" />
            <Text style={styles.footerBtnText}>{t.chatSeller}</Text>
          </TouchableOpacity>
        </View>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: COLORS.bg },
  topBar: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 12,
    paddingVertical: 12,
    backgroundColor: COLORS.card,
    borderBottomWidth: 1,
    borderBottomColor: COLORS.border,
  },
  iconBtn: { padding: 6 },
  topTitle: { fontSize: 16, fontWeight: '700', color: COLORS.text, flex: 1, textAlign: 'center' },
  scroll: { paddingBottom: 24 },
  hero: { width: '100%', height: 270, backgroundColor: '#E5E7EB' },
  content: { padding: 16, gap: 12 },
  priceRow: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  price: { fontSize: 24, fontWeight: '900', color: COLORS.text },
  badge: { paddingHorizontal: 10, paddingVertical: 4, borderRadius: 8 },
  vipBadge: { backgroundColor: COLORS.vipGold },
  topBadge: { backgroundColor: COLORS.topBlue },
  badgeText: { color: '#FFFFFF', fontWeight: '800', fontSize: 12 },
  title: { fontSize: 18, fontWeight: '700', color: COLORS.text, lineHeight: 24 },
  metaRow: { flexDirection: 'row', flexWrap: 'wrap', gap: 8 },
  metaPill: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
    backgroundColor: COLORS.card,
    paddingHorizontal: 10,
    paddingVertical: 6,
    borderRadius: 8,
    borderWidth: 1,
    borderColor: COLORS.border,
  },
  metaText: { fontSize: 12, color: COLORS.textMuted, fontWeight: '600' },
  desc: { fontSize: 15, color: '#374151', lineHeight: 22 },
  sellerCard: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    backgroundColor: COLORS.card,
    padding: 14,
    borderRadius: 12,
    borderWidth: 1,
    borderColor: COLORS.border,
  },
  avatar: {
    width: 44,
    height: 44,
    borderRadius: 22,
    backgroundColor: COLORS.primarySoft,
    alignItems: 'center',
    justifyContent: 'center',
  },
  sellerLabel: { fontSize: 11, color: COLORS.textMuted },
  sellerName: { fontSize: 15, fontWeight: '700', color: COLORS.text },
  sellerPhone: { fontSize: 13, color: COLORS.primary, fontWeight: '600' },
  vipBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
    backgroundColor: COLORS.vipGold,
    paddingVertical: 12,
    borderRadius: 10,
  },
  vipBtnText: { color: '#FFFFFF', fontWeight: '800', fontSize: 14 },
  footer: {
    flexDirection: 'row',
    gap: 10,
    padding: 12,
    backgroundColor: COLORS.card,
    borderTopWidth: 1,
    borderTopColor: COLORS.border,
  },
  callBtn: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
    backgroundColor: COLORS.success,
    height: 46,
    borderRadius: 10,
  },
  chatBtn: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
    backgroundColor: COLORS.primary,
    height: 46,
    borderRadius: 10,
  },
  footerBtnText: { color: '#FFFFFF', fontWeight: '700', fontSize: 15 },
});
