import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/wa.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/oil_logic.dart';
import '../../data/providers.dart';
import 'p7b_whatsapp_preview.dart';

class P9ReportsScreen extends ConsumerStatefulWidget {
  const P9ReportsScreen({super.key, this.onBackToLauncher});

  final VoidCallback? onBackToLauncher;

  @override
  ConsumerState<P9ReportsScreen> createState() => _P9ReportsScreenState();
}

class _P9ReportsScreenState extends ConsumerState<P9ReportsScreen> {
  int _tab = 0; // 0 = Transaksi, 1 = Perlu Diingatkan

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(appStateProvider).value;
    if (snap == null) return const Center(child: CircularProgressIndicator());

    final total = snap.transactions.fold<int>(0, (s, t) => s + t.total);
    final qris = snap.transactions
        .where((t) => t.paymentMethod == PaymentMethod.qris)
        .fold<int>(0, (s, t) => s + t.total);
    final cash = snap.transactions
        .where((t) => t.paymentMethod == PaymentMethod.cash)
        .fold<int>(0, (s, t) => s + t.total);
    final qrisRatio = total == 0 ? 0.5 : (qris / total).clamp(0.0, 1.0);

    final today = dateOnly(DateTime.now());
    final dueItems = <(Vehicle, Customer, OilReminder, OilEvaluation)>[];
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
        if (cust != null) dueItems.add((v, cust, rem, ev));
      }
    }

    return Column(
      children: [
        DarkScreenHeader(
          topRow: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AutoPasWordmark(onDark: true, size: 19),
              if (widget.onBackToLauncher != null)
                TextButton.icon(
                  onPressed: widget.onBackToLauncher,
                  icon: const Icon(Icons.swap_horiz_rounded,
                      size: 16, color: AutoPasColors.onDarkMuted),
                  label: Text(
                    'Ganti Mode',
                    style:
                        bodyStyle(size: 12, color: AutoPasColors.onDarkMuted),
                  ),
                ),
            ],
          ),
          title: 'Laporan & Pengingat',
          subtitle: 'Hari Ini · ${formatDateId(DateTime.now())}',
          bottom: Row(
            children: [
              Expanded(child: _tabBtn(0, 'Transaksi (${snap.transactions.length})')),
              const SizedBox(width: 8),
              Expanded(
                  child: _tabBtn(1, 'Perlu Diingatkan (${dueItems.length})')),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('KOMPOSISI QRIS VS TUNAI',
                        style: headingStyle(
                          size: 11,
                          weight: FontWeight.w700,
                          color: AutoPasColors.textSecondary,
                        )),
                    const SizedBox(height: 6),
                    Text(
                      formatRupiah(total),
                      style: headingStyle(
                        size: 22,
                        weight: FontWeight.w800,
                        tabular: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        height: 12,
                        child: Row(
                          children: [
                            Expanded(
                              flex: (qrisRatio * 100).round().clamp(1, 99),
                              child: Container(color: AutoPasColors.infoFg),
                            ),
                            Expanded(
                              flex: ((1 - qrisRatio) * 100).round().clamp(1, 99),
                              child: Container(color: AutoPasColors.safeFg),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'QRIS: ${formatRupiah(qris)}',
                            overflow: TextOverflow.ellipsis,
                            style: headingStyle(
                              size: 12,
                              weight: FontWeight.w700,
                              color: AutoPasColors.infoFg,
                              tabular: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tunai: ${formatRupiah(cash)}',
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.ellipsis,
                            style: headingStyle(
                              size: 12,
                              weight: FontWeight.w700,
                              color: AutoPasColors.safeFg,
                              tabular: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (_tab == 0)
                for (final tx in snap.transactions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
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
                                    size: 13,
                                    weight: FontWeight.w700,
                                    tabular: true,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${snap.vehicleById(tx.vehicleId)?.plateNo ?? '-'} · ${tx.paymentMethod == PaymentMethod.qris ? 'QRIS' : 'Tunai'}',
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
                  )
              else
                for (final entry in dueItems)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SectionCard(
                      borderColor: entry.$4.status == OilStatus.overdue
                          ? const Color(0xFFFECACA)
                          : AutoPasColors.border,
                      color: entry.$4.status == OilStatus.overdue
                          ? AutoPasColors.dangerBg
                          : AutoPasColors.surface,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    PlateBadge(entry.$1.plateNo),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: StatusPill.fromOilStatus(
                                        entry.$4.status,
                                        entry.$4.label,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${entry.$2.name} · ${entry.$1.displayName}',
                                  style: headingStyle(size: 14),
                                ),
                                Text(
                                  'Target ${formatKm(entry.$3.targetKm)} / ${formatDateId(entry.$3.targetDate)}',
                                  style: bodyStyle(size: 12, tabular: true),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          AutoPasButton.whatsapp(
                            label: 'WA',
                            expand: false,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => P7bWhatsappPreviewScreen(
                                    title: 'Pengingat Ganti Oli',
                                    customerName: entry.$2.name,
                                    phoneWa: entry.$2.phoneWa,
                                    messageBuilder: (includeInvite) =>
                                        buildOilReminderWaMessage(
                                      customerName: entry.$2.name,
                                      vehicleLabel: entry.$1.displayName,
                                      plateNo: entry.$1.plateNo,
                                      oilStatusLabel: entry.$4.label,
                                      targetSummary:
                                          '${formatKm(entry.$3.targetKm)} atau ${formatDateId(entry.$3.targetDate)}',
                                      includeAppInvite: includeInvite,
                                    ),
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
        ),
      ],
    );
  }

  Widget _tabBtn(int idx, String label) {
    final active = _tab == idx;
    return InkWell(
      onTap: () => setState(() => _tab = idx),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color:
              active ? AutoPasColors.crimson : AutoPasColors.carbonSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                active ? AutoPasColors.crimson : AutoPasColors.carbonBorder,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: headingStyle(
            size: 11.5,
            weight: FontWeight.w700,
            color: active ? Colors.white : AutoPasColors.onDarkMuted,
          ),
        ),
      ),
    );
  }
}
