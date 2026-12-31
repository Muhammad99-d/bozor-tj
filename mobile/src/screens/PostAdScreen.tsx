import React, { useState } from 'react';
import {
  Alert,
  Image,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  TouchableOpacity,
  View,
} from 'react-native';
import * as ImagePicker from 'expo-image-picker';
import { Ionicons } from '@expo/vector-icons';
import { CATEGORIES, CITIES, COLORS } from '../constants';
import { I18N } from '../i18n';
import { CategoryId, ItemCondition, Language, PromotionType, User } from '../types';

interface Props {
  lang: Language;
  currentUser: User | null;
  onRequireAuth: () => void;
  onSubmit: (payload: {
    title: string;
    price: number;
    category: Exclude<CategoryId, 'all'>;
    city: string;
    condition: ItemCondition;
    description: string;
    images: string[];
    promotion: PromotionType;
  }) => Promise<void>;
}

export function PostAdScreen({ lang, currentUser, onRequireAuth, onSubmit }: Props) {
  const t = I18N[lang];
  const [title, setTitle] = useState('');
  const [price, setPrice] = useState('');
  const [category, setCategory] = useState<Exclude<CategoryId, 'all'>>('electronics');
  const [city, setCity] = useState(currentUser?.city || 'Dushanbe');
  const [condition, setCondition] = useState<ItemCondition>('used');
  const [description, setDescription] = useState('');
  const [imageUri, setImageUri] = useState('');
  const [promotion, setPromotion] = useState<PromotionType>('none');
  const [submitting, setSubmitting] = useState(false);

  const pickImage = async () => {
    const res = await ImagePicker.launchImageLibraryAsync({
      mediaTypes: ['images'],
      quality: 0.7,
    });
    if (!res.canceled && res.assets[0]?.uri) {
      setImageUri(res.assets[0].uri);
    }
  };

  const handlePublish = async () => {
    if (!currentUser) {
      onRequireAuth();
      return;
    }
    if (!title.trim() || !price.trim()) {
      Alert.alert(t.postAdTitle, `${t.titleLabel} & ${t.priceLabel}`);
      return;
    }
    setSubmitting(true);
    try {
      await onSubmit({
        title: title.trim(),
        price: Number(price),
        category,
        city,
        condition,
        description: description.trim(),
        images: imageUri ? [imageUri] : [],
        promotion,
      });
      setTitle('');
      setPrice('');
      setDescription('');
      setImageUri('');
      setPromotion('none');
      Alert.alert(t.appName, t.adPublished);
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <ScrollView style={styles.container} contentContainerStyle={styles.content}>
      <Text style={styles.heading}>{t.postAdTitle}</Text>

      <Text style={styles.label}>{t.titleLabel}</Text>
      <TextInput
        style={styles.input}
        value={title}
        onChangeText={setTitle}
        placeholder="iPhone 15 Pro, Toyota Camry..."
      />

      <Text style={styles.label}>{t.priceLabel}</Text>
      <TextInput
        style={styles.input}
        value={price}
        onChangeText={setPrice}
        keyboardType="numeric"
        placeholder="5000"
      />

      <Text style={styles.label}>{t.categoryLabel}</Text>
      <ScrollView horizontal showsHorizontalScrollIndicator={false} style={styles.chipScroll}>
        {CATEGORIES.filter((c) => c.id !== 'all').map((cat) => (
          <TouchableOpacity
            key={cat.id}
            style={[styles.chip, category === cat.id && styles.chipActive]}
            onPress={() => setCategory(cat.id as Exclude<CategoryId, 'all'>)}
          >
            <Text style={[styles.chipText, category === cat.id && styles.chipTextActive]}>
              {t.categories[cat.id]}
            </Text>
          </TouchableOpacity>
        ))}
      </ScrollView>

      <Text style={styles.label}>{t.city}</Text>
      <ScrollView horizontal showsHorizontalScrollIndicator={false} style={styles.chipScroll}>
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
      <View style={styles.row}>
        {(['new', 'used'] as ItemCondition[]).map((c) => (
          <TouchableOpacity
            key={c}
            style={[styles.chip, condition === c && styles.chipActive]}
            onPress={() => setCondition(c)}
          >
            <Text style={[styles.chipText, condition === c && styles.chipTextActive]}>
              {t[c]}
            </Text>
          </TouchableOpacity>
        ))}
      </View>

      <Text style={styles.label}>{t.photoLabel}</Text>
      <View style={styles.photoRow}>
        <TouchableOpacity style={styles.pickBtn} onPress={pickImage}>
          <Ionicons name="camera-outline" size={20} color={COLORS.primary} />
          <Text style={styles.pickBtnText}>{t.pickPhoto}</Text>
        </TouchableOpacity>
        {imageUri ? (
          <Image source={{ uri: imageUri }} style={styles.preview} />
        ) : null}
      </View>

      <Text style={styles.label}>{t.descriptionLabel}</Text>
      <TextInput
        style={[styles.input, styles.textArea]}
        value={description}
        onChangeText={setDescription}
        multiline
        numberOfLines={4}
        placeholder="..."
      />

      <Text style={styles.label}>{t.promotionLabel}</Text>
      <View style={styles.row}>
        {(
          [
            { id: 'none', label: t.promoNone },
            { id: 'top', label: t.promoTop },
            { id: 'vip', label: t.promoVip },
          ] as { id: PromotionType; label: string }[]
        ).map((p) => (
          <TouchableOpacity
            key={p.id}
            style={[styles.chip, promotion === p.id && styles.chipActive]}
            onPress={() => setPromotion(p.id)}
          >
            <Text style={[styles.chipText, promotion === p.id && styles.chipTextActive]}>
              {p.label}
            </Text>
          </TouchableOpacity>
        ))}
      </View>

      <TouchableOpacity
        style={[styles.submitBtn, submitting && { opacity: 0.6 }]}
        onPress={handlePublish}
        disabled={submitting}
      >
        <Text style={styles.submitText}>{t.publishBtn}</Text>
      </TouchableOpacity>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: COLORS.bg },
  content: { padding: 16, paddingBottom: 32 },
  heading: { fontSize: 22, fontWeight: '900', color: COLORS.text, marginBottom: 16 },
  label: { fontSize: 13, fontWeight: '700', color: COLORS.text, marginTop: 12, marginBottom: 6 },
  input: {
    backgroundColor: COLORS.card,
    borderRadius: 10,
    borderWidth: 1,
    borderColor: COLORS.border,
    paddingHorizontal: 12,
    height: 44,
    fontSize: 14,
    color: COLORS.text,
  },
  textArea: { height: 96, paddingTop: 10, textAlignVertical: 'top' },
  chipScroll: { marginBottom: 4 },
  row: { flexDirection: 'row', gap: 8, flexWrap: 'wrap' },
  chip: {
    paddingHorizontal: 14,
    paddingVertical: 8,
    borderRadius: 18,
    backgroundColor: COLORS.card,
    borderWidth: 1,
    borderColor: COLORS.border,
    marginRight: 6,
  },
  chipActive: { backgroundColor: COLORS.primary, borderColor: COLORS.primary },
  chipText: { fontSize: 13, fontWeight: '600', color: COLORS.text },
  chipTextActive: { color: '#FFFFFF' },
  photoRow: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  pickBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
    backgroundColor: COLORS.primarySoft,
    paddingHorizontal: 14,
    paddingVertical: 10,
    borderRadius: 10,
  },
  pickBtnText: { color: COLORS.primary, fontWeight: '700', fontSize: 13 },
  preview: { width: 56, height: 56, borderRadius: 8 },
  submitBtn: {
    backgroundColor: COLORS.primary,
    height: 48,
    borderRadius: 12,
    alignItems: 'center',
    justifyContent: 'center',
    marginTop: 22,
  },
  submitText: { color: '#FFFFFF', fontWeight: '800', fontSize: 16 },
});
