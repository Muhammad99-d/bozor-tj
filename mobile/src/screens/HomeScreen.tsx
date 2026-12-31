import React, { useState } from 'react';
import {
  FlatList,
  Modal,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  TouchableOpacity,
  View,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { CATEGORIES, CITIES, COLORS } from '../constants';
import { I18N } from '../i18n';
import { CategoryId, Language, Listing } from '../types';
import { ListingCard } from '../components/ListingCard';

interface Props {
  listings: Listing[];
  lang: Language;
  setLang: (l: Language) => void;
  favorites: string[];
  onToggleFavorite: (id: string) => void;
  onSelectListing: (l: Listing) => void;
  searchMode?: boolean;
}

export function HomeScreen({
  listings,
  lang,
  setLang,
  favorites,
  onToggleFavorite,
  onSelectListing,
  searchMode,
}: Props) {
  const t = I18N[lang];
  const [query, setQuery] = useState('');
  const [category, setCategory] = useState<CategoryId>('all');
  const [city, setCity] = useState<string>('all');
  const [condition, setCondition] = useState<'all' | 'new' | 'used'>('all');
  const [minPrice, setMinPrice] = useState('');
  const [maxPrice, setMaxPrice] = useState('');
  const [filterVisible, setFilterVisible] = useState(false);

  const filtered = listings.filter((item) => {
    if (item.status !== 'approved') return false;
    if (category !== 'all' && item.category !== category) return false;
    if (city !== 'all' && item.city !== city) return false;
    if (condition !== 'all' && item.condition !== condition) return false;
    if (minPrice && item.price < Number(minPrice)) return false;
    if (maxPrice && item.price > Number(maxPrice)) return false;
    if (query.trim()) {
      const q = query.trim().toLowerCase();
      if (
        !item.title.toLowerCase().includes(q) &&
        !item.description.toLowerCase().includes(q) &&
        !item.city.toLowerCase().includes(q)
      ) {
        return false;
      }
    }
    return true;
  });

  const promoted = filtered.filter((l) => l.promotion === 'vip' || l.promotion === 'top');

  const resetFilters = () => {
    setCity('all');
    setCondition('all');
    setMinPrice('');
    setMaxPrice('');
  };

  return (
    <View style={styles.container}>
      {/* Top Brand & Language Bar */}
      <View style={styles.header}>
        <View>
          <Text style={styles.brand}>{t.appName}</Text>
          <Text style={styles.tagline}>{t.tagline}</Text>
        </View>
        <View style={styles.langRow}>
          {(['ru', 'tj', 'en'] as Language[]).map((l) => (
            <TouchableOpacity
              key={l}
              style={[styles.langBtn, lang === l && styles.langBtnActive]}
              onPress={() => setLang(l)}
            >
              <Text style={[styles.langText, lang === l && styles.langTextActive]}>
                {l.toUpperCase()}
              </Text>
            </TouchableOpacity>
          ))}
        </View>
      </View>

      {/* Search + Filter Bar */}
      <View style={styles.searchRow}>
        <View style={styles.searchBox}>
          <Ionicons name="search" size={18} color={COLORS.textMuted} />
          <TextInput
            style={styles.searchInput}
            placeholder={t.searchPlaceholder}
            placeholderTextColor={COLORS.textMuted}
            value={query}
            onChangeText={setQuery}
          />
          {query.length > 0 && (
            <TouchableOpacity onPress={() => setQuery('')}>
              <Ionicons name="close-circle" size={18} color={COLORS.textMuted} />
            </TouchableOpacity>
          )}
        </View>
        <TouchableOpacity
          style={styles.filterBtn}
          onPress={() => setFilterVisible(true)}
        >
          <Ionicons name="options-outline" size={20} color="#FFFFFF" />
        </TouchableOpacity>
      </View>

      <FlatList
        data={filtered}
        keyExtractor={(item) => item.id}
        numColumns={2}
        contentContainerStyle={styles.listContent}
        ListHeaderComponent={
          <View>
            {/* Categories Strip */}
            <ScrollView
              horizontal
              showsHorizontalScrollIndicator={false}
              contentContainerStyle={styles.catRow}
            >
              {CATEGORIES.map((cat) => {
                const active = category === cat.id;
                return (
                  <TouchableOpacity
                    key={cat.id}
                    style={[styles.catPill, active && styles.catPillActive]}
                    onPress={() => setCategory(cat.id)}
                  >
                    <Ionicons
                      name={cat.icon as any}
                      size={16}
                      color={active ? '#FFFFFF' : COLORS.primary}
                    />
                    <Text style={[styles.catText, active && styles.catTextActive]}>
                      {t.categories[cat.id]}
                    </Text>
                  </TouchableOpacity>
                );
              })}
            </ScrollView>

            {/* VIP / TOP Carousel (on Home tab) */}
            {!searchMode && promoted.length > 0 && (
              <View style={styles.section}>
                <View style={styles.sectionHeader}>
                  <Ionicons name="star" size={16} color={COLORS.vipGold} />
                  <Text style={styles.sectionTitle}>{t.vipSection}</Text>
                </View>
                <ScrollView
                  horizontal
                  showsHorizontalScrollIndicator={false}
                  contentContainerStyle={{ paddingHorizontal: 10 }}
                >
                  {promoted.map((item) => (
                    <ListingCard
                      key={item.id}
                      listing={item}
                      lang={lang}
                      compact
                      isFavorite={favorites.includes(item.id)}
                      onPress={() => onSelectListing(item)}
                      onToggleFavorite={() => onToggleFavorite(item.id)}
                    />
                  ))}
                </ScrollView>
              </View>
            )}

            <View style={styles.sectionHeader}>
              <Text style={styles.sectionTitle}>
                {t.latestSection} ({filtered.length})
              </Text>
            </View>
          </View>
        }
        ListEmptyComponent={
          <View style={styles.emptyBox}>
            <Ionicons name="search-outline" size={40} color={COLORS.textMuted} />
            <Text style={styles.emptyText}>{t.noListings}</Text>
          </View>
        }
        renderItem={({ item }) => (
          <ListingCard
            listing={item}
            lang={lang}
            isFavorite={favorites.includes(item.id)}
            onPress={() => onSelectListing(item)}
            onToggleFavorite={() => onToggleFavorite(item.id)}
          />
        )}
      />

      {/* Filter Modal */}
      <Modal visible={filterVisible} animationType="slide" transparent>
        <View style={styles.modalBackdrop}>
          <View style={styles.modalSheet}>
            <View style={styles.modalHeader}>
              <Text style={styles.modalTitle}>{t.filters}</Text>
              <TouchableOpacity onPress={() => setFilterVisible(false)}>
                <Ionicons name="close" size={24} color={COLORS.text} />
              </TouchableOpacity>
            </View>

            <Text style={styles.label}>{t.city}</Text>
            <ScrollView horizontal showsHorizontalScrollIndicator={false} style={{ marginBottom: 12 }}>
              <TouchableOpacity
                style={[styles.chip, city === 'all' && styles.chipActive]}
                onPress={() => setCity('all')}
              >
                <Text style={[styles.chipText, city === 'all' && styles.chipTextActive]}>
                  {t.allCities}
                </Text>
              </TouchableOpacity>
              {CITIES.map((c) => (
                <TouchableOpacity
                  key={c}
                  style={[styles.chip, city === c && styles.chipActive]}
                  onPress={() => setCity(c)}
                >
                  <Text style={[styles.chipText, city === c && styles.chipTextActive]}>
                    {t.cities[c] || c}
                  </Text>
                </TouchableOpacity>
              ))}
            </ScrollView>

            <Text style={styles.label}>{t.condition}</Text>
            <View style={styles.rowGap}>
              {(['all', 'new', 'used'] as const).map((cond) => (
                <TouchableOpacity
                  key={cond}
                  style={[styles.chip, condition === cond && styles.chipActive]}
                  onPress={() => setCondition(cond)}
                >
                  <Text style={[styles.chipText, condition === cond && styles.chipTextActive]}>
                    {t[cond]}
                  </Text>
                </TouchableOpacity>
              ))}
            </View>

            <View style={[styles.rowGap, { marginTop: 14 }]}>
              <TextInput
                style={[styles.input, { flex: 1 }]}
                placeholder={t.minPrice}
                keyboardType="numeric"
                value={minPrice}
                onChangeText={setMinPrice}
              />
              <TextInput
                style={[styles.input, { flex: 1 }]}
                placeholder={t.maxPrice}
                keyboardType="numeric"
                value={maxPrice}
                onChangeText={setMaxPrice}
              />
            </View>

            <View style={[styles.rowGap, { marginTop: 20 }]}>
              <TouchableOpacity
                style={[styles.actionBtn, styles.resetBtn]}
                onPress={resetFilters}
              >
                <Text style={styles.resetBtnText}>{t.reset}</Text>
              </TouchableOpacity>
              <TouchableOpacity
                style={[styles.actionBtn, styles.applyBtn]}
                onPress={() => setFilterVisible(false)}
              >
                <Text style={styles.applyBtnText}>{t.apply}</Text>
              </TouchableOpacity>
            </View>
          </View>
        </View>
      </Modal>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: COLORS.bg },
  header: {
    backgroundColor: COLORS.primary,
    paddingHorizontal: 16,
    paddingTop: 14,
    paddingBottom: 12,
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  brand: { color: '#FFFFFF', fontSize: 22, fontWeight: '900', letterSpacing: 0.3 },
  tagline: { color: 'rgba(255,255,255,0.88)', fontSize: 11 },
  langRow: { flexDirection: 'row', gap: 4 },
  langBtn: {
    paddingHorizontal: 8,
    paddingVertical: 4,
    borderRadius: 6,
    backgroundColor: 'rgba(255,255,255,0.2)',
  },
  langBtnActive: { backgroundColor: '#FFFFFF' },
  langText: { color: '#FFFFFF', fontSize: 11, fontWeight: '700' },
  langTextActive: { color: COLORS.primary },
  searchRow: {
    flexDirection: 'row',
    padding: 12,
    gap: 8,
    backgroundColor: COLORS.card,
    borderBottomWidth: 1,
    borderBottomColor: COLORS.border,
  },
  searchBox: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: COLORS.bg,
    borderRadius: 10,
    paddingHorizontal: 10,
    height: 42,
    gap: 8,
  },
  searchInput: { flex: 1, fontSize: 14, color: COLORS.text },
  filterBtn: {
    width: 42,
    height: 42,
    borderRadius: 10,
    backgroundColor: COLORS.primary,
    alignItems: 'center',
    justifyContent: 'center',
  },
  listContent: { paddingBottom: 24, paddingHorizontal: 5 },
  catRow: { paddingHorizontal: 8, paddingVertical: 12, gap: 8 },
  catPill: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    paddingHorizontal: 12,
    paddingVertical: 8,
    borderRadius: 20,
    backgroundColor: COLORS.card,
    borderWidth: 1,
    borderColor: COLORS.border,
  },
  catPillActive: { backgroundColor: COLORS.primary, borderColor: COLORS.primary },
  catText: { fontSize: 13, fontWeight: '600', color: COLORS.text },
  catTextActive: { color: '#FFFFFF' },
  section: { marginBottom: 12 },
  sectionHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    paddingHorizontal: 10,
    marginBottom: 8,
    marginTop: 4,
  },
  sectionTitle: { fontSize: 16, fontWeight: '800', color: COLORS.text },
  emptyBox: { alignItems: 'center', paddingVertical: 48, gap: 8 },
  emptyText: { color: COLORS.textMuted, fontSize: 15 },
  modalBackdrop: {
    flex: 1,
    backgroundColor: 'rgba(0,0,0,0.45)',
    justifyContent: 'flex-end',
  },
  modalSheet: {
    backgroundColor: COLORS.card,
    borderTopLeftRadius: 20,
    borderTopRightRadius: 20,
    padding: 20,
  },
  modalHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 16,
  },
  modalTitle: { fontSize: 18, fontWeight: '800', color: COLORS.text },
  label: { fontSize: 13, fontWeight: '700', color: COLORS.text, marginBottom: 8 },
  rowGap: { flexDirection: 'row', gap: 8, flexWrap: 'wrap' },
  chip: {
    paddingHorizontal: 12,
    paddingVertical: 7,
    borderRadius: 16,
    backgroundColor: COLORS.bg,
    marginRight: 6,
  },
  chipActive: { backgroundColor: COLORS.primary },
  chipText: { fontSize: 13, color: COLORS.text, fontWeight: '600' },
  chipTextActive: { color: '#FFFFFF' },
  input: {
    backgroundColor: COLORS.bg,
    borderRadius: 10,
    paddingHorizontal: 12,
    height: 42,
    fontSize: 14,
    color: COLORS.text,
  },
  actionBtn: {
    flex: 1,
    height: 44,
    borderRadius: 10,
    alignItems: 'center',
    justifyContent: 'center',
  },
  resetBtn: { backgroundColor: COLORS.bg },
  resetBtnText: { color: COLORS.text, fontWeight: '700' },
  applyBtn: { backgroundColor: COLORS.primary },
  applyBtnText: { color: '#FFFFFF', fontWeight: '700' },
});
