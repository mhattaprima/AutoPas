import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/oil_logic.dart';
import '../../data/providers.dart';

class C3HomeScreen extends ConsumerWidget {
  const C3HomeScreen({
    super.key,
    required this.onOpenOilReminder,
    required this.onOpenGarage,
    required this.onOpenReceipt,
    required this.onOpenWorkshop,
  });

  final ValueChanged<Vehicle> onOpenOilReminder;
  final VoidCallback onOpenGarage;
  final ValueChanged<TransactionRecord> onOpenReceipt;
  final VoidCallback onOpenWorkshop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(appStateProvider).value;
    final customer = ref.watch(activeCustomerProvider);
    if (snap == null || customer == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final vehicles = snap.vehiclesForCustomer(customer.id);
    final activeId = ref.watch(activeVehicleIdProvider);
    final vehicle = vehicles.isEmpty
        ? null
        : vehicles.firstWhere(
            (v) => v.id == activeId,
            orElse: () => vehicles.first,
          );
    final reminder =
        vehicle == null ? null : snap.reminderForVehicle(vehicle.id);
    final eval = (vehicle != null && reminder != null)
        ? evaluateOilReminder(
            reminder: reminder,
            currentOdometerKm: vehicle.lastOdometerKm,
            today: DateTime.now(),
          )
        : null;
    final latestTxs = snap.transactions
        .where((t) => t.customerId == customer.id)
        .toList();

    return Column(
      children: [
        DarkScreenHeader(
          topRow: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AutoPasWordmark(onDark: true, size: 19),
              StatusPill.gold('TEFA TKRO'),
            ],
          ),
          title: 'Halo, ${customer.name}',
          subtitle: 'Pantau pengingat oli & riwayat servis mobil Anda.',
          bottom: vehicle == null
              ? null
              : InkWell(
                  onTap: onOpenGarage,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AutoPasColors.carbonSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AutoPasColors.carbonBorder),
                    ),
                    child: Row(
                      children: [
                        PlateBadge(vehicle.plateNo, onDark: true),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            vehicle.displayName,
                            style: headingStyle(
                              size: 13.5,
                              weight: FontWeight.w700,
                              color: AutoPasColors.onDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.expand_more_rounded,
                            color: AutoPasColors.onDarkMuted, size: 20),
                      ],
                    ),
                  ),
                ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (vehicle == null)
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Belum ada kendaraan terdaftar',
                          style: headingStyle(size: 16)),
                      const SizedBox(height: 6),
                      Text(
                        'Tambahkan mobil di tab Garasi atau minta kasir mencatat nomor WA Anda saat servis.',
                        style: bodyStyle(size: 13),
                      ),
                      const SizedBox(height: 12),
                      AutoPasButton.primary(
                        label: 'Buka Garasi',
                        onPressed: onOpenGarage,
                      ),
                    ],
                  ),
                )
              else if (reminder != null && eval != null) ...[
                if (eval.status == OilStatus.overdue) ...[
                  UrgentAlertCard(
                    title: 'Jadwal ganti oli telah lewat',
                    subtitle: eval.remainingKm <= 0
                        ? 'Lewat ${formatKm(eval.remainingKm.abs())} dari batas servis.'
                        : 'Lewat ${eval.remainingDays.abs()} hari dari jadwal.',
                    onTap: () => onOpenOilReminder(vehicle),
                  ),
                  const SizedBox(height: 12),
                ],
                SectionCard(
                  color: AutoPasColors.carbon,
                  borderColor: AutoPasColors.carbonBorder,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'PENGINGAT GANTI OLI',
                              overflow: TextOverflow.ellipsis,
                              style: headingStyle(
                                size: 10.5,
                                weight: FontWeight.w700,
                                color: AutoPasColors.onDarkMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusPill.fromOilStatus(eval.status, eval.label),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        eval.remainingKm <= 0
                            ? 'Lewat ${formatKm(eval.remainingKm.abs())}'
                            : '${formatKm(eval.remainingKm)} lagi',
                        style: headingStyle(
                          size: 28,
                          weight: FontWeight.w800,
                          color: AutoPasColors.onDark,
                          tabular: true,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Odometer kini ${formatKm(vehicle.lastOdometerKm)} · ${reminder.oilName}',
                        style: bodyStyle(
                          size: 12,
                          color: AutoPasColors.onDarkMuted,
                          tabular: true,
                        ),
                      ),
                      const SizedBox(height: 14),
                      OilProgressGauge(
                        onDark: true,
                        distanceProgress: eval.distanceProgress,
                        timeProgress: eval.timeProgress,
                        status: eval.status,
                        distanceLabel:
                            'Target ${formatKm(reminder.targetKm)}',
                        timeLabel: formatDateId(reminder.targetDate),
                      ),
                      const SizedBox(height: 14),
                      AutoPasButton.primary(
                        label: 'Update Odometer & Detail',
                        icon: Icons.speed_rounded,
                        onPressed: () => onOpenOilReminder(vehicle),
                      ),
                    ],
                  ),
                ),
              ] else
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Belum ada data ganti oli',
                          style: headingStyle(size: 15)),
                      const SizedBox(height: 4),
                      Text(
                        'Pengingat otomatis aktif setelah transaksi ganti oli pertama di kasir AutoPas.',
                        style: bodyStyle(size: 12.5),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Transaksi Terakhir',
                      overflow: TextOverflow.ellipsis,
                      style: headingStyle(size: 15),
                    ),
                  ),
                  TextButton(
                    onPressed: onOpenWorkshop,
                    child: const Text('Info Bengkel'),
                  ),
                ],
              ),
              if (latestTxs.isEmpty)
                SectionCard(
                  child: Text('Belum ada riwayat servis.',
                      style: bodyStyle(size: 13)),
                )
              else
                ...latestTxs.take(2).map((tx) {
                  final v = snap.vehicleById(tx.vehicleId);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () => onOpenReceipt(tx),
                      borderRadius: BorderRadius.circular(12),
                      child: SectionCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tx.invoiceNo,
                                    style: headingStyle(
                                      size: 12.5,
                                      weight: FontWeight.w700,
                                      tabular: true,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${v?.plateNo ?? '-'} · ${formatDateId(tx.paidAt)}',
                                    style: bodyStyle(size: 12, tabular: true),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatRupiah(tx.total),
                              style: headingStyle(
                                size: 14,
                                weight: FontWeight.w800,
                                tabular: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}
