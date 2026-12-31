import React, { useState } from 'react';
import {
  Alert,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  TouchableOpacity,
  View,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { CITIES, COLORS, formatPriceTJS } from '../constants';
import { I18N } from '../i18n';
import { AdminStats, Language, Listing, PromotionType, User } from '../types';

interface Props {
  lang: Language;
  setLang: (l: Language) => void;
  currentUser: User | null;
  listings: Listing[];
  favorites: string[];
  adminStats: AdminStats | null;
  onLogin: (phone: string, password: string) => Promise<void>;
  onRegister: (name: string, phone: string, password: string, city: string) => Promise<void>;
  onLogout: () => void;
  onSelectListing: (l: Listing) => void;
  onUpdateListing: (id: string, patch: Partial<Listing>) => Promise<void>;
  onDeleteListing: (id: string) => Promise<void>;
}

export function ProfileScreen({
  lang,
  setLang,
  currentUser,
  listings,
  favorites,
  adminStats,
  onLogin,
  onRegister,
  onLogout,
  onSelectListing,
  onUpdateListing,
  onDeleteListing,
}: Props) {
  const t = I18N[lang];
  const [authMode, setAuthMode] = useState<'login' | 'register'>('login');
  const [name, setName] = useState('');
  const [phone, setPhone] = useState('+992 93 555 1234');
  const [password, setPassword] = useState('1234');
  const [city, setCity] = useState('Dushanbe');
  const [subTab, setSubTab] = useState<'myAds' | 'favorites' | 'admin'>('myAds');

  const handleAuth = async () => {
    try {
      if (authMode === 'login') {
        await onLogin(phone, password);
      } else {
        await onRegister(name, phone, password, city);
      }
    } catch (err: any) {
      Alert.alert(t.appName, err.message || 'Auth error');
    }
  };

  if (!currentUser) {
    return (
      <ScrollView style={styles.container} contentContainerStyle={styles.authContent}>
        <Text style={styles.heading}>{t.profileTitle}</Text>
        <View style={styles.switchRow}>
          <TouchableOpacity
            style={[styles.switchBtn, authMode === 'login' && styles.switchBtnActive]}
            onPress={() => setAuthMode('login')}
          >
            <Text style={[styles.switchText, authMode === 'login' && styles.switchTextActive]}>
              {t.login}
            </Text>
          </TouchableOpacity>
          <TouchableOpacity
            style={[styles.switchBtn, authMode === 'register' && styles.switchBtnActive]}
            onPress={() => setAuthMode('register')}
          >
            <Text style={[styles.switchText, authMode === 'register' && styles.switchTextActive]}>
              {t.register}
            </Text>
          </TouchableOpacity>
        </View>

        {authMode === 'register' && (
          <TextInput
            style={styles.input}
            placeholder={t.fullName}
            value={name}
            onChangeText={setName}
          />
        )}
        <TextInput
          style={styles.input}
          placeholder={t.phone}
          value={phone}
          onChangeText={setPhone}
          keyboardType="phone-pad"
        />
        <TextInput
          style={styles.input}
          placeholder={t.password}
          value={password}
          onChangeText={setPassword}
          secureTextEntry
        />

        {authMode === 'register' && (
          <ScrollView horizontal showsHorizontalScrollIndicator={false} style={{ marginVertical: 6 }}>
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
        )}

        <TouchableOpacity style={styles.primaryBtn} onPress={handleAuth}>
          <Text style={styles.primaryBtnText}>
            {authMode === 'login' ? t.login : t.register}
          </Text>
        </TouchableOpacity>

        <View style={styles.demoBox}>
          <Text style={styles.demoText}>{t.demoAccounts}</Text>
          <View style={styles.demoBtns}>
            <TouchableOpacity
              style={styles.demoBtn}
              onPress={() => {
                setPhone('+992 93 555 1234');
                setPassword('1234');
                setAuthMode('login');
              }}
            >
              <Text style={styles.demoBtnText}>User Demo</Text>
            </TouchableOpacity>
            <TouchableOpacity
              style={styles.demoBtn}
              onPress={() => {
                setPhone('+992 90 000 0000');
                setPassword('admin');
                setAuthMode('login');
              }}
            >
              <Text style={styles.demoBtnText}>Admin Demo</Text>
            </TouchableOpacity>
          </View>
        </View>
      </ScrollView>
    );
  }

  const myAds = listings.filter((l) => l.sellerId === currentUser.id);
  const favAds = listings.filter((l) => favorites.includes(l.id));

  return (
    <ScrollView style={styles.container} contentContainerStyle={{ padding: 16, paddingBottom: 32 }}>
      <View style={styles.profileCard}>
        <View style={styles.avatar}>
          <Ionicons name="person" size={26} color={COLORS.primary} />
        </View>
        <View style={{ flex: 1 }}>
          <Text style={styles.userName}>
            {currentUser.name} {currentUser.role === 'admin' ? '(Admin)' : ''}
          </Text>
          <Text style={styles.userMeta}>{currentUser.phone}</Text>
          <Text style={styles.userMeta}>{t.cities[currentUser.city] || currentUser.city}</Text>
        </View>
        <TouchableOpacity onPress={onLogout} style={styles.logoutBtn}>
          <Ionicons name="log-out-outline" size={20} color={COLORS.danger} />
        </TouchableOpacity>
      </View>

      {/* Language Switcher */}
      <View style={styles.langBar}>
        <Text style={styles.langLabel}>{t.language}:</Text>
        <View style={{ flexDirection: 'row', gap: 6 }}>
          {(['ru', 'tj', 'en'] as Language[]).map((l) => (
            <TouchableOpacity
              key={l}
              style={[styles.chip, lang === l && styles.chipActive]}
              onPress={() => setLang(l)}
            >
              <Text style={[styles.chipText, lang === l && styles.chipTextActive]}>
                {l.toUpperCase()}
              </Text>
            </TouchableOpacity>
          ))}
        </View>
      </View>

      {/* Sub-tabs */}
      <View style={styles.subTabs}>
        <TouchableOpacity
          style={[styles.subTab, subTab === 'myAds' && styles.subTabActive]}
          onPress={() => setSubTab('myAds')}
        >
          <Text style={[styles.subTabText, subTab === 'myAds' && styles.subTabTextActive]}>
            {t.myAds} ({myAds.length})
          </Text>
        </TouchableOpacity>
        <TouchableOpacity
          style={[styles.subTab, subTab === 'favorites' && styles.subTabActive]}
          onPress={() => setSubTab('favorites')}
        >
          <Text style={[styles.subTabText, subTab === 'favorites' && styles.subTabTextActive]}>
            {t.favorites} ({favAds.length})
          </Text>
        </TouchableOpacity>
        {currentUser.role === 'admin' && (
          <TouchableOpacity
            style={[styles.subTab, subTab === 'admin' && styles.subTabActive]}
            onPress={() => setSubTab('admin')}
          >
            <Text style={[styles.subTabText, subTab === 'admin' && styles.subTabTextActive]}>
              {t.adminPanel}
            </Text>
          </TouchableOpacity>
        )}
      </View>

      {subTab === 'myAds' &&
        myAds.map((item) => (
          <TouchableOpacity
            key={item.id}
            style={styles.rowCard}
            onPress={() => onSelectListing(item)}
          >
            <View style={{ flex: 1 }}>
              <Text style={styles.rowTitle}>{item.title}</Text>
              <Text style={styles.rowPrice}>{formatPriceTJS(item.price)}</Text>
            </View>
            <TouchableOpacity onPress={() => onDeleteListing(item.id)}>
              <Ionicons name="trash-outline" size={20} color={COLORS.danger} />
            </TouchableOpacity>
          </TouchableOpacity>
        ))}

      {subTab === 'favorites' &&
        favAds.map((item) => (
          <TouchableOpacity
            key={item.id}
            style={styles.rowCard}
            onPress={() => onSelectListing(item)}
          >
            <View style={{ flex: 1 }}>
              <Text style={styles.rowTitle}>{item.title}</Text>
              <Text style={styles.rowPrice}>{formatPriceTJS(item.price)}</Text>
            </View>
            <Ionicons name="chevron-forward" size={18} color={COLORS.textMuted} />
          </TouchableOpacity>
        ))}

      {subTab === 'admin' && currentUser.role === 'admin' && (
        <View style={{ gap: 10 }}>
          {adminStats && (
            <View style={styles.statsCard}>
              <Text style={styles.statsTitle}>{t.stats}</Text>
              <Text style={styles.statsLine}>
                Listings: {adminStats.totalListings} (Approved: {adminStats.approvedListings}, Pending: {adminStats.pendingListings})
              </Text>
              <Text style={styles.statsLine}>
                VIP: {adminStats.vipListings} | TOP: {adminStats.topListings} | Users: {adminStats.totalUsers}
              </Text>
            </View>
          )}
          {listings.map((item) => (
            <View key={item.id} style={styles.adminCard}>
              <Text style={styles.rowTitle}>{item.title}</Text>
              <Text style={styles.userMeta}>
                {formatPriceTJS(item.price)} • {item.status.toUpperCase()} • {item.promotion.toUpperCase()}
              </Text>
              <View style={styles.adminActions}>
                {item.status !== 'approved' && (
                  <TouchableOpacity
                    style={[styles.miniBtn, { backgroundColor: COLORS.success }]}
                    onPress={() => onUpdateListing(item.id, { status: 'approved' })}
                  >
                    <Text style={styles.miniBtnText}>{t.approve}</Text>
                  </TouchableOpacity>
                )}
                {item.status !== 'rejected' && (
                  <TouchableOpacity
                    style={[styles.miniBtn, { backgroundColor: COLORS.textMuted }]}
                    onPress={() => onUpdateListing(item.id, { status: 'rejected' })}
                  >
                    <Text style={styles.miniBtnText}>{t.reject}</Text>
                  </TouchableOpacity>
                )}
                <TouchableOpacity
                  style={[styles.miniBtn, { backgroundColor: COLORS.vipGold }]}
                  onPress={() =>
                    onUpdateListing(item.id, {
                      promotion: (item.promotion === 'vip' ? 'none' : 'vip') as PromotionType,
                    })
                  }
                >
                  <Text style={styles.miniBtnText}>
                    {item.promotion === 'vip' ? 'Un-VIP' : 'VIP'}
                  </Text>
                </TouchableOpacity>
                <TouchableOpacity
                  style={[styles.miniBtn, { backgroundColor: COLORS.danger }]}
                  onPress={() => onDeleteListing(item.id)}
                >
                  <Text style={styles.miniBtnText}>{t.delete}</Text>
                </TouchableOpacity>
              </View>
            </View>
          ))}
        </View>
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: COLORS.bg },
  authContent: { padding: 20, gap: 12 },
  heading: { fontSize: 22, fontWeight: '900', color: COLORS.text, marginBottom: 4 },
  switchRow: { flexDirection: 'row', backgroundColor: COLORS.card, borderRadius: 10, padding: 4 },
  switchBtn: { flex: 1, paddingVertical: 10, alignItems: 'center', borderRadius: 8 },
  switchBtnActive: { backgroundColor: COLORS.primary },
  switchText: { fontWeight: '700', color: COLORS.textMuted },
  switchTextActive: { color: '#FFFFFF' },
  input: {
    backgroundColor: COLORS.card,
    borderRadius: 10,
    borderWidth: 1,
    borderColor: COLORS.border,
    paddingHorizontal: 12,
    height: 44,
    fontSize: 14,
  },
  primaryBtn: {
    backgroundColor: COLORS.primary,
    height: 46,
    borderRadius: 10,
    alignItems: 'center',
    justifyContent: 'center',
    marginTop: 6,
  },
  primaryBtnText: { color: '#FFFFFF', fontWeight: '800', fontSize: 15 },
  demoBox: {
    marginTop: 12,
    padding: 12,
    backgroundColor: COLORS.primarySoft,
    borderRadius: 10,
    gap: 8,
  },
  demoText: { fontSize: 12, color: COLORS.text },
  demoBtns: { flexDirection: 'row', gap: 8 },
  demoBtn: {
    backgroundColor: COLORS.card,
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: 8,
    borderWidth: 1,
    borderColor: COLORS.primary,
  },
  demoBtnText: { color: COLORS.primary, fontWeight: '700', fontSize: 12 },
  profileCard: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    backgroundColor: COLORS.card,
    padding: 14,
    borderRadius: 12,
    borderWidth: 1,
    borderColor: COLORS.border,
    marginBottom: 12,
  },
  avatar: {
    width: 48,
    height: 48,
    borderRadius: 24,
    backgroundColor: COLORS.primarySoft,
    alignItems: 'center',
    justifyContent: 'center',
  },
  userName: { fontSize: 16, fontWeight: '800', color: COLORS.text },
  userMeta: { fontSize: 12, color: COLORS.textMuted },
  logoutBtn: { padding: 8 },
  langBar: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    backgroundColor: COLORS.card,
    padding: 12,
    borderRadius: 12,
    marginBottom: 12,
  },
  langLabel: { fontWeight: '700', color: COLORS.text },
  chip: {
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: 14,
    backgroundColor: COLORS.bg,
    marginRight: 6,
  },
  chipActive: { backgroundColor: COLORS.primary },
  chipText: { fontSize: 12, fontWeight: '700', color: COLORS.text },
  chipTextActive: { color: '#FFFFFF' },
  subTabs: { flexDirection: 'row', gap: 6, marginBottom: 12 },
  subTab: {
    flex: 1,
    paddingVertical: 9,
    borderRadius: 10,
    backgroundColor: COLORS.card,
    alignItems: 'center',
    borderWidth: 1,
    borderColor: COLORS.border,
  },
  subTabActive: { backgroundColor: COLORS.primary, borderColor: COLORS.primary },
  subTabText: { fontSize: 12, fontWeight: '700', color: COLORS.text },
  subTabTextActive: { color: '#FFFFFF' },
  rowCard: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    backgroundColor: COLORS.card,
    padding: 12,
    borderRadius: 10,
    marginBottom: 8,
    borderWidth: 1,
    borderColor: COLORS.border,
  },
  rowTitle: { fontSize: 14, fontWeight: '700', color: COLORS.text },
  rowPrice: { fontSize: 13, fontWeight: '800', color: COLORS.primary, marginTop: 2 },
  statsCard: {
    backgroundColor: COLORS.card,
    padding: 14,
    borderRadius: 12,
    borderWidth: 1,
    borderColor: COLORS.border,
    gap: 4,
  },
  statsTitle: { fontSize: 15, fontWeight: '800', color: COLORS.text },
  statsLine: { fontSize: 13, color: COLORS.textMuted },
  adminCard: {
    backgroundColor: COLORS.card,
    padding: 12,
    borderRadius: 10,
    borderWidth: 1,
    borderColor: COLORS.border,
    gap: 6,
  },
  adminActions: { flexDirection: 'row', gap: 6, flexWrap: 'wrap', marginTop: 4 },
  miniBtn: { paddingHorizontal: 10, paddingVertical: 6, borderRadius: 6 },
  miniBtnText: { color: '#FFFFFF', fontSize: 11, fontWeight: '700' },
});
