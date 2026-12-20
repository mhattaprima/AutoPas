import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/wa.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'p7b_whatsapp_preview.dart';
import 'receipt_detail_screen.dart';

class P3QueueScreen extends ConsumerStatefulWidget {
  const P3QueueScreen({
    super.key,
    required this.onAddWalkIn,
    required this.onOpenCashierForQueue,
  });

  final VoidCallback onAddWalkIn;
  final ValueChanged<QueueItem> onOpenCashierForQueue;

  @override
  ConsumerState<P3QueueScreen> createState() => _P3QueueScreenState();
}

class _P3QueueScreenState extends ConsumerState<P3QueueScreen> {
  QueueStatus _filter = QueueStatus.waiting;

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(appStateProvider).value;
    if (snap == null) return const Center(child: CircularProgressIndicator());

    final waitCnt =
        snap.queue.where((q) => q.status == QueueStatus.waiting).length;
    final workCnt =
        snap.queue.where((q) => q.status == QueueStatus.working).length;
    final doneCnt =
        snap.queue.where((q) => q.status == QueueStatus.done).length;
    final items = snap.queue.where((q) => q.status == _filter).toList();
    final tabOrder = [
      QueueStatus.waiting,
      QueueStatus.working,
      QueueStatus.done,
    ];

    return Column(
      children: [
        V2TopBar(
          title: Text('Antrian Servis', style: headingStyle(size: 22)),
          trailing: AutoPasButton.primary(
            label: '+ Terima Mobil',
            expand: false,
            height: 36,
            onPressed: widget.onAddWalkIn,
          ),
          bottom: V2UnderlineTabs(
            labels: [
              'Menunggu ($waitCnt)',
              'Dikerjakan ($workCnt)',
              'Selesai ($doneCnt)',
            ],
            currentIndex: tabOrder.indexOf(_filter),
            onTap: (i) => setState(() => _filter = tabOrder[i]),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text('Belum ada antrian di status ini.',
                      style: bodyStyle(size: 13)),
                )
              : ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Hairline(),
                  itemBuilder: (_, idx) {
                    final q = items[idx];
                    final cust = snap.customerById(q.customerId);
                    final veh = snap.vehicleById(q.vehicleId);
                    final hh = q.createdAt.hour.toString().padLeft(2, '0');
                    final mm = q.createdAt.minute.toString().padLeft(2, '0');
                    TransactionRecord? latestTx;
                    if (q.status == QueueStatus.done) {
                      final matching = snap.transactions
                          .where((t) => t.vehicleId == q.vehicleId)
                          .toList()
                        ..sort((a, b) => b.paidAt.compareTo(a.paidAt));
                      if (matching.isNotEmpty) latestTx = matching.first;
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 10,
                                  children: [
                                    Text(
                                      veh?.plateNo ?? '-',
                                      style: headingStyle(
                                        size: 19,
                                        tabular: true,
                                      ),
                                    ),
                                    Text(
                                      '$hh:$mm',
                                      style: bodyStyle(
                                        size: 11.5,
                                        weight: FontWeight.w600,
                                        color: AutoPasColors.textMuted,
                                        tabular: true,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (q.status != QueueStatus.done)
                                AutoPasButton.primary(
                                  label: 'Bayar →',
                                  expand: false,
                                  height: 36,
                                  onPressed: () =>
                                      widget.onOpenCashierForQueue(q),
                                )
                              else if (latestTx != null)
                                AutoPasButton.outline(
                                  label: 'Nota',
                                  expand: false,
                                  height: 34,
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ReceiptDetailScreen(
                                          transaction: latestTx!,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${veh?.displayName ?? '-'} · ${cust?.name ?? '-'}',
                            style: bodyStyle(
                              size: 14,
                              weight: FontWeight.w600,
                              color: AutoPasColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${q.complaint} · ${formatKm(veh?.lastOdometerKm ?? 0)}',
                            style: bodyStyle(
                              size: 12.5,
                              color: AutoPasColors.textMuted,
                              tabular: true,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  cust == null
                                      ? '-'
                                      : formatWaDisplay(cust.phoneWa),
                                  overflow: TextOverflow.ellipsis,
                                  style: headingStyle(
                                    size: 12.5,
                                    weight: FontWeight.w400,
                                    color: AutoPasColors.textSecondary,
                                    tabular: true,
                                  ),
                                ),
                              ),
                              if (q.status == QueueStatus.waiting) ...[
                                AutoPasButton.outline(
                                  label: 'Mulai',
                                  expand: false,
                                  height: 32,
                                  onPressed: () => ref
                                      .read(appStateProvider.notifier)
                                      .updateQueueStatus(
                                          q.id, QueueStatus.working),
                                ),
                                const SizedBox(width: 6),
                              ],
                              if (cust != null)
                                AutoPasButton.whatsapp(
                                  label: 'WA',
                                  icon: null,
                                  expand: false,
                                  height: 32,
                                  onPressed: () {
                                    final msg = latestTx != null
                                        ? buildReceiptWaMessage(
                                            customerName: cust.name,
                                            invoiceNo: latestTx.invoiceNo,
                                            vehicleLabel:
                                                veh?.displayName ?? '-',
                                            plateNo: veh?.plateNo ?? '-',
                                            odometerKm: latestTx.odometerKm,
                                            total: latestTx.total,
                                            paymentLabel:
                                                latestTx.paymentMethod ==
                                                        PaymentMethod.qris
                                                    ? 'QRIS'
                                                    : 'Tunai',
                                          )
                                        : 'Halo ${cust.name},\nUpdate dari *Bengkel AutoPas — SMKN Pasirian* untuk ${veh?.displayName ?? 'kendaraan Anda'} (${veh?.plateNo ?? '-'}): ${q.status == QueueStatus.done ? 'servis sudah selesai dan siap diambil.' : 'kendaraan sedang dalam antrian/pengerjaan.'}';
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            P7bWhatsappPreviewScreen(
                                          title: 'Hubungi Pelanggan',
                                          customerName: cust.name,
                                          phoneWa: cust.phoneWa,
                                          message: msg,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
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
}
