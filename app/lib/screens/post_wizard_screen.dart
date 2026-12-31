import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../models/models.dart';

class PostWizardScreen extends StatefulWidget {
  final L10n l10n;
  final AppUser? currentUser;
  final VoidCallback onRequireLogin;
  final ValueChanged<ListingItem> onPublished;

  const PostWizardScreen({
    super.key,
    required this.l10n,
    required this.currentUser,
    required this.onRequireLogin,
    required this.onPublished,
  });

  @override
  State<PostWizardScreen> createState() => _PostWizardScreenState();
}

class _PostWizardScreenState extends State<PostWizardScreen> {
  int _step = 0; // 0: photos, 1: details, 2: confirm & publish
  final List<String> _photos = [];
  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _category = 'electronics';
  String _city = 'Dushanbe';

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (file != null) {
      setState(() => _photos.add(file.path));
    }
  }

  void _publish() {
    if (widget.currentUser == null) {
      widget.onRequireLogin();
      return;
    }
    final price = int.tryParse(_priceCtrl.text.trim()) ?? 0;
    if (_titleCtrl.text.trim().isEmpty || price <= 0) return;

    final item = ListingItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sellerId: widget.currentUser!.id,
      sellerName: widget.currentUser!.displayName,
      categoryId: _category,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      priceTjs: price,
      condition: 'used',
      city: _city,
      district: _districtCtrl.text.trim(),
      photoUrls: _photos.isNotEmpty
          ? _photos
          : ['https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=800&q=80'],
      status: 'approved',
      views: 1,
      createdAt: DateTime.now(),
    );

    widget.onPublished(item);
    setState(() {
      _step = 0;
      _photos.clear();
      _titleCtrl.clear();
      _priceCtrl.clear();
      _districtCtrl.clear();
      _descCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l10n;
    final tt = Theme.of(context).textTheme;

    if (widget.currentUser == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.t('login_needed'), style: tt.titleLarge),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: widget.onRequireLogin,
                child: Text(l.t('login_title')),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(value: (_step + 1) / 3),
          const SizedBox(height: 16),
          Text(
            _step == 0
                ? l.t('post_step1')
                : _step == 1
                    ? l.t('post_step2')
                    : l.t('post_step3'),
            style: tt.headlineSmall,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _step == 0
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
                          ),
                        ),
                        onPressed: _pickPhoto,
                        icon: const Icon(Icons.add_a_photo_outlined),
                        label: Text(l.t('add_photo')),
                      ),
                      const SizedBox(height: 12),
                      Text('${_photos.length} / 8', style: tt.bodySmall),
                    ],
                  )
                : _step == 1
                    ? ListView(
                        children: [
                          TextField(
                            key: const Key('post_title_field'),
                            controller: _titleCtrl,
                            decoration: InputDecoration(hintText: l.t('title')),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            key: const Key('post_price_field'),
                            controller: _priceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(hintText: l.t('price')),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _category,
                            items: ['transport', 'real_estate', 'electronics', 'home', 'jobs', 'services']
                                .map((c) => DropdownMenuItem(value: c, child: Text(l.t('cat_$c'))))
                                .toList(),
                            onChanged: (v) => setState(() => _category = v ?? 'electronics'),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _city,
                            items: ['Dushanbe', 'Khujand', 'Bokhtar', 'Kulob', 'Istaravshan', 'Khorog']
                                .map((c) => DropdownMenuItem(value: c, child: Text(l.t('city_$c'))))
                                .toList(),
                            onChanged: (v) => setState(() => _city = v ?? 'Dushanbe'),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _districtCtrl,
                            decoration: InputDecoration(hintText: l.t('district')),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _descCtrl,
                            maxLines: 3,
                            decoration: InputDecoration(hintText: l.t('description')),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_titleCtrl.text, style: tt.titleLarge),
                          const SizedBox(height: 8),
                          Text(
                            l.price(int.tryParse(_priceCtrl.text.trim()) ?? 0),
                            style: tt.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text('${l.t('city_$_city')} ${_districtCtrl.text}', style: tt.bodySmall),
                        ],
                      ),
          ),
          Row(
            children: [
              if (_step > 0)
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => setState(() => _step--),
                    child: Text(l.t('back')),
                  ),
                ),
              if (_step > 0) const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: Key(_step == 2 ? 'post_publish_btn' : 'post_next_btn'),
                  onPressed: _step < 2 ? () => setState(() => _step++) : _publish,
                  child: Text(_step < 2 ? l.t('next') : l.t('publish')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
