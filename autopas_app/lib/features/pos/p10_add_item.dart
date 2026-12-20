import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class P10AddItemScreen extends ConsumerStatefulWidget {
  const P10AddItemScreen({super.key, this.existing});

  final CatalogItem? existing;

  @override
  ConsumerState<P10AddItemScreen> createState() => _P10AddItemScreenState();
}

class _P10AddItemScreenState extends ConsumerState<P10AddItemScreen> {
  late CatalogItemType _type;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _skuCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _durationCtrl;
  late final TextEditingController _stockCtrl;
  late OilPreset _oilPreset;
  late bool _isActive;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? CatalogItemType.service;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _skuCtrl = TextEditingController(text: e?.sku ?? '');
    _priceCtrl = TextEditingController(text: e == null ? '' : '${e.price}');
    _durationCtrl =
        TextEditingController(text: e == null ? '30' : '${e.durationMin}');
    _stockCtrl = TextEditingController(text: e == null ? '0' : '${e.stock}');
    _oilPreset = e?.defaultOilPreset ?? OilPreset.semiSynthetic;
    _isActive = e?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _skuCtrl.dispose();
    _priceCtrl.dispose();
    _durationCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final sku = _skuCtrl.text.trim();
    final price = parseIntDigits(_priceCtrl.text);
    if (name.isEmpty || sku.isEmpty) {
      setState(() => _error = 'Nama dan kode SKU wajib diisi.');
      return;
    }
    if (price <= 0) {
      setState(() => _error = 'Masukkan harga yang lebih besar dari 0.');
      return;
    }
    final item = CatalogItem(
      id: widget.existing?.id ??
          'cat-${DateTime.now().microsecondsSinceEpoch}',
      sku: sku.toUpperCase(),
      name: name,
      type: _type,
      price: price,
      stock: _type == CatalogItemType.service
          ? 0
          : parseIntDigits(_stockCtrl.text),
      durationMin: _type == CatalogItemType.service
          ? parseIntDigits(_durationCtrl.text)
          : 0,
      defaultOilPreset: _type == CatalogItemType.oil ? _oilPreset : null,
      isActive: _isActive,
    );
    await ref.read(appStateProvider.notifier).saveCatalogItem(item);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          DarkScreenHeader(
            topRow: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: AutoPasColors.onDark),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 10),
                StatusPill.gold(widget.existing == null ? 'BARU' : 'EDIT'),
              ],
            ),
            title: widget.existing == null
                ? 'Tambah Item & Layanan'
                : 'Edit Item & Layanan',
            subtitle: 'Tentukan harga jasa servis, oli, atau sparepart.',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('JENIS ITEM',
                          style: headingStyle(
                            size: 11,
                            weight: FontWeight.w700,
                            color: AutoPasColors.textSecondary,
                          )),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                              child: _seg(
                                  CatalogItemType.service, 'Jasa Servis')),
                          const SizedBox(width: 6),
                          Expanded(
                              child: _seg(CatalogItemType.oil, 'Oli Mesin')),
                          const SizedBox(width: 6),
                          Expanded(
                              child: _seg(CatalogItemType.part, 'Sparepart')),
                        ],
                      ),
                      const SizedBox(height: 14),
                      AppInputField(
                        key: const Key('p10_name'),
                        label: 'Nama Item / Layanan',
                        controller: _nameCtrl,
                        hint: 'Spooring 3D',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: AppInputField(
                              key: const Key('p10_sku'),
                              label: 'Kode SKU',
                              controller: _skuCtrl,
                              hint: 'SVC-SP-03',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppInputField(
                              key: const Key('p10_price'),
                              label: 'Harga (Rp)',
                              controller: _priceCtrl,
                              hint: '120000',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_type == CatalogItemType.service)
                        AppInputField(
                          key: const Key('p10_duration'),
                          label: 'Estimasi Durasi (menit)',
                          controller: _durationCtrl,
                          hint: '45',
                          keyboardType: TextInputType.number,
                        )
                      else
                        AppInputField(
                          key: const Key('p10_stock'),
                          label: 'Stok Awal (pcs)',
                          controller: _stockCtrl,
                          hint: '10',
                          keyboardType: TextInputType.number,
                        ),
                      if (_type == CatalogItemType.oil) ...[
                        const SizedBox(height: 12),
                        DropdownButtonFormField<OilPreset>(
                          initialValue: _oilPreset,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Default Preset Pengingat Oli',
                          ),
                          items: [
                            for (final p in OilPreset.values)
                              DropdownMenuItem(
                                value: p,
                                child: Text('${p.label} (${p.shortLabel})'),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _oilPreset = v);
                          },
                        ),
                      ],
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _isActive,
                        activeThumbColor: AutoPasColors.crimson,
                        title: Text(
                          'Tampilkan di Kasir POS',
                          style: bodyStyle(
                            size: 13,
                            weight: FontWeight.w600,
                            color: AutoPasColors.textPrimary,
                          ),
                        ),
                        onChanged: (v) => setState(() => _isActive = v),
                      ),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: bodyStyle(
                      size: 12.5,
                      weight: FontWeight.w600,
                      color: AutoPasColors.dangerFg,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                AutoPasButton.primary(
                  label: 'Simpan ke Katalog',
                  icon: Icons.save_rounded,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _seg(CatalogItemType type, String label) {
    final active = _type == type;
    return InkWell(
      onTap: () => setState(() => _type = type),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? AutoPasColors.carbon : AutoPasColors.canvas,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? AutoPasColors.carbon : AutoPasColors.borderStrong,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: headingStyle(
            size: 11.5,
            weight: FontWeight.w700,
            color: active ? Colors.white : AutoPasColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
