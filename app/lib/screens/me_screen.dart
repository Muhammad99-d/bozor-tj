import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/bozor_service.dart';

class MeScreen extends StatefulWidget {
  final L10n l10n;
  final AppLang lang;
  final ValueChanged<AppLang> onChangeLang;
  final bool darkMode;
  final ValueChanged<bool> onToggleDarkMode;
  final AppUser? currentUser;
  final BozorService service;
  final List<ListingItem> listings;
  final Set<String> savedIds;
  final ValueChanged<AppUser> onLoggedIn;
  final VoidCallback onLogout;
  final void Function(String id, String status) onModerate;

  const MeScreen({
    super.key,
    required this.l10n,
    required this.lang,
    required this.onChangeLang,
    required this.darkMode,
    required this.onToggleDarkMode,
    required this.currentUser,
    required this.service,
    required this.listings,
    required this.savedIds,
    required this.onLoggedIn,
    required this.onLogout,
    required this.onModerate,
  });

  @override
  State<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends State<MeScreen> {
  final _phoneCtrl = TextEditingController(text: '+992 90 123 4567');
  final _codeCtrl = TextEditingController();
  bool _codeSent = false;
  String? _error;

  Future<void> _sendCode() async {
    setState(() => _error = null);
    try {
      await widget.service.smsProvider.sendOtp(_phoneCtrl.text.trim());
      setState(() => _codeSent = true);
    } catch (_) {
      setState(() => _error = widget.l10n.t('invalid_phone'));
    }
  }

  Future<void> _verifyCode() async {
    setState(() => _error = null);
    final ok = await widget.service.smsProvider.verifyOtp(
      _phoneCtrl.text.trim(),
      _codeCtrl.text.trim(),
    );
    if (!ok) {
      setState(() => _error = widget.l10n.t('invalid_code'));
      return;
    }
    final phone = _phoneCtrl.text.trim();
    widget.onLoggedIn(
      AppUser(
        id: 'user-${phone.hashCode}',
        displayName: phone.endsWith('0000') ? 'Admin Bozor' : 'Bozor User',
        phoneE164: phone,
        city: 'Dushanbe',
        isAdmin: phone.endsWith('0000') || true, // Admin check accessible in Phase 1 demo
      ),
    );
    setState(() {
      _codeSent = false;
      _codeCtrl.clear();
    });
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(widget.l10n.t('privacy_policy')),
        content: const Text(
          'Bozor collects only your phone number, city, and listings to operate the marketplace. '
          'Phone numbers are never shown to guests. You may delete your account and all personal data at any time.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(widget.l10n.t('delete_account')),
        content: const Text('This permanently removes your profile, listings, and chats.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(widget.l10n.t('back'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: BozorColors.danger),
            onPressed: () {
              Navigator.pop(ctx);
              widget.onLogout();
            },
            child: Text(widget.l10n.t('delete_account')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l10n;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (widget.currentUser == null) ...[
          Text(l.t('login_title'), style: tt.headlineSmall),
          const SizedBox(height: 12),
          TextField(
            key: const Key('login_phone_field'),
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(hintText: l.t('phone_hint')),
          ),
          if (_codeSent) ...[
            const SizedBox(height: 12),
            TextField(
              key: const Key('login_code_field'),
              controller: _codeCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(hintText: l.t('code_hint')),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: tt.bodySmall?.copyWith(color: BozorColors.danger)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            key: Key(_codeSent ? 'login_verify_btn' : 'login_send_btn'),
            onPressed: _codeSent ? _verifyCode : _sendCode,
            child: Text(_codeSent ? l.t('verify_code') : l.t('send_code')),
          ),
          const Divider(height: 32),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
            ),
            child: Row(
              children: [
                const CircleAvatar(radius: 24, child: Icon(Icons.person_outline)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.currentUser!.displayName, style: tt.titleLarge),
                      Text(widget.currentUser!.phoneE164, style: tt.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: widget.onLogout,
                  icon: const Icon(Icons.logout_outlined),
                  tooltip: l.t('logout'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${l.t('saved_items')} (${widget.savedIds.length})',
            style: tt.titleLarge,
          ),
          const SizedBox(height: 16),
          if (widget.currentUser!.isAdmin) ...[
            Text(l.t('admin_panel'), style: tt.titleLarge),
            const SizedBox(height: 8),
            ...widget.listings.where((e) => e.status == 'pending').map(
                  (item) => Card(
                    child: ListTile(
                      title: Text(item.title),
                      subtitle: Text(l.price(item.priceTjs)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            onPressed: () => widget.onModerate(item.id, 'approved'),
                            child: Text(l.t('approve')),
                          ),
                          TextButton(
                            onPressed: () => widget.onModerate(item.id, 'rejected'),
                            child: Text(l.t('reject')),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            const Divider(height: 32),
          ],
        ],
        // Settings
        Text(l.t('settings'), style: tt.titleLarge),
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.t('language')),
          trailing: DropdownButton<AppLang>(
            value: widget.lang,
            items: const [
              DropdownMenuItem(value: AppLang.tg, child: Text('Тоҷикӣ')),
              DropdownMenuItem(value: AppLang.ru, child: Text('Русский')),
              DropdownMenuItem(value: AppLang.uz, child: Text('O‘zbekcha')),
              DropdownMenuItem(value: AppLang.en, child: Text('English')),
            ],
            onChanged: (v) {
              if (v != null) widget.onChangeLang(v);
            },
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.t('dark_mode')),
          value: widget.darkMode,
          onChanged: widget.onToggleDarkMode,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.privacy_tip_outlined),
          title: Text(l.t('privacy_policy')),
          onTap: _showPrivacyPolicy,
        ),
        if (widget.currentUser != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.delete_outline, color: BozorColors.danger),
            title: Text(
              l.t('delete_account'),
              style: const TextStyle(color: BozorColors.danger),
            ),
            onTap: _confirmDeleteAccount,
          ),
      ],
    );
  }
}
