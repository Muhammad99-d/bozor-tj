import React from 'react';
import { Image, StyleSheet, Text, TouchableOpacity, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { COLORS, formatPriceTJS } from '../constants';
import { I18N } from '../i18n';
import { Language, Listing } from '../types';

interface Props {
  listing: Listing;
  lang: Language;
  isFavorite: boolean;
  onPress: () => void;
  onToggleFavorite: () => void;
  compact?: boolean;
}

export function ListingCard({
  listing,
  lang,
  isFavorite,
  onPress,
  onToggleFavorite,
  compact,
}: Props) {
  const t = I18N[lang];
  const cityLabel = t.cities[listing.city] || listing.city;

  return (
    <TouchableOpacity
      style={[
        styles.card,
        compact ? styles.cardCompact : styles.cardGrid,
        listing.promotion === 'vip' && styles.vipBorder,
      ]}
      onPress={onPress}
      activeOpacity={0.85}
    >
      <View style={styles.imageWrap}>
        <Image
          source={{ uri: listing.images[0] }}
          style={[styles.image, compact && styles.imageCompact]}
          resizeMode="cover"
        />
        {listing.promotion !== 'none' && (
          <View
            style={[
              styles.badge,
              listing.promotion === 'vip' ? styles.vipBadge : styles.topBadge,
            ]}
          >
            <Text style={styles.badgeText}>
              {listing.promotion === 'vip' ? 'VIP' : 'TOP'}
            </Text>
          </View>
        )}
        <TouchableOpacity
          style={styles.favBtn}
          onPress={onToggleFavorite}
          hitSlop={{ top: 8, bottom: 8, left: 8, right: 8 }}
        >
          <Ionicons
            name={isFavorite ? 'heart' : 'heart-outline'}
            size={18}
            color={isFavorite ? COLORS.danger : COLORS.text}
          />
        </TouchableOpacity>
      </View>

      <View style={styles.body}>
        <Text style={styles.price} numberOfLines={1}>
          {formatPriceTJS(listing.price)}
        </Text>
        <Text style={styles.title} numberOfLines={2}>
          {listing.title}
        </Text>
        <View style={styles.metaRow}>
          <Ionicons name="location-outline" size={12} color={COLORS.textMuted} />
          <Text style={styles.metaText} numberOfLines={1}>
            {cityLabel}
          </Text>
        </View>
      </View>
    </TouchableOpacity>
  );
}

const styles = StyleSheet.create({
  card: {
    backgroundColor: COLORS.card,
    borderRadius: 12,
    overflow: 'hidden',
    borderWidth: 1,
    borderColor: COLORS.border,
  },
  cardGrid: {
    flex: 1,
    margin: 5,
  },
  cardCompact: {
    width: 210,
    marginRight: 12,
  },
  vipBorder: {
    borderColor: COLORS.vipGold,
    borderWidth: 1.5,
  },
  imageWrap: {
    position: 'relative',
    backgroundColor: '#E5E7EB',
  },
  image: {
    width: '100%',
    height: 135,
  },
  imageCompact: {
    height: 125,
  },
  badge: {
    position: 'absolute',
    top: 8,
    left: 8,
    paddingHorizontal: 8,
    paddingVertical: 3,
    borderRadius: 6,
  },
  vipBadge: {
    backgroundColor: COLORS.vipGold,
  },
  topBadge: {
    backgroundColor: COLORS.topBlue,
  },
  badgeText: {
    color: '#FFFFFF',
    fontSize: 10,
    fontWeight: '800',
    letterSpacing: 0.5,
  },
  favBtn: {
    position: 'absolute',
    top: 8,
    right: 8,
    backgroundColor: 'rgba(255,255,255,0.9)',
    borderRadius: 16,
    width: 30,
    height: 30,
    alignItems: 'center',
    justifyContent: 'center',
  },
  body: {
    padding: 10,
    gap: 4,
  },
  price: {
    fontSize: 15,
    fontWeight: '800',
    color: COLORS.text,
  },
  title: {
    fontSize: 13,
    color: '#374151',
    lineHeight: 17,
    minHeight: 34,
  },
  metaRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 3,
    marginTop: 2,
  },
  metaText: {
    fontSize: 11,
    color: COLORS.textMuted,
  },
});
