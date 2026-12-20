import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/wa.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/oil_logic.dart';
import '../../data/providers.dart';
import '../customer/c7_receipt_detail.dart';
import 'p7b_whatsapp_preview.dart';

enum _DateFilter { all, today, week, custom }

class P9ReportsScreen extends ConsumerStatefulWidget {
  const P9ReportsScreen({super.key, this.onBackToLauncher});

  final VoidCallback? onBackToLauncher;

  @override
  ConsumerState<P9ReportsScreen> createState() => _P9ReportsScreenState();
}

class _P9ReportsScreenState extends ConsumerState<P9ReportsScreen> {
  int _tab = 0;
  _DateFilter _dateFilter = _DateFilter.all;
  DateTime? _customDate;

  List<TransactionRecord> _filterTransactions(
    List<TransactionRecord> all,
    DateTime today,
  ) {
    final weekStart = today.subtract(const Duration(days: 6));
    return all.where((tx) {
      final d = dateOnly(tx.paidAt);
      return switch (_dateFilter) {
        _DateFilter.all => true,
        _DateFilter.today => d == today,
        _DateFilter.week => !d.isBefore(weekStart) && !d.isAfter(today),
        _DateFilter.custom => _customDate == null || d == dateOnly(_customDate!),
      };
    }).toList();
  }

  Future<void> _pickDate(BuildContext context, DateTime today) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _customDate ?? today,
      firstDate: DateTime(2024),
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      _customDate = picked;
      _dateFilter = _DateFilter.custom;
    });
  }

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(appStateProvider).value;
    if (snap == null) return const Center(child: CircularProgressIndicator());

    final today = dateOnly(DateTime.now());
    final filteredTx = _filterTransactions(snap.transactions, today);
    final total = filteredTx.fold<int>(0, (s, t) => s + t.total);
    final qris = filteredTx
        .where((t) => t.paymentMethod == PaymentMethod.qris)
        .fold<int>(0, (s, t) => s + t.total);
    final cash = filteredTx
        .where((t) => t.paymentMethod == PaymentMethod.cash)
        .fold<int>(0, (s, t) => s + t.total);
    final qrisPct = total == 0 ? 50 : ((qris * 100) / total).round();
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
        V2TopBar(
          title: Text('Laporan & Pengingat', style: headingStyle(size: 22)),
          trailing: widget.onBackToLauncher == null
              ? Text(
                  formatDateId(DateTime.now()),
                  style: bodyStyle(
                    size: 12,
                    color: AutoPasColors.textMuted,
                    tabular: true,
                  ),
                )
              : InkWell(
                  onTap: widget.onBackToLauncher,
                  child: Text(
                    'Ganti Mode',
                    style: bodyStyle(
                      size: 12,
                      weight: FontWeight.w600,
                      color: AutoPasColors.crimson,
                    ),
                  ),
                ),
        ),
        Container(
          width: double.infinity,
          color: AutoPasColors.ground,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _dateChip('Semua', _dateFilter == _DateFilter.all,
                    () => setState(() => _dateFilter = _DateFilter.all)),
                const SizedBox(width: 6),
                _dateChip('Hari Ini', _dateFilter == _DateFilter.today,
                    () => setState(() => _dateFilter = _DateFilter.today)),
                const SizedBox(width: 6),
                _dateChip('7 Hari', _dateFilter == _DateFilter.week,
                    () => setState(() => _dateFilter = _DateFilter.week)),
                const SizedBox(width: 6),
                _dateChip(
                  _dateFilter == _DateFilter.custom && _customDate != null
                      ? formatDateId(_customDate!)
                      : 'Pilih Tanggal',
                  _dateFilter == _DateFilter.custom,
                  () => _pickDate(context, today),
                  icon: Icons.calendar_today_outlined,
                ),
              ],
            ),
          ),
        ),
        const Hairline(),
        Container(
          width: double.infinity,
          color: AutoPasColors.tonal,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatRupiah(total),
                style: headingStyle(size: 38, tabular: true, height: 1.05),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 10,
                child: Row(
                  children: [
                    Expanded(
                      flex: qrisPct.clamp(1, 99),
                      child: Container(color: AutoPasColors.ink),
                    ),
                    Expanded(
                      flex: (100 - qrisPct).clamp(1, 99),
                      child: Container(color: AutoPasColors.safe),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'QRIS · ${formatRupiah(qris)} ($qrisPct%)',
                      overflow: TextOverflow.ellipsis,
                      style: bodyStyle(
                        size: 12,
                        weight: FontWeight.w600,
                        color: AutoPasColors.ink,
                        tabular: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tunai · ${formatRupiah(cash)} (${100 - qrisPct}%)',
                      textAlign: TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                      style: bodyStyle(
                        size: 12,
                        weight: FontWeight.w600,
                        color: AutoPasColors.safe,
                        tabular: true,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Hairline(),
        V2UnderlineTabs(
          labels: [
            'Transaksi (${filteredTx.length})',
            'Perlu Diingatkan (${dueItems.length})',
          ],
          currentIndex: _tab,
          onTap: (i) => setState(() => _tab = i),
        ),
        const Hairline(anchor: true),
        Expanded(
          child: _tab == 0
              ? (filteredTx.isEmpty
                  ? Center(
                      child: Text(
                        'Tidak ada transaksi pada filter tanggal ini.',
                        style: bodyStyle(
                          size: 13,
                          color: AutoPasColors.textMuted,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.zero,
                      itemCount: filteredTx.length,
                      separatorBuilder: (_, _) => const Hairline(),
                      itemBuilder: (_, idx) {
                        final tx = filteredTx[idx];
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    C7ReceiptDetailScreen(transaction: tx),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tx.invoiceNo,
                                        style: headingStyle(
                                            size: 14, tabular: true),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${snap.vehicleById(tx.vehicleId)?.plateNo ?? '-'} · ${tx.paymentMethod == PaymentMethod.qris ? 'QRIS' : 'Tunai'} · ${formatDateTimeId(tx.paidAt)}',
                                        overflow: TextOverflow.ellipsis,
                                        style: bodyStyle(
                                          size: 12,
                                          color: AutoPasColors.textMuted,
                                          tabular: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  formatRupiah(tx.total),
                                  style:
                                      headingStyle(size: 15.5, tabular: true),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.chevron_right_rounded,
                                    size: 18, color: AutoPasColors.textMuted),
                              ],
                            ),
                          ),
                        );
                      },
                    ))
              : ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: dueItems.length,
                  separatorBuilder: (_, _) => const Hairline(),
                  itemBuilder: (_, idx) {
                    final entry = dueItems[idx];
                    final isOverdue = entry.$4.status == OilStatus.overdue;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 86,
                            child: Text(
                              entry.$1.plateNo,
                              style: headingStyle(size: 15, tabular: true),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${entry.$2.name} · ${entry.$1.model}',
                                  overflow: TextOverflow.ellipsis,
                                  style: bodyStyle(
                                    size: 13,
                                    weight: FontWeight.w600,
                                    color: AutoPasColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isOverdue
                                      ? 'Lewat ${formatKm(entry.$4.remainingKm.abs())} · Target ${formatKm(entry.$3.targetKm)}'
                                      : 'Sisa ${formatKm(entry.$4.remainingKm)} · Target ${formatKm(entry.$3.targetKm)}',
                                  overflow: TextOverflow.ellipsis,
                                  style: bodyStyle(
                                    size: 11.5,
                                    weight: FontWeight.w600,
                                    color: isOverdue
                                        ? AutoPasColors.crimson
                                        : AutoPasColors.warn,
                                    tabular: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          AutoPasButton.whatsapp(
                            label: 'WA',
                            icon: null,
                            expand: false,
                            height: 32,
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
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _dateChip(
    String label,
    bool active,
    VoidCallback onTap, {
    IconData? icon,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: active ? AutoPasColors.ink : AutoPasColors.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: active ? AutoPasColors.ink : AutoPasColors.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 13,
                  color: active ? Colors.white : AutoPasColors.textMuted,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: bodyStyle(
                  size: 12,
                  weight: FontWeight.w600,
                  color: active ? Colors.white : AutoPasColors.ink,
                  tabular: true,
                ),
              ),
            ],
          ),
        ),
      );
}
