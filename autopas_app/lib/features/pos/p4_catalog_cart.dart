import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'p5_vehicle_oil_preset.dart';

class P4CatalogCartScreen extends ConsumerStatefulWidget {
  const P4CatalogCartScreen({
    super.key,
    this.initialQueueItem,
  });

  final QueueItem? initialQueueItem;

  @override
  ConsumerState<P4CatalogCartScreen> createState() =>
      _P4CatalogCartScreenState();
}

class _P4CatalogCartScreenState extends ConsumerState<P4CatalogCartScreen> {
  CatalogItemType? _filter;

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(appStateProvider).value;
    final cart = ref.watch(cartProvider);
    if (snap == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final activeCatalog = snap.catalog
        .where((c) => c.isActive && (_filter == null || c.type == _filter))
        .toList();
    final cartItems = buildCartItems(cart, snap.catalog);
    final subtotal = cartItems.fold<int>(0, (s, i) => s + i.lineTotal);
    final totalQty = cartItems.fold<int>(0, (s, i) => s + i.qty);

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
                Text(
                  'Langkah 1/3',
                  style: headingStyle(
                    size: 12,
                    weight: FontWeight.w700,
                    color: AutoPasColors.gold,
                  ),
                ),
              ],
            ),
            title: 'Pilih Layanan & Item',
            subtitle: widget.initialQueueItem == null
                ? 'Tap item untuk menambahkan ke keranjang.'
                : 'Melayani antrian kendaraan terpilih.',
            bottom: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(null, 'Semua'),
                  const SizedBox(width: 8),
                  _chip(CatalogItemType.service, 'Jasa'),
                  const SizedBox(width: 8),
                  _chip(CatalogItemType.oil, 'Oli'),
                  const SizedBox(width: 8),
                  _chip(CatalogItemType.part, 'Part'),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: activeCatalog.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final item = activeCatalog[idx];
                final qty = cart[item.id] ?? 0;
                return SectionCard(
                  borderColor: qty > 0
                      ? AutoPasColors.crimson
                      : AutoPasColors.border,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: headingStyle(size: 14.5)),
                            const SizedBox(height: 3),
                            Text(
                              item.tracksStock
                                  ? '${item.sku} · Stok ${item.stock}'
                                  : '${item.sku} · ±${item.durationMin} mnt',
                              style: bodyStyle(
                                size: 11.5,
                                color: item.isLowStock
                                    ? AutoPasColors.warnFg
                                    : AutoPasColors.textMuted,
                                tabular: true,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatRupiah(item.price),
                              style: headingStyle(
                                size: 13.5,
                                weight: FontWeight.w800,
                                color: AutoPasColors.crimson,
                                tabular: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (qty == 0)
                        AutoPasButton.carbon(
                          key: Key('add_${item.id}'),
                          label: '+ Pilih',
                          expand: false,
                          onPressed: () =>
                              ref.read(cartProvider.notifier).add(item.id),
                        )
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => ref
                                  .read(cartProvider.notifier)
                                  .decrement(item.id),
                              icon: const Icon(Icons.remove_circle_outline),
                              color: AutoPasColors.textPrimary,
                            ),
                            Text(
                              '$qty',
                              style: headingStyle(
                                size: 15,
                                weight: FontWeight.w800,
                                tabular: true,
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  ref.read(cartProvider.notifier).add(item.id),
                              icon: const Icon(Icons.add_circle_rounded),
                              color: AutoPasColors.crimson,
                            ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: AutoPasColors.surface,
              border: Border(top: BorderSide(color: AutoPasColors.border)),
            ),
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
                          style: bodyStyle(size: 12),
                        ),
                        Text(
                          formatRupiah(subtotal),
                          style: headingStyle(
                            size: 18,
                            weight: FontWeight.w800,
                            tabular: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AutoPasButton.primary(
                      label: 'Lanjut →',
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
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(CatalogItemType? type, String label) {
    final active = _filter == type;
    return InkWell(
      onTap: () => setState(() => _filter = type),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color:
              active ? AutoPasColors.crimson : AutoPasColors.carbonSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                active ? AutoPasColors.crimson : AutoPasColors.carbonBorder,
          ),
        ),
        child: Text(
          label,
          style: headingStyle(
            size: 12,
            weight: FontWeight.w700,
            color: active ? Colors.white : AutoPasColors.onDarkMuted,
          ),
        ),
      ),
    );
  }
}
