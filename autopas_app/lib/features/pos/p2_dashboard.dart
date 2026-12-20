import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    required this.onLock,
  });

  final VoidCallback onOpenQueue;
  final VoidCallback onOpenWalkIn;
  final VoidCallback onOpenCashier;
  final void Function(Vehicle vehicle, Customer customer, OilEvaluation eval)
      onSendReminderWa;
  final VoidCallback onOpenCatalog;
  final VoidCallback onLock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(appStateProvider).value;
    if (snap == null) return const Center(child: CircularProgressIndicator());

    final today = dateOnly(DateTime.now());
    final totalOmzet = snap.transactions.fold<int>(0, (s, t) => s + t.total);
    final qrisOmzet = snap.transactions
        .where((t) => t.paymentMethod == PaymentMethod.qris)
        .fold<int>(0, (s, t) => s + t.total);
    final cashOmzet = snap.transactions
        .where((t) => t.paymentMethod == PaymentMethod.cash)
        .fold<int>(0, (s, t) => s + t.total);

    final waitingCount =
        snap.queue.where((q) => q.status == QueueStatus.waiting).length;
    final workingCount =
        snap.queue.where((q) => q.status == QueueStatus.working).length;
    final lowStockCount = snap.catalog.where((c) => c.isLowStock).length;

    final dueOil = <(Vehicle, Customer, OilEvaluation)>[];
    for (final v in snap.vehicles) {
      final rem = snap.reminderForVehicle(v.id);
      if (rem == null) continue;
      final ev = evaluateOilReminder(
        reminder: rem,
        currentOdometerKm: v.lastOdometerKm,
        today: today,
      );
      if (ev.status != OilStatus.safe) {
        final cust = snap.customerById(v.customerId);
        if (cust != null) dueOil.add((v, cust, ev));
      }
    }

    final activeQueue =
        snap.queue.where((q) => q.status != QueueStatus.done).take(3).toList();

    return Column(
      children: [
        V2TopBar(
          showAnchor: false,
          title: Row(
            children: [
              Image.asset(
                'assets/images/smkn_pasirian.png',
                width: 19,
                height: 24,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 6),
              const Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: AutoPasWordmark(size: 21),
                ),
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatDateId(DateTime.now()),
                style: bodyStyle(
                  size: 12,
                  weight: FontWeight.w500,
                  color: AutoPasColors.textMuted,
                  tabular: true,
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Kunci Kasir',
                onPressed: onLock,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                icon: const Icon(
                  Icons.lock_outline_rounded,
                  size: 18,
                  color: AutoPasColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatRupiah(totalOmzet),
                      style: headingStyle(
                        size: 46,
                        letterSpacing: -1,
                        tabular: true,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 4,
                      children: [
                        Text(
                          'QRIS  ${formatRupiah(qrisOmzet)}',
                          style: bodyStyle(
                            size: 13,
                            weight: FontWeight.w600,
                            color: AutoPasColors.textSecondary,
                            tabular: true,
                          ),
                        ),
                        Text(
                          'Tunai  ${formatRupiah(cashOmzet)}',
                          style: bodyStyle(
                            size: 13,
                            weight: FontWeight.w600,
                            color: AutoPasColors.textSecondary,
                            tabular: true,
                          ),
                        ),
                        Text(
                          '${snap.transactions.length} nota',
                          style: bodyStyle(
                            size: 13,
                            color: AutoPasColors.textMuted,
                            tabular: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Hairline(anchor: true),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: AutoPasButton.primary(
                        label: '+ Transaksi Baru',
                        onPressed: onOpenCashier,
                      ),
                    ),
                    const SizedBox(width: 10),
                    AutoPasButton.outline(
                      label: 'Terima Mobil',
                      expand: false,
                      onPressed: onOpenWalkIn,
                    ),
                  ],
                ),
              ),
              const Hairline(),
              _sectionHeader('Pengingat Ganti Oli', '${dueOil.length} perlu WA'),
              const Hairline(),
              if (dueOil.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('Semua kendaraan terjadwal aman.',
                      style: bodyStyle(size: 13)),
                )
              else
                for (final entry in dueOil.take(3)) ...[
                  InkWell(
                    onTap: () => onSendReminderWa(entry.$1, entry.$2, entry.$3),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 13,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      entry.$1.plateNo,
                                      style: headingStyle(
                                          size: 15, tabular: true),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        entry.$2.name,
                                        overflow: TextOverflow.ellipsis,
                                        style: bodyStyle(
                                          size: 13,
                                          weight: FontWeight.w600,
                                          color: AutoPasColors.ink,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                StatusDotLabel.fromOilStatus(
                                  entry.$3.status,
                                  '${entry.$1.model} · ${entry.$3.label} (${formatKm(entry.$3.remainingKm)})',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          AutoPasButton.whatsapp(
                            label: 'WA',
                            icon: null,
                            expand: false,
                            height: 32,
                            onPressed: () =>
                                onSendReminderWa(entry.$1, entry.$2, entry.$3),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Hairline(),
                ],
              _sectionHeader('Antrian Aktif', '${activeQueue.length} kendaraan'),
              const Hairline(),
              for (final q in activeQueue) ...[
                Builder(builder: (_) {
                  final v = snap.vehicleById(q.vehicleId);
                  final c = snap.customerById(q.customerId);
                  return InkWell(
                    onTap: onOpenQueue,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 13,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 88,
                            child: Text(
                              v?.plateNo ?? '-',
                              style: headingStyle(size: 15, tabular: true),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  q.complaint,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: bodyStyle(
                                    size: 13,
                                    weight: FontWeight.w600,
                                    color: AutoPasColors.ink,
                                  ),
                                ),
                                Text(
                                  '${c?.name ?? '-'} · ${v?.model ?? '-'}',
                                  overflow: TextOverflow.ellipsis,
                                  style: bodyStyle(
                                    size: 11.5,
                                    color: AutoPasColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          q.status == QueueStatus.working
                              ? const StatusDotLabel(
                                  label: 'Kerja',
                                  color: AutoPasColors.ink,
                                )
                              : Text(
                                  'Tunggu',
                                  style: bodyStyle(
                                    size: 12,
                                    weight: FontWeight.w500,
                                    color: AutoPasColors.textMuted,
                                  ),
                                ),
                        ],
                      ),
                    ),
                  );
                }),
                const Hairline(),
              ],
            ],
          ),
        ),
        const Hairline(),
        Container(
          color: AutoPasColors.tonal,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              _stat('Menunggu', waitingCount, AutoPasColors.ink, onOpenQueue),
              _stat('Dikerjakan', workingCount, AutoPasColors.ink, onOpenQueue),
              _stat(
                'Stok Tipis',
                lowStockCount,
                lowStockCount > 0 ? AutoPasColors.warn : AutoPasColors.ink,
                onOpenCatalog,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionHeader(String title, String count) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: headingStyle(size: 16),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              count,
              style: bodyStyle(
                size: 12,
                weight: FontWeight.w500,
                color: AutoPasColors.textMuted,
                tabular: true,
              ),
            ),
          ],
        ),
      );

  Widget _stat(String label, int val, Color color, VoidCallback onTap) =>
      Expanded(
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$val',
                  style: headingStyle(size: 24, color: color, tabular: true)),
              Text(label,
                  style: bodyStyle(
                    size: 11.5,
                    weight: FontWeight.w500,
                    color: AutoPasColors.textMuted,
                  )),
            ],
          ),
        ),
      );
}
