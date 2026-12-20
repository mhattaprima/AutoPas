import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'p5_vehicle_oil_preset.dart';

class P4CatalogCartScreen extends ConsumerStatefulWidget {
  const P4CatalogCartScreen({super.key, this.initialQueueItem});

  final QueueItem? initialQueueItem;

  @override
  ConsumerState<P4CatalogCartScreen> createState() =>
      _P4CatalogCartScreenState();
}

class _P4CatalogCartScreenState extends ConsumerState<P4CatalogCartScreen> {
  CatalogItemType? _filter;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(appStateProvider).value;
    final cart = ref.watch(cartProvider);
    if (snap == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final q = _query.trim().toLowerCase();
    final activeCatalog = snap.catalog.where((c) {
      if (!c.isActive) return false;
      if (_filter != null && c.type != _filter) return false;
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.sku.toLowerCase().contains(q);
    }).toList();

    final cartItems = buildCartItems(cart, snap.catalog);
    final subtotal = cartItems.fold<int>(0, (s, i) => s + i.lineTotal);
    final totalQty = cartItems.fold<int>(0, (s, i) => s + i.qty);

    final filters = <CatalogItemType?>[
      null,
      CatalogItemType.oil,
      CatalogItemType.service,
      CatalogItemType.part,
    ];

    return Scaffold(
      body: Column(
        children: [
          V2TopBar(
            showBack: true,
            title: Text('Pilih Layanan & Oli', style: headingStyle(size: 20)),
            trailing: Text(
              '1 / 3',
              style: headingStyle(
                size: 14,
                weight: FontWeight.w600,
                color: AutoPasColors.textMuted,
                tabular: true,
              ),
            ),
            bottom: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: TextField(
                    onChanged: (v) => setState(() => _query = v),
                    style: bodyStyle(size: 13.5, color: AutoPasColors.ink),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded,
                          size: 19, color: AutoPasColors.textMuted),
                      hintText: 'Cari jasa, oli, atau sparepart...',
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                V2UnderlineTabs(
                  labels: const ['Semua', 'Oli', 'Jasa', 'Part'],
                  currentIndex: filters.indexOf(_filter),
                  onTap: (i) => setState(() => _filter = filters[i]),
                ),
              ],
            ),
          ),
          Expanded(
            child: activeCatalog.isEmpty
                ? Center(
                    child: Text('Item tidak ditemukan.',
                        style: bodyStyle(size: 13)),
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: activeCatalog.length,
                    separatorBuilder: (_, _) => const Hairline(),
                    itemBuilder: (_, idx) {
                      final item = activeCatalog[idx];
                      final qty = cart[item.id] ?? 0;
                      final selected = qty > 0;
                      return Container(
                        color: selected
                            ? AutoPasColors.tonal
                            : AutoPasColors.ground,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: bodyStyle(
                                      size: 14,
                                      weight: FontWeight.w600,
                                      color: AutoPasColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.tracksStock
                                        ? (item.isLowStock
                                            ? 'Stok tipis: ${item.stock} pcs tersisa'
                                            : '${item.sku} · Stok ${item.stock}')
                                        : '${item.sku} · ± ${item.durationMin} menit',
                                    style: bodyStyle(
                                      size: 11.5,
                                      weight: item.isLowStock
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: item.isLowStock
                                          ? AutoPasColors.warn
                                          : AutoPasColors.textMuted,
                                      tabular: true,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    formatRupiah(item.price),
                                    style: headingStyle(
                                      size: 15,
                                      color: selected
                                          ? AutoPasColors.crimson
                                          : AutoPasColors.ink,
                                      tabular: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            if (!selected)
                              SizedBox(
                                width: 98,
                                child: AutoPasButton.outline(
                                  key: Key('add_${item.id}'),
                                  label: '+ Tambah',
                                  height: 34,
                                  onPressed: () => ref
                                      .read(cartProvider.notifier)
                                      .add(item.id),
                                ),
                              )
                            else
                              SizedBox(
                                width: 98,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _stepBtn(
                                      label: '−',
                                      filled: false,
                                      onTap: () => ref
                                          .read(cartProvider.notifier)
                                          .decrement(item.id),
                                    ),
                                    Text(
                                      '$qty',
                                      style: headingStyle(
                                        size: 15,
                                        tabular: true,
                                      ),
                                    ),
                                    _stepBtn(
                                      label: '+',
                                      filled: true,
                                      onTap: () => ref
                                          .read(cartProvider.notifier)
                                          .add(item.id),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const Hairline(anchor: true),
          Container(
            color: AutoPasColors.surface,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$totalQty item dipilih',
                          style: bodyStyle(
                            size: 12,
                            weight: FontWeight.w500,
                            color: AutoPasColors.textMuted,
                            tabular: true,
                          ),
                        ),
                        Text(
                          formatRupiah(subtotal),
                          style: headingStyle(size: 24, tabular: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AutoPasButton.primary(
                    label: 'Lanjut →',
                    expand: false,
                    onPressed: cartItems.isEmpty
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => P5VehicleOilPresetScreen(
                                  queueItem: widget.initialQueueItem,
                                ),
                              ),
                            );
                          },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepBtn({
    required String label,
    required bool filled,
    required VoidCallback onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: filled ? AutoPasColors.crimson : AutoPasColors.surface,
            borderRadius: BorderRadius.circular(6),
            border: filled
                ? null
                : Border.all(color: AutoPasColors.hairline),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: bodyStyle(
              size: 16,
              weight: FontWeight.w700,
              color: filled ? Colors.white : AutoPasColors.ink,
            ),
          ),
        ),
      );
}
