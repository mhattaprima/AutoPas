import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/oil_logic.dart';
import '../../data/providers.dart';

class P2DashboardScreen extends ConsumerWidget {
  const P2DashboardScreen({
    super.key,
    required this.onOpenQueue,
    required this.onOpenWalkIn,
    required this.onOpenCashier,
    required this.onSendReminderWa,
    required this.onOpenCatalog,
  });

  final VoidCallback onOpenQueue;
  final VoidCallback onOpenWalkIn;
  final VoidCallback onOpenCashier;
  final void Function(Vehicle vehicle, Customer customer, OilEvaluation eval)
      onSendReminderWa;
  final VoidCallback onOpenCatalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(appStateProvider).value;
    final cashier = ref.watch(posCashierProvider);
    if (snap == null) return const Center(child: CircularProgressIndicator());

    final today = dateOnly(DateTime.now());
    final totalOmzet = snap.transactions.fold<int>(0, (s, t) => s + t.total);
    final qrisOmzet = snap.transactions
        .where((t) => t.paymentMethod == PaymentMethod.qris)
        .fold<int>(0, (s, t) => s + t.total);
    final cashOmzet = snap.transactions
        .where((t) => t.paymentMethod == PaymentMethod.cash)
        .fold<int>(0, (s, t) => s + t.total);

    final activeQueueCount =
        snap.queue.where((q) => q.status != QueueStatus.done).length;
    final lowStockCount = snap.catalog.where((c) => c.isLowStock).length;

    final overdueList = <(Vehicle, Customer, OilEvaluation)>[];
    for (final v in snap.vehicles) {
      final rem = snap.reminderForVehicle(v.id);
      if (rem == null) continue;
      final ev = evaluateOilReminder(
        reminder: rem,
        currentOdometerKm: v.lastOdometerKm,
        today: today,
      );
      if (ev.status == OilStatus.overdue) {
        final cust = snap.customerById(v.customerId);
        if (cust != null) overdueList.add((v, cust, ev));
      }
    }

    return Column(
      children: [
        DarkScreenHeader(
          topRow: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AutoPasWordmark(onDark: true, size: 19),
              StatusPill.gold('POS'),
            ],
          ),
          title: 'Ringkasan Hari Ini',
          subtitle: '$cashier · Teaching Factory SMKN Pasirian',
          bottom: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AutoPasColors.carbonSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AutoPasColors.carbonBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL OMZET HARI INI',
                  style: headingStyle(
                    size: 10.5,
                    weight: FontWeight.w700,
                    color: AutoPasColors.onDarkMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(totalOmzet),
                  style: headingStyle(
                    size: 28,
                    weight: FontWeight.w800,
                    color: AutoPasColors.onDark,
                    tabular: true,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _SplitPill(
                        label: 'QRIS',
                        value: formatRupiah(qrisOmzet),
                        dotColor: const Color(0xFF38BDF8),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SplitPill(
                        label: 'Tunai',
                        value: formatRupiah(cashOmzet),
                        dotColor: const Color(0xFF4ADE80),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _KpiTile(
                      label: 'Antrian',
                      value: '$activeQueueCount',
                      onTap: onOpenQueue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _KpiTile(
                      label: 'Lewat Oli',
                      value: '${overdueList.length}',
                      highlight: overdueList.isNotEmpty,
                      onTap: onOpenQueue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _KpiTile(
                      label: 'Stok Tipis',
                      value: '$lowStockCount',
                      onTap: onOpenCatalog,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AutoPasButton.outline(
                      label: '+ Walk-in',
                      icon: Icons.person_add_alt_1_rounded,
                      onPressed: onOpenWalkIn,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AutoPasButton.primary(
                      label: 'Kasir POS',
                      icon: Icons.point_of_sale_rounded,
                      onPressed: onOpenCashier,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Perlu Diingatkan (Lewat Jadwal Oli)',
                  style: headingStyle(size: 14.5)),
              const SizedBox(height: 8),
              if (overdueList.isEmpty)
                SectionCard(
                  child: Text('Semua kendaraan terjadwal masih aman.',
                      style: bodyStyle(size: 13)),
                )
              else
                for (final entry in overdueList)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: UrgentAlertCard(
                      title: '${entry.$1.plateNo} · ${entry.$2.name}',
                      subtitle: entry.$3.remainingKm <= 0
                          ? 'Lewat ${formatKm(entry.$3.remainingKm.abs())} dari jadwal'
                          : 'Lewat ${entry.$3.remainingDays.abs()} hari dari jadwal',
                      trailing: TextButton(
                        onPressed: () =>
                            onSendReminderWa(entry.$1, entry.$2, entry.$3),
                        style: TextButton.styleFrom(
                          backgroundColor: AutoPasColors.surface,
                          foregroundColor: AutoPasColors.safeFg,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 34),
                        ),
                        child: Text(
                          'WA',
                          style: headingStyle(
                            size: 12,
                            weight: FontWeight.w800,
                            color: AutoPasColors.safeFg,
                          ),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SplitPill extends StatelessWidget {
  const _SplitPill({
    required this.label,
    required this.value,
    required this.dotColor,
  });

  final String label;
  final String value;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AutoPasColors.carbon,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AutoPasColors.carbonBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '$label · $value',
              style: headingStyle(
                size: 11.5,
                weight: FontWeight.w700,
                color: AutoPasColors.onDark,
                tabular: true,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    this.highlight = false,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool highlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SectionCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        color: highlight ? AutoPasColors.dangerBg : AutoPasColors.surface,
        borderColor: highlight ? const Color(0xFFFECACA) : AutoPasColors.border,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: headingStyle(
                size: 22,
                weight: FontWeight.w800,
                color: highlight
                    ? AutoPasColors.dangerFg
                    : AutoPasColors.textPrimary,
                tabular: true,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: bodyStyle(
                size: 11.5,
                weight: FontWeight.w600,
                color: highlight
                    ? AutoPasColors.dangerFg
                    : AutoPasColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
