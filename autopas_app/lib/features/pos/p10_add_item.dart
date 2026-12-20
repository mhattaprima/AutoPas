import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    final rawSku = _skuCtrl.text.trim();
    final price = parseIntDigits(_priceCtrl.text);
    if (name.isEmpty) {
      setState(() => _error = 'Nama item wajib diisi.');
      return;
    }
    if (price <= 0) {
      setState(() => _error = 'Masukkan harga yang lebih besar dari 0.');
      return;
    }
    final prefix = switch (_type) {
      CatalogItemType.service => 'JASA',
      CatalogItemType.oil => 'OLI',
      CatalogItemType.part => 'PART',
    };
    final autoSuffix = (DateTime.now().millisecondsSinceEpoch % 10000)
        .toString()
        .padLeft(4, '0');
    final sku = rawSku.isEmpty ? '$prefix-$autoSuffix' : rawSku.toUpperCase();
    final item = CatalogItem(
      id: widget.existing?.id ??
          'cat-${DateTime.now().microsecondsSinceEpoch}',
      sku: sku,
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

  Future<void> _confirmDelete(CatalogItem existing) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Item?'),
        content: Text('Hapus "${existing.name}" dari katalog?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AutoPasColors.crimson),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(appStateProvider.notifier).deleteCatalogItem(existing.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          V2TopBar(
            showBack: true,
            title: Text(
              widget.existing == null
                  ? 'Tambah Item & Harga'
                  : 'Edit Item & Harga',
              style: headingStyle(size: 20),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Jenis Item',
                  style: bodyStyle(
                    size: 12.5,
                    weight: FontWeight.w600,
                    color: AutoPasColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                        child: _seg(CatalogItemType.service, 'Jasa Servis')),
                    const SizedBox(width: 6),
                    Expanded(child: _seg(CatalogItemType.oil, 'Oli Mesin')),
                    const SizedBox(width: 6),
                    Expanded(child: _seg(CatalogItemType.part, 'Sparepart')),
                  ],
                ),
                const SizedBox(height: 16),
                AppInputField(
                  key: const Key('p10_name'),
                  label: 'Nama Item / Layanan',
                  controller: _nameCtrl,
                  hint: 'Spooring 3D',
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: AppInputField(
                        key: const Key('p10_sku'),
                        label: 'Kode SKU (opsional)',
                        controller: _skuCtrl,
                        hint: 'Otomatis jika kosong',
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
                const SizedBox(height: 14),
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
                  const SizedBox(height: 14),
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
                    'Tampilkan di Kasir',
                    style: bodyStyle(
                      size: 13.5,
                      weight: FontWeight.w600,
                      color: AutoPasColors.ink,
                    ),
                  ),
                  onChanged: (v) => setState(() => _isActive = v),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _error!,
                    style: bodyStyle(
                      size: 12.5,
                      weight: FontWeight.w600,
                      color: AutoPasColors.crimson,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Hairline(anchor: true),
          Container(
            color: AutoPasColors.surface,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.existing != null) ...[
                    OutlinedButton(
                      onPressed: () => _confirmDelete(widget.existing!),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AutoPasColors.crimson,
                        side: const BorderSide(color: AutoPasColors.crimson),
                        minimumSize: const Size(double.infinity, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Hapus Item'),
                    ),
                    const SizedBox(height: 8),
                  ],
                  AutoPasButton.primary(
                    label: 'Simpan ke Katalog',
                    onPressed: _save,
                  ),
                ],
              ),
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
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: active ? AutoPasColors.ink : AutoPasColors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: active ? AutoPasColors.ink : AutoPasColors.hairline,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: bodyStyle(
            size: 12,
            weight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? Colors.white : AutoPasColors.ink,
          ),
        ),
      ),
    );
  }
}
