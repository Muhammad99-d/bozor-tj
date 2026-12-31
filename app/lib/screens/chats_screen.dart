import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/scam_shield.dart';
import '../widgets/state_views.dart';

class ChatsScreen extends StatefulWidget {
  final L10n l10n;
  final AppUser? currentUser;
  final List<ChatMessageModel> messages;
  final String? activeListingId;
  final String? activeListingTitle;
  final String? activePeerName;
  final VoidCallback onRequireLogin;
  final void Function(
    String listingId,
    String listingTitle,
    String peerName,
    String text,
    String type, {
    int? offerAmountTjs,
  }) onSendMessage;
  final void Function(String messageId, String newStatus) onRespondOffer;

  const ChatsScreen({
    super.key,
    required this.l10n,
    required this.currentUser,
    required this.messages,
    this.activeListingId,
    this.activeListingTitle,
    this.activePeerName,
    required this.onRequireLogin,
    required this.onSendMessage,
    required this.onRespondOffer,
  });

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final _ctrl = TextEditingController();
  String? _selectedListingId;
  String? _selectedListingTitle;
  String? _selectedPeerName;

  @override
  void initState() {
    super.initState();
    _selectedListingId = widget.activeListingId;
    _selectedListingTitle = widget.activeListingTitle;
    _selectedPeerName = widget.activePeerName;
  }

  @override
  void didUpdateWidget(covariant ChatsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activeListingId != null && widget.activeListingId != oldWidget.activeListingId) {
      _selectedListingId = widget.activeListingId;
      _selectedListingTitle = widget.activeListingTitle;
      _selectedPeerName = widget.activePeerName;
    }
  }

  void _send([String type = 'text', String? overrideText, int? offerAmount]) {
    final text = overrideText ?? _ctrl.text.trim();
    if (text.isEmpty || _selectedListingId == null) return;
    widget.onSendMessage(
      _selectedListingId!,
      _selectedListingTitle ?? '',
      _selectedPeerName ?? 'Seller',
      text,
      type,
      offerAmountTjs: offerAmount,
    );
    _ctrl.clear();
  }

  void _promptCounterOffer(ChatMessageModel m) {
    final counterCtrl = TextEditingController(
      text: ((m.offerAmountTjs ?? 0) + 200).toString(),
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(widget.l10n.t('offer_btn')),
        content: TextField(
          controller: counterCtrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(hintText: widget.l10n.t('price')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(widget.l10n.t('back'))),
          FilledButton(
            onPressed: () {
              final amt = int.tryParse(counterCtrl.text.trim());
              if (amt != null && amt > 0) {
                widget.onRespondOffer(m.id, 'countered');
                _send('offer', widget.l10n.price(amt), amt);
              }
              Navigator.pop(ctx);
            },
            child: Text(widget.l10n.t('send')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l10n;
    final cs = Theme.of(context).colorScheme;

    if (widget.currentUser == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.t('login_needed')),
            const SizedBox(height: 16),
            FilledButton(onPressed: widget.onRequireLogin, child: Text(l.t('login_title'))),
          ],
        ),
      );
    }

    if (_selectedListingId != null) {
      final thread = widget.messages.where((m) => m.listingId == _selectedListingId).toList();
      return Column(
        children: [
          ListTile(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_outlined),
              onPressed: () => setState(() => _selectedListingId = null),
            ),
            title: Text(_selectedPeerName ?? ''),
            subtitle: Text(_selectedListingTitle ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: thread.length,
              itemBuilder: (_, i) {
                final m = thread[i];
                final mine = m.senderId == widget.currentUser!.id;
                final scamRisk = m.type == 'text' ? ScamShield.inspect(m.body) : null;

                return Column(
                  crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    if (m.type == 'offer')
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
                          border: Border.all(color: cs.primary),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${l.t('offer_btn')}: ${l.price(m.offerAmountTjs ?? 0)}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            if (m.offerStatus == 'pending' || m.offerStatus == null)
                              Wrap(
                                spacing: 8,
                                children: [
                                  FilledButton(
                                    key: Key('offer_accept_${m.id}'),
                                    onPressed: () => widget.onRespondOffer(m.id, 'accepted'),
                                    child: Text(l.t('approve')),
                                  ),
                                  OutlinedButton(
                                    onPressed: () => widget.onRespondOffer(m.id, 'refused'),
                                    child: Text(l.t('reject')),
                                  ),
                                  OutlinedButton(
                                    onPressed: () => _promptCounterOffer(m),
                                    child: const Text('Counter'),
                                  ),
                                ],
                              )
                            else
                              Text(
                                m.offerStatus!.toUpperCase(),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: m.offerStatus == 'accepted'
                                          ? cs.secondary
                                          : BozorColors.danger,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                          ],
                        ),
                      )
                    else
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: mine ? cs.primary : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
                        ),
                        child: Text(
                          m.body,
                          style: TextStyle(color: mine ? BozorColors.onAccent : cs.onSurface),
                        ),
                      ),
                    if (scamRisk != null)
                      Container(
                        key: const Key('scam_shield_banner'),
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
                          border: Border.all(color: cs.secondary, width: 1.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Be careful',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: cs.secondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l.t('safety_tip'),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: cs.onSurface,
                                  ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.photo_outlined),
                    onPressed: () => _send('image', '[${l.t('photo_msg')}]'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.mic_none_outlined),
                    onPressed: () => _send('voice', '[${l.t('voice_msg')} 0:05]'),
                  ),
                  Expanded(
                    child: TextField(
                      key: const Key('chat_input_field'),
                      controller: _ctrl,
                      decoration: InputDecoration(hintText: l.t('type_message')),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: const Key('chat_send_btn'),
                    onPressed: _send,
                    child: Text(l.t('send')),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final Map<String, ChatMessageModel> threads = {};
    for (final m in widget.messages) {
      threads[m.listingId] = m;
    }
    final list = threads.values.toList();

    if (list.isEmpty) {
      return EmptyStateView(icon: Icons.chat_bubble_outline, message: l.t('empty_chats'));
    }

    return ListView.separated(
      itemCount: list.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final m = list[i];
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person_outline)),
          title: Text(m.peerName),
          subtitle: Text('${m.listingTitle} • ${m.body}', maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () => setState(() {
            _selectedListingId = m.listingId;
            _selectedListingTitle = m.listingTitle;
            _selectedPeerName = m.peerName;
          }),
        );
      },
    );
  }
}
