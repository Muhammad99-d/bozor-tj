import React, { useState } from 'react';
import {
  FlatList,
  StyleSheet,
  Text,
  TextInput,
  TouchableOpacity,
  View,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { COLORS } from '../constants';
import { I18N } from '../i18n';
import { ChatMessage, Language, User } from '../types';

interface ActiveThread {
  peerId: string;
  peerName: string;
  listingId: string;
  listingTitle: string;
}

interface Props {
  lang: Language;
  currentUser: User | null;
  messages: ChatMessage[];
  initialThread: ActiveThread | null;
  onClearInitialThread: () => void;
  onSendMessage: (
    receiverId: string,
    receiverName: string,
    listingId: string,
    listingTitle: string,
    text: string
  ) => Promise<void>;
  onRequireAuth: () => void;
}

export function ChatScreen({
  lang,
  currentUser,
  messages,
  initialThread,
  onClearInitialThread,
  onSendMessage,
  onRequireAuth,
}: Props) {
  const t = I18N[lang];
  const [selectedThread, setSelectedThread] = useState<ActiveThread | null>(initialThread);
  const [draft, setDraft] = useState('');

  React.useEffect(() => {
    if (initialThread) setSelectedThread(initialThread);
  }, [initialThread]);

  if (!currentUser) {
    return (
      <View style={styles.center}>
        <Ionicons name="chatbubbles-outline" size={48} color={COLORS.textMuted} />
        <Text style={styles.emptyText}>{t.signInRequired}</Text>
        <TouchableOpacity style={styles.btn} onPress={onRequireAuth}>
          <Text style={styles.btnText}>{t.login}</Text>
        </TouchableOpacity>
      </View>
    );
  }

  // Group messages into threads by peer + listing
  const threadMap = new Map<string, ActiveThread & { lastMsg: ChatMessage }>();
  messages.forEach((m) => {
    const peerId = m.senderId === currentUser.id ? m.receiverId : m.senderId;
    const peerName = m.senderId === currentUser.id ? m.receiverName : m.senderName;
    const key = `${peerId}_${m.listingId}`;
    threadMap.set(key, {
      peerId,
      peerName,
      listingId: m.listingId,
      listingTitle: m.listingTitle,
      lastMsg: m,
    });
  });
  const threads = Array.from(threadMap.values());

  if (selectedThread) {
    const threadMsgs = messages.filter(
      (m) =>
        m.listingId === selectedThread.listingId &&
        ((m.senderId === currentUser.id && m.receiverId === selectedThread.peerId) ||
          (m.senderId === selectedThread.peerId && m.receiverId === currentUser.id))
    );

    const handleSend = async () => {
      if (!draft.trim()) return;
      const text = draft.trim();
      setDraft('');
      await onSendMessage(
        selectedThread.peerId,
        selectedThread.peerName,
        selectedThread.listingId,
        selectedThread.listingTitle,
        text
      );
    };

    return (
      <View style={styles.container}>
        <View style={styles.threadHeader}>
          <TouchableOpacity
            onPress={() => {
              setSelectedThread(null);
              onClearInitialThread();
            }}
          >
            <Ionicons name="arrow-back" size={22} color={COLORS.text} />
          </TouchableOpacity>
          <View style={{ flex: 1 }}>
            <Text style={styles.peerName}>{selectedThread.peerName}</Text>
            <Text style={styles.listingRef} numberOfLines={1}>
              {selectedThread.listingTitle}
            </Text>
          </View>
        </View>

        <FlatList
          data={threadMsgs}
          keyExtractor={(item) => item.id}
          contentContainerStyle={styles.msgList}
          renderItem={({ item }) => {
            const mine = item.senderId === currentUser.id;
            return (
              <View style={[styles.bubble, mine ? styles.bubbleMine : styles.bubbleOther]}>
                <Text style={[styles.bubbleText, mine && { color: '#FFFFFF' }]}>
                  {item.text}
                </Text>
              </View>
            );
          }}
        />

        <View style={styles.inputBar}>
          <TextInput
            style={styles.input}
            placeholder={t.typeMessage}
            value={draft}
            onChangeText={setDraft}
            onSubmitEditing={handleSend}
          />
          <TouchableOpacity style={styles.sendBtn} onPress={handleSend}>
            <Text style={styles.sendText}>{t.send}</Text>
          </TouchableOpacity>
        </View>
      </View>
    );
  }

  return (
    <View style={styles.container}>
      <Text style={styles.heading}>{t.messagesTitle}</Text>
      <FlatList
        data={threads}
        keyExtractor={(item) => `${item.peerId}_${item.listingId}`}
        ListEmptyComponent={
          <View style={styles.center}>
            <Ionicons name="chatbubble-outline" size={44} color={COLORS.textMuted} />
            <Text style={styles.emptyText}>{t.noMessages}</Text>
          </View>
        }
        renderItem={({ item }) => (
          <TouchableOpacity
            style={styles.threadCard}
            onPress={() => setSelectedThread(item)}
          >
            <View style={styles.avatar}>
              <Ionicons name="person" size={20} color={COLORS.primary} />
            </View>
            <View style={{ flex: 1 }}>
              <Text style={styles.peerName}>{item.peerName}</Text>
              <Text style={styles.listingRef} numberOfLines={1}>
                {item.listingTitle}
              </Text>
              <Text style={styles.lastMsg} numberOfLines={1}>
                {item.lastMsg.text}
              </Text>
            </View>
          </TouchableOpacity>
        )}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: COLORS.bg },
  heading: {
    fontSize: 22,
    fontWeight: '900',
    color: COLORS.text,
    padding: 16,
    backgroundColor: COLORS.card,
    borderBottomWidth: 1,
    borderBottomColor: COLORS.border,
  },
  center: { flex: 1, alignItems: 'center', justifyContent: 'center', padding: 24, gap: 12 },
  emptyText: { color: COLORS.textMuted, textAlign: 'center', fontSize: 14 },
  btn: {
    backgroundColor: COLORS.primary,
    paddingHorizontal: 24,
    paddingVertical: 10,
    borderRadius: 10,
  },
  btnText: { color: '#FFFFFF', fontWeight: '700' },
  threadCard: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    padding: 14,
    backgroundColor: COLORS.card,
    borderBottomWidth: 1,
    borderBottomColor: COLORS.border,
  },
  avatar: {
    width: 42,
    height: 42,
    borderRadius: 21,
    backgroundColor: COLORS.primarySoft,
    alignItems: 'center',
    justifyContent: 'center',
  },
  threadHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    padding: 14,
    backgroundColor: COLORS.card,
    borderBottomWidth: 1,
    borderBottomColor: COLORS.border,
  },
  peerName: { fontSize: 15, fontWeight: '700', color: COLORS.text },
  listingRef: { fontSize: 12, color: COLORS.primary, fontWeight: '600' },
  lastMsg: { fontSize: 13, color: COLORS.textMuted, marginTop: 2 },
  msgList: { padding: 14, gap: 8 },
  bubble: {
    maxWidth: '78%',
    paddingHorizontal: 12,
    paddingVertical: 9,
    borderRadius: 14,
    marginBottom: 8,
  },
  bubbleMine: { alignSelf: 'flex-end', backgroundColor: COLORS.primary },
  bubbleOther: {
    alignSelf: 'flex-start',
    backgroundColor: COLORS.card,
    borderWidth: 1,
    borderColor: COLORS.border,
  },
  bubbleText: { fontSize: 14, color: COLORS.text },
  inputBar: {
    flexDirection: 'row',
    padding: 10,
    gap: 8,
    backgroundColor: COLORS.card,
    borderTopWidth: 1,
    borderTopColor: COLORS.border,
  },
  input: {
    flex: 1,
    backgroundColor: COLORS.bg,
    borderRadius: 20,
    paddingHorizontal: 14,
    height: 42,
    fontSize: 14,
  },
  sendBtn: {
    backgroundColor: COLORS.primary,
    borderRadius: 20,
    paddingHorizontal: 16,
    justifyContent: 'center',
  },
  sendText: { color: '#FFFFFF', fontWeight: '700' },
});
