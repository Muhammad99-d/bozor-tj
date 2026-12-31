import React, { useCallback, useEffect, useState } from 'react';
import { SafeAreaView, StyleSheet, Text, TouchableOpacity, View } from 'react-native';
import { StatusBar } from 'expo-status-bar';
import { Ionicons } from '@expo/vector-icons';
import { api } from './src/api';
import { COLORS } from './src/constants';
import { I18N } from './src/i18n';
import { AdminStats, ChatMessage, Language, Listing, User } from './src/types';
import { HomeScreen } from './src/screens/HomeScreen';
import { ListingDetailModal } from './src/screens/ListingDetailModal';
import { PostAdScreen } from './src/screens/PostAdScreen';
import { ChatScreen } from './src/screens/ChatScreen';
import { ProfileScreen } from './src/screens/ProfileScreen';

type Tab = 'home' | 'search' | 'post' | 'chat' | 'profile';

export default function App() {
  const [tab, setTab] = useState<Tab>('home');
  const [lang, setLang] = useState<Language>('ru');
  const [currentUser, setCurrentUser] = useState<User | null>(null);
  const [listings, setListings] = useState<Listing[]>([]);
  const [favorites, setFavorites] = useState<string[]>([]);
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [adminStats, setAdminStats] = useState<AdminStats | null>(null);
  const [selectedListing, setSelectedListing] = useState<Listing | null>(null);
  const [pendingThread, setPendingThread] = useState<{
    peerId: string;
    peerName: string;
    listingId: string;
    listingTitle: string;
  } | null>(null);

  const t = I18N[lang];

  const loadData = useCallback(async () => {
    try {
      const { listings: items } = await api.getListings({
        includeAllStatuses: currentUser?.role === 'admin' ? 'true' : undefined,
      });
      setListings(items);

      if (currentUser) {
        const [favRes, msgRes] = await Promise.all([
          api.getFavorites(currentUser.id),
          api.getMessages(currentUser.id),
        ]);
        setFavorites(favRes.favorites);
        setMessages(msgRes.messages);
        if (currentUser.role === 'admin') {
          setAdminStats(await api.getAdminStats());
        }
      }
    } catch {
      // Backend may still be starting; keep current state
    }
  }, [currentUser]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const handleToggleFavorite = async (listingId: string) => {
    if (!currentUser) {
      setTab('profile');
      return;
    }
    const { favorites: updated } = await api.toggleFavorite(currentUser.id, listingId);
    setFavorites(updated);
  };

  const handleMessageSeller = (listing: Listing) => {
    setSelectedListing(null);
    if (!currentUser) {
      setTab('profile');
      return;
    }
    setPendingThread({
      peerId: listing.sellerId,
      peerName: listing.sellerName,
      listingId: listing.id,
      listingTitle: listing.title,
    });
    setTab('chat');
  };

  const handlePromoteVip = async (id: string) => {
    const { listing } = await api.updateListing(id, { promotion: 'vip' });
    setSelectedListing(listing);
    await loadData();
  };

  const tabs: { id: Tab; icon: string; label: string }[] = [
    { id: 'home', icon: 'home-outline', label: t.tabs.home },
    { id: 'search', icon: 'search-outline', label: t.tabs.search },
    { id: 'post', icon: 'add-circle', label: t.tabs.post },
    { id: 'chat', icon: 'chatbubbles-outline', label: t.tabs.chat },
    { id: 'profile', icon: 'person-outline', label: t.tabs.profile },
  ];

  return (
    <SafeAreaView style={styles.safe}>
      <StatusBar style="light" backgroundColor={COLORS.primary} />
      <View style={styles.body}>
        {(tab === 'home' || tab === 'search') && (
          <HomeScreen
            listings={listings}
            lang={lang}
            setLang={setLang}
            favorites={favorites}
            onToggleFavorite={handleToggleFavorite}
            onSelectListing={setSelectedListing}
            searchMode={tab === 'search'}
          />
        )}

        {tab === 'post' && (
          <PostAdScreen
            lang={lang}
            currentUser={currentUser}
            onRequireAuth={() => setTab('profile')}
            onSubmit={async (payload) => {
              await api.createListing({
                ...payload,
                sellerId: currentUser?.id,
                sellerName: currentUser?.name,
                sellerPhone: currentUser?.phone,
              });
              await loadData();
              setTab('home');
            }}
          />
        )}

        {tab === 'chat' && (
          <ChatScreen
            lang={lang}
            currentUser={currentUser}
            messages={messages}
            initialThread={pendingThread}
            onClearInitialThread={() => setPendingThread(null)}
            onRequireAuth={() => setTab('profile')}
            onSendMessage={async (receiverId, receiverName, listingId, listingTitle, text) => {
              if (!currentUser) return;
              await api.sendMessage({
                listingId,
                listingTitle,
                senderId: currentUser.id,
                senderName: currentUser.name,
                receiverId,
                receiverName,
                text,
              });
              await loadData();
            }}
          />
        )}

        {tab === 'profile' && (
          <ProfileScreen
            lang={lang}
            setLang={setLang}
            currentUser={currentUser}
            listings={listings}
            favorites={favorites}
            adminStats={adminStats}
            onLogin={async (phone, password) => {
              const { user } = await api.login(phone, password);
              setCurrentUser(user);
            }}
            onRegister={async (name, phone, password, city) => {
              const { user } = await api.register(name, phone, password, city);
              setCurrentUser(user);
            }}
            onLogout={() => {
              setCurrentUser(null);
              setFavorites([]);
              setMessages([]);
              setAdminStats(null);
            }}
            onSelectListing={setSelectedListing}
            onUpdateListing={async (id, patch) => {
              await api.updateListing(id, patch);
              await loadData();
            }}
            onDeleteListing={async (id) => {
              await api.deleteListing(id);
              await loadData();
            }}
          />
        )}
      </View>

      {/* Bottom Tab Bar */}
      <View style={styles.tabBar}>
        {tabs.map((item) => {
          const active = tab === item.id;
          const isPost = item.id === 'post';
          return (
            <TouchableOpacity
              key={item.id}
              style={styles.tabItem}
              onPress={() => setTab(item.id)}
            >
              <Ionicons
                name={item.icon as any}
                size={isPost ? 28 : 22}
                color={active || isPost ? COLORS.primary : COLORS.textMuted}
              />
              <Text
                style={[
                  styles.tabLabel,
                  (active || isPost) && { color: COLORS.primary, fontWeight: '700' },
                ]}
              >
                {item.label}
              </Text>
            </TouchableOpacity>
          );
        })}
      </View>

      <ListingDetailModal
        listing={selectedListing}
        lang={lang}
        currentUser={currentUser}
        isFavorite={selectedListing ? favorites.includes(selectedListing.id) : false}
        onClose={() => setSelectedListing(null)}
        onToggleFavorite={handleToggleFavorite}
        onMessageSeller={handleMessageSeller}
        onPromoteVip={handlePromoteVip}
      />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1, backgroundColor: COLORS.card },
  body: { flex: 1, backgroundColor: COLORS.bg },
  tabBar: {
    flexDirection: 'row',
    backgroundColor: COLORS.card,
    borderTopWidth: 1,
    borderTopColor: COLORS.border,
    paddingVertical: 6,
    paddingBottom: 8,
  },
  tabItem: { flex: 1, alignItems: 'center', justifyContent: 'center', gap: 2 },
  tabLabel: { fontSize: 10, color: COLORS.textMuted },
});
