import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class C6HistoryScreen extends ConsumerWidget {
  const C6HistoryScreen({super.key, required this.onOpenReceipt});

  final ValueChanged<TransactionRecord> onOpenReceipt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(appStateProvider).value;
    final customer = ref.watch(activeCustomerProvider);
    if (snap == null || customer == null) return const SizedBox.shrink();

    final txs = snap.transactions
        .where((t) => t.customerId == customer.id)
        .toList();

    return Column(
      children: [
        DarkScreenHeader(
          title: 'Riwayat Servis',
          subtitle: '${txs.length} nota digital tercatat untuk akun Anda.',
          topRow: const AutoPasWordmark(onDark: true, size: 19),
        ),
        Expanded(
          child: txs.isEmpty
              ? Center(
                  child: Text('Belum ada riwayat transaksi.',
                      style: bodyStyle(size: 13)),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: txs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final tx = txs[idx];
                    final v = snap.vehicleById(tx.vehicleId);
                    return InkWell(
                      onTap: () => onOpenReceipt(tx),
                      borderRadius: BorderRadius.circular(12),
                      child: SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (v != null) PlateBadge(v.plateNo),
                                const Spacer(),
                                StatusPill.safe(
                                  tx.paymentMethod == PaymentMethod.qris
                                      ? 'QRIS'
                                      : 'TUNAI',
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              tx.invoiceNo,
                              style: headingStyle(
                                size: 13.5,
                                weight: FontWeight.w700,
                                tabular: true,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${formatDateTimeId(tx.paidAt)} · ${formatKm(tx.odometerKm)}',
                              style: bodyStyle(size: 12, tabular: true),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    tx.items.map((i) => i.name).join(', '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: bodyStyle(size: 12),
                                  ),
                                ),
                                const SizedBox(width: 8),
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
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
