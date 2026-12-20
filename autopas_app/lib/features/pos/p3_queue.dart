import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/wa.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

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
            label: '+ Walk-in',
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
                                      '$hh:$mm · ${q.source == QueueSource.walkinNoApp ? 'Tanpa App' : 'App'}',
                                      style: bodyStyle(
                                        size: 11.5,
                                        weight: FontWeight.w600,
                                        color: q.source ==
                                                QueueSource.walkinNoApp
                                            ? AutoPasColors.warn
                                            : AutoPasColors.textMuted,
                                        tabular: true,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (q.status != QueueStatus.done)
                                AutoPasButton.primary(
                                  label: 'Kasir →',
                                  expand: false,
                                  height: 36,
                                  onPressed: () =>
                                      widget.onOpenCashierForQueue(q),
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
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                cust == null
                                    ? '-'
                                    : formatWaDisplay(cust.phoneWa),
                                style: headingStyle(
                                  size: 12.5,
                                  weight: FontWeight.w400,
                                  color: AutoPasColors.textSecondary,
                                  tabular: true,
                                ),
                              ),
                              if (q.status == QueueStatus.waiting)
                                AutoPasButton.outline(
                                  label: 'Mulai',
                                  expand: false,
                                  height: 32,
                                  onPressed: () => ref
                                      .read(appStateProvider.notifier)
                                      .updateQueueStatus(
                                          q.id, QueueStatus.working),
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
