import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    final latestTxs =
        snap.transactions.where((t) => t.customerId == customer.id).toList();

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
              const AutoPasWordmark(size: 22),
            ],
          ),
          trailing: vehicle == null
              ? null
              : InkWell(
                  onTap: onOpenGarage,
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AutoPasColors.surface,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AutoPasColors.ink),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          vehicle.plateNo,
                          style: headingStyle(
                            size: 13,
                            weight: FontWeight.w700,
                            tabular: true,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.keyboard_arrow_down_rounded,
                            size: 16, color: AutoPasColors.ink),
                      ],
                    ),
                  ),
                ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              if (vehicle == null)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Belum ada kendaraan terdaftar',
                          style: headingStyle(size: 20)),
                      const SizedBox(height: 6),
                      Text(
                        'Tambahkan mobil di tab Garasi atau minta kasir mencatat nomor WA Anda saat servis.',
                        style: bodyStyle(size: 13.5),
                      ),
                      const SizedBox(height: 16),
                      AutoPasButton.primary(
                        label: 'Buka Garasi',
                        onPressed: onOpenGarage,
                      ),
                    ],
                  ),
                )
              else if (reminder != null && eval != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              vehicle.displayName,
                              overflow: TextOverflow.ellipsis,
                              style: headingStyle(size: 20),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusDotLabel.fromOilStatus(
                            eval.status,
                            switch (eval.status) {
                              OilStatus.safe => 'Aman',
                              OilStatus.warn => 'Segera ganti',
                              OilStatus.overdue => 'Lewat jadwal',
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${customer.name} · Tahun ${vehicle.year}',
                        style: bodyStyle(
                          size: 13,
                          color: AutoPasColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.end,
                        spacing: 8,
                        children: [
                          Text(
                            eval.remainingKm <= 0
                                ? 'Lewat ${formatKm(eval.remainingKm.abs())}'
                                : formatKm(eval.remainingKm),
                            style: headingStyle(
                              size: 50,
                              weight: FontWeight.w700,
                              letterSpacing: -1.2,
                              color: eval.status == OilStatus.overdue
                                  ? AutoPasColors.crimson
                                  : AutoPasColors.ink,
                              tabular: true,
                              height: 1.0,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              eval.remainingKm <= 0
                                  ? 'dari jadwal oli'
                                  : 'lagi sebelum ganti oli',
                              style: bodyStyle(
                                size: 13.5,
                                weight: FontWeight.w500,
                                color: AutoPasColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      OilMeterTrack(
                        label: 'Jarak tempuh',
                        value:
                            '${formatKm(vehicle.lastOdometerKm)} / ${formatKm(reminder.targetKm)}',
                        progress: eval.distanceProgress,
                        status: eval.remainingKm <= 0
                            ? OilStatus.overdue
                            : eval.remainingKm <= 1000
                                ? OilStatus.warn
                                : OilStatus.safe,
                      ),
                      const SizedBox(height: 14),
                      OilMeterTrack(
                        label: 'Batas waktu',
                        value:
                            '${formatDateId(reminder.targetDate)} · ${eval.remainingDays <= 0 ? 'Lewat ${eval.remainingDays.abs()} hr' : '${eval.remainingDays} hr lagi'}',
                        progress: eval.timeProgress,
                        status: eval.remainingDays <= 0
                            ? OilStatus.overdue
                            : eval.remainingDays <= 30
                                ? OilStatus.warn
                                : OilStatus.safe,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${reminder.oilName} · Interval ${reminder.preset.shortLabel}',
                        style: bodyStyle(
                          size: 12,
                          color: AutoPasColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 18),
                      AutoPasButton.primary(
                        label: 'Update Odometer & Detail',
                        onPressed: () => onOpenOilReminder(vehicle),
                      ),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Belum ada data ganti oli',
                          style: headingStyle(size: 18)),
                      const SizedBox(height: 4),
                      Text(
                        'Pengingat otomatis aktif setelah transaksi ganti oli pertama di kasir AutoPas.',
                        style: bodyStyle(size: 13),
                      ),
                    ],
                  ),
                ),
              const Hairline(anchor: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Riwayat Servis',
                        overflow: TextOverflow.ellipsis,
                        style: headingStyle(size: 17),
                      ),
                    ),
                    InkWell(
                      onTap: onOpenWorkshop,
                      child: Text(
                        'Info bengkel →',
                        style: bodyStyle(
                          size: 12.5,
                          weight: FontWeight.w600,
                          color: AutoPasColors.crimson,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Hairline(),
              if (latestTxs.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('Belum ada riwayat servis.',
                      style: bodyStyle(size: 13)),
                )
              else
                for (final tx in latestTxs.take(3)) ...[
                  InkWell(
                    onTap: () => onOpenReceipt(tx),
                    child: Padding(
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
                                  tx.items.isEmpty
                                      ? tx.invoiceNo
                                      : tx.items.first.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: bodyStyle(
                                    size: 14,
                                    weight: FontWeight.w600,
                                    color: AutoPasColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${formatDateId(tx.paidAt)} · ${formatKm(tx.odometerKm)} · ${tx.paymentMethod == PaymentMethod.qris ? 'QRIS' : 'Tunai'}',
                                  style: bodyStyle(
                                    size: 12,
                                    color: AutoPasColors.textMuted,
                                    tabular: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatRupiah(tx.total),
                                style: headingStyle(
                                  size: 15.5,
                                  weight: FontWeight.w700,
                                  tabular: true,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const StatusDotLabel(
                                label: 'Lunas',
                                color: AutoPasColors.safe,
                                dotSize: 6,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bengkel TKR SMKN Pasirian',
                      style: bodyStyle(
                        size: 12.5,
                        weight: FontWeight.w600,
                        color: AutoPasColors.ink,
                      ),
                    ),
                    Text(
                      'Sen–Sab · 07:30–15:00 WIB',
                      style: bodyStyle(
                        size: 11.5,
                        color: AutoPasColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: onOpenWorkshop,
                child: Text(
                  'Chat WA →',
                  style: bodyStyle(
                    size: 12.5,
                    weight: FontWeight.w700,
                    color: AutoPasColors.safe,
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
