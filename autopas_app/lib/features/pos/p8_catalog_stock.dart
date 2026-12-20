import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(appStateProvider).value;
    if (snap == null) return const Center(child: CircularProgressIndicator());

    final svcCount =
        snap.catalog.where((c) => c.type == CatalogItemType.service).length;
    final lowCount = snap.catalog.where((c) => c.isLowStock).length;
    final q = _query.trim().toLowerCase();
    final items = snap.catalog.where((c) {
      final matchesFilter = switch (_filter) {
        _CatalogFilter.all => true,
        _CatalogFilter.service => c.type == CatalogItemType.service,
        _CatalogFilter.goods => c.tracksStock,
        _CatalogFilter.low => c.isLowStock,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.sku.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        V2TopBar(
          title: Text('Katalog & Stok', style: headingStyle(size: 22)),
          trailing: AutoPasButton.primary(
            label: '+ Tambah',
            expand: false,
            height: 36,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const P10AddItemScreen()),
              );
            },
          ),
          bottom: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: bodyStyle(size: 13.5, color: AutoPasColors.ink),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded,
                        size: 19, color: AutoPasColors.textMuted),
                    hintText: 'Cari layanan, oli, atau sparepart...',
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              V2UnderlineTabs(
                labels: [
                  'Semua (${snap.catalog.length})',
                  'Jasa ($svcCount)',
                  'Oli/Part',
                  'Tipis ($lowCount)',
                ],
                currentIndex: _CatalogFilter.values.indexOf(_filter),
                onTap: (i) =>
                    setState(() => _filter = _CatalogFilter.values[i]),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text('Tidak ada item di filter ini.',
                      style: bodyStyle(size: 13)),
                )
              : ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Hairline(),
                  itemBuilder: (_, idx) {
                    final item = items[idx];
                    return Container(
                      color: item.isLowStock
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
                                  item.isActive
                                      ? item.name
                                      : '${item.name} · Nonaktif',
                                  style: bodyStyle(
                                    size: 14,
                                    weight: FontWeight.w600,
                                    color: item.isActive
                                        ? AutoPasColors.ink
                                        : AutoPasColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.tracksStock
                                      ? '${formatRupiah(item.price)}${item.isLowStock ? ' · Stok tipis' : ''}'
                                      : '± ${item.durationMin} menit · ${formatRupiah(item.price)}',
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
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (item.tracksStock)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AutoPasButton.outline(
                                  key: Key('edit_${item.id}'),
                                  label: 'Edit',
                                  expand: false,
                                  height: 32,
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            P10AddItemScreen(existing: item),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _stepBtn(
                                      label: '−',
                                      filled: false,
                                      onTap: () => ref
                                          .read(appStateProvider.notifier)
                                          .adjustStock(item.id, -1),
                                    ),
                                    SizedBox(
                                      width: 30,
                                      child: Text(
                                        '${item.stock}',
                                        textAlign: TextAlign.center,
                                        style: headingStyle(
                                          size: 15.5,
                                          color: item.isLowStock
                                              ? AutoPasColors.warn
                                              : AutoPasColors.ink,
                                          tabular: true,
                                        ),
                                      ),
                                    ),
                                    _stepBtn(
                                      label: '+',
                                      filled: true,
                                      onTap: () => ref
                                          .read(appStateProvider.notifier)
                                          .adjustStock(item.id, 1),
                                    ),
                                  ],
                                ),
                              ],
                            )
                          else
                            AutoPasButton.outline(
                              key: Key('edit_${item.id}'),
                              label: 'Edit',
                              expand: false,
                              height: 32,
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        P10AddItemScreen(existing: item),
                                  ),
                                );
                              },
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
            color: filled ? AutoPasColors.ink : AutoPasColors.surface,
            borderRadius: BorderRadius.circular(6),
            border:
                filled ? null : Border.all(color: AutoPasColors.hairline),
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
