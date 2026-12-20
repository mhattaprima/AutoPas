import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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

    final txs =
        snap.transactions.where((t) => t.customerId == customer.id).toList();

    return Column(
      children: [
        V2TopBar(
          title: Text('Riwayat Servis', style: headingStyle(size: 22)),
          trailing: Text(
            '${txs.length} nota',
            style: bodyStyle(
              size: 12.5,
              weight: FontWeight.w500,
              color: AutoPasColors.textMuted,
              tabular: true,
            ),
          ),
        ),
        Expanded(
          child: txs.isEmpty
              ? Center(
                  child: Text('Belum ada riwayat transaksi.',
                      style: bodyStyle(size: 13)),
                )
              : ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: txs.length,
                  separatorBuilder: (_, _) => const Hairline(),
                  itemBuilder: (_, idx) {
                    final tx = txs[idx];
                    final v = snap.vehicleById(tx.vehicleId);
                    return InkWell(
                      onTap: () => onOpenReceipt(tx),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  tx.invoiceNo,
                                  style: headingStyle(size: 14, tabular: true),
                                ),
                                Text(
                                  formatRupiah(tx.total),
                                  style: headingStyle(size: 16, tabular: true),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${v?.plateNo ?? '-'} · ${tx.items.map((i) => i.name).join(', ')}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: bodyStyle(size: 12.5),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${formatDateTimeId(tx.paidAt)} · ${formatKm(tx.odometerKm)}',
                                  style: bodyStyle(
                                    size: 11.5,
                                    color: AutoPasColors.textMuted,
                                    tabular: true,
                                  ),
                                ),
                                StatusDotLabel(
                                  label:
                                      'Lunas · ${tx.paymentMethod == PaymentMethod.qris ? 'QRIS' : 'Tunai'}',
                                  color: AutoPasColors.safe,
                                  dotSize: 6,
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
