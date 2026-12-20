import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'p10_add_item.dart';

enum _CatalogFilter { all, service, goods, low }

class P8CatalogStockScreen extends ConsumerStatefulWidget {
  const P8CatalogStockScreen({super.key});

  @override
  ConsumerState<P8CatalogStockScreen> createState() =>
      _P8CatalogStockScreenState();
}

class _P8CatalogStockScreenState extends ConsumerState<P8CatalogStockScreen> {
  _CatalogFilter _filter = _CatalogFilter.all;

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(appStateProvider).value;
    if (snap == null) return const Center(child: CircularProgressIndicator());

    final svcCount =
        snap.catalog.where((c) => c.type == CatalogItemType.service).length;
    final items = snap.catalog.where((c) {
      return switch (_filter) {
        _CatalogFilter.all => true,
        _CatalogFilter.service => c.type == CatalogItemType.service,
        _CatalogFilter.goods => c.tracksStock,
        _CatalogFilter.low => c.isLowStock,
      };
    }).toList();

    return Column(
      children: [
        DarkScreenHeader(
          topRow: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AutoPasWordmark(onDark: true, size: 19),
              TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const P10AddItemScreen()),
                  );
                },
                style: TextButton.styleFrom(
                  backgroundColor: AutoPasColors.crimson,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: const Size(0, 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text(
                  '+ Tambah',
                  style: headingStyle(
                    size: 12,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          title: 'Katalog & Stok',
          subtitle: 'Kelola jasa servis, harga, dan stok oli/sparepart.',
          bottom: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _chip(_CatalogFilter.all, 'Semua (${snap.catalog.length})'),
                const SizedBox(width: 8),
                _chip(_CatalogFilter.service, 'Jasa ($svcCount)'),
                const SizedBox(width: 8),
                _chip(_CatalogFilter.goods, 'Oli/Part'),
                const SizedBox(width: 8),
                _chip(_CatalogFilter.low, 'Tipis'),
              ],
            ),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text('Tidak ada item di filter ini.',
                      style: bodyStyle(size: 13)),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final item = items[idx];
                    return SectionCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    StatusPill(
                                      label: switch (item.type) {
                                        CatalogItemType.service => 'JASA',
                                        CatalogItemType.oil => 'OLI',
                                        CatalogItemType.part => 'PART',
                                      },
                                      backgroundColor:
                                          item.type == CatalogItemType.service
                                              ? AutoPasColors.infoBg
                                              : AutoPasColors.canvas,
                                      foregroundColor:
                                          item.type == CatalogItemType.service
                                              ? AutoPasColors.infoFg
                                              : AutoPasColors.textSecondary,
                                    ),
                                    if (item.isLowStock) ...[
                                      const SizedBox(width: 6),
                                      StatusPill.warn('TIPIS'),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(item.name, style: headingStyle(size: 15)),
                                const SizedBox(height: 2),
                                Text(
                                  item.tracksStock
                                      ? '${item.sku} · ${formatRupiah(item.price)}'
                                      : '${item.sku} · ${item.durationMin} menit · ${formatRupiah(item.price)}',
                                  style: bodyStyle(size: 12, tabular: true),
                                ),
                              ],
                            ),
                          ),
                          if (item.tracksStock)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () => ref
                                      .read(appStateProvider.notifier)
                                      .adjustStock(item.id, -1),
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text(
                                  '${item.stock}',
                                  style: headingStyle(
                                    size: 15,
                                    weight: FontWeight.w800,
                                    color: item.isLowStock
                                        ? AutoPasColors.warnFg
                                        : AutoPasColors.textPrimary,
                                    tabular: true,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => ref
                                      .read(appStateProvider.notifier)
                                      .adjustStock(item.id, 1),
                                  icon: const Icon(Icons.add_circle_rounded),
                                  color: AutoPasColors.crimson,
                                ),
                              ],
                            )
                          else
                            IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        P10AddItemScreen(existing: item),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.edit_outlined, size: 20),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _chip(_CatalogFilter filter, String label) {
    final active = _filter == filter;
    return InkWell(
      onTap: () => setState(() => _filter = filter),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
