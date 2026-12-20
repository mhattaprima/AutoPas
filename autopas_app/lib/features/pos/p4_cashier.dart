import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/seed_data.dart';
import 'p3b_walkin_form.dart';
import 'p5_payment.dart';

/// Step 1/2 — Pilih mobil pelanggan lalu pilih jasa/oli/part.
class P4CashierScreen extends ConsumerStatefulWidget {
  const P4CashierScreen({super.key, this.initialQueueItem});

  final QueueItem? initialQueueItem;

  @override
  ConsumerState<P4CashierScreen> createState() => _P4CashierScreenState();
}

class _P4CashierScreenState extends ConsumerState<P4CashierScreen> {
  CatalogItemType? _filter;
  String _query = '';
  String? _selectedVehicleId;
  String? _activeQueueId;

  Future<void> _pickVehicle(AutoPasSnapshot snap) async {
    final chosen = await showModalBottomSheet<Vehicle>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AutoPasColors.ground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Pilih Kendaraan', style: headingStyle(size: 20)),
                  ),
                  AutoPasButton.primary(
                    label: '+ Mobil Baru',
                    expand: false,
                    height: 36,
                    onPressed: () => Navigator.pop(
                      ctx,
                      const Vehicle(
                        id: '__new__',
                        customerId: '',
                        plateNo: '',
                        brand: '',
                        model: '',
                        year: 0,
                        lastOdometerKm: 0,
                        color: '',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Hairline(),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: snap.vehicles.length,
                separatorBuilder: (_, _) => const Hairline(),
                itemBuilder: (_, idx) {
                  final v = snap.vehicles[idx];
                  final c = snap.customerById(v.customerId);
                  final selected = v.id == _selectedVehicleId;
                  return InkWell(
                    onTap: () => Navigator.pop(ctx, v),
                    child: Container(
                      color: selected
                          ? AutoPasColors.tonal
                          : AutoPasColors.ground,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 92,
                            child: Text(
                              v.plateNo,
                              style: headingStyle(size: 15, tabular: true),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  v.displayName,
                                  style: bodyStyle(
                                    size: 13.5,
                                    weight: FontWeight.w600,
                                    color: AutoPasColors.ink,
                                  ),
                                ),
                                Text(
                                  '${c?.name ?? '-'} · ${formatKm(v.lastOdometerKm)}',
                                  style: bodyStyle(
                                    size: 12,
                                    color: AutoPasColors.textMuted,
                                    tabular: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (selected)
                            const Icon(Icons.check_rounded,
                                color: AutoPasColors.crimson, size: 20),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (chosen == null || !mounted) return;
    if (chosen.id == '__new__') {
      final created = await Navigator.push<QueueItem>(
        context,
        MaterialPageRoute(builder: (_) => const P3bWalkInFormScreen()),
      );
      if (created != null && mounted) {
        setState(() {
          _selectedVehicleId = created.vehicleId;
          _activeQueueId = created.id;
        });
      }
      return;
    }
    setState(() {
      _selectedVehicleId = chosen.id;
      _activeQueueId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(appStateProvider).value;
    final cart = ref.watch(cartProvider);
    if (snap == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_selectedVehicleId == null && snap.vehicles.isNotEmpty) {
      _selectedVehicleId =
          widget.initialQueueItem?.vehicleId ?? snap.vehicles.first.id;
      _activeQueueId = widget.initialQueueItem?.id;
    }
    final vehicle = _selectedVehicleId == null
        ? null
        : snap.vehicleById(_selectedVehicleId!);
    final customer =
        vehicle == null ? null : snap.customerById(vehicle.customerId);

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
            title: Text('Kasir', style: headingStyle(size: 20)),
            trailing: Text(
              '1 / 2',
              style: headingStyle(
                size: 14,
                weight: FontWeight.w600,
                color: AutoPasColors.textMuted,
                tabular: true,
              ),
            ),
            bottom: Column(
              children: [
                if (vehicle != null)
                  Container(
                    color: AutoPasColors.tonal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        PlateBadge(vehicle.plateNo),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                customer?.name ?? vehicle.displayName,
                                overflow: TextOverflow.ellipsis,
                                style: bodyStyle(
                                  size: 13.5,
                                  weight: FontWeight.w600,
                                  color: AutoPasColors.ink,
                                ),
                              ),
                              Text(
                                '${vehicle.model} · ${formatKm(vehicle.lastOdometerKm)}',
                                overflow: TextOverflow.ellipsis,
                                style: bodyStyle(
                                  size: 11.5,
                                  color: AutoPasColors.textMuted,
                                  tabular: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () => _pickVehicle(snap),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 4),
                            child: Text(
                              'Ganti',
                              style: bodyStyle(
                                size: 12.5,
                                weight: FontWeight.w700,
                                color: AutoPasColors.crimson,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                  child: TextField(
                    onChanged: (v) => setState(() => _query = v),
                    style: bodyStyle(size: 13.5, color: AutoPasColors.ink),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded,
                          size: 19, color: AutoPasColors.textMuted),
                      hintText: 'Cari oli, jasa, atau sparepart...',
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
                          vertical: 14,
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
                                            ? 'Stok tipis: ${item.stock} pcs'
                                            : 'Stok ${item.stock} pcs')
                                        : '± ${item.durationMin} menit',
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
                                  const SizedBox(height: 2),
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
                                  height: 36,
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
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '$totalQty item',
                              style: bodyStyle(
                                size: 12,
                                weight: FontWeight.w500,
                                color: AutoPasColors.textMuted,
                                tabular: true,
                              ),
                            ),
                            if (totalQty > 0)
                              InkWell(
                                onTap: () =>
                                    ref.read(cartProvider.notifier).clear(),
                                child: Text(
                                  'Kosongkan',
                                  style: bodyStyle(
                                    size: 12,
                                    weight: FontWeight.w600,
                                    color: AutoPasColors.crimson,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            formatRupiah(subtotal),
                            style: headingStyle(size: 24, tabular: true),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AutoPasButton.primary(
                    label: 'Lanjut Bayar →',
                    expand: false,
                    onPressed: (cartItems.isEmpty || vehicle == null)
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => P5PaymentScreen(
                                  customerId: vehicle.customerId,
                                  vehicleId: vehicle.id,
                                  queueId: _activeQueueId,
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
