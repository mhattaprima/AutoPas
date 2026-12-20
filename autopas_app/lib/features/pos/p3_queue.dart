import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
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

    final items = snap.queue.where((q) => q.status == _filter).toList();

    return Column(
      children: [
        DarkScreenHeader(
          topRow: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AutoPasWordmark(onDark: true, size: 19),
              TextButton.icon(
                onPressed: widget.onAddWalkIn,
                style: TextButton.styleFrom(
                  backgroundColor: AutoPasColors.crimson,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: const Size(0, 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                label: Text(
                  '+ Walk-in',
                  style: headingStyle(
                    size: 12,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          title: 'Antrian Bengkel',
          subtitle:
              'Layani pelanggan beraplikasi maupun walk-in tanpa aplikasi.',
          bottom: Row(
            children: [
              _tab(QueueStatus.waiting, 'Menunggu'),
              const SizedBox(width: 8),
              _tab(QueueStatus.working, 'Dikerjakan'),
              const SizedBox(width: 8),
              _tab(QueueStatus.done, 'Selesai'),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text('Belum ada antrian di status ini.',
                      style: bodyStyle(size: 13)),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final q = items[idx];
                    final cust = snap.customerById(q.customerId);
                    final veh = snap.vehicleById(q.vehicleId);
                    return SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (veh != null) PlateBadge(veh.plateNo),
                              const SizedBox(width: 8),
                              StatusPill(
                                label: q.source == QueueSource.walkinNoApp
                                    ? 'TANPA APP'
                                    : 'APP',
                                backgroundColor:
                                    q.source == QueueSource.walkinNoApp
                                        ? AutoPasColors.warnBg
                                        : AutoPasColors.infoBg,
                                foregroundColor:
                                    q.source == QueueSource.walkinNoApp
                                        ? AutoPasColors.warnFg
                                        : AutoPasColors.infoFg,
                              ),
                              const Spacer(),
                              Text(
                                '${q.createdAt.hour.toString().padLeft(2, '0')}:${q.createdAt.minute.toString().padLeft(2, '0')}',
                                style: bodyStyle(size: 12, tabular: true),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${cust?.name ?? '-'} · ${veh?.displayName ?? '-'}',
                            style: headingStyle(size: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${q.complaint} · ${formatKm(veh?.lastOdometerKm ?? 0)}',
                            style: bodyStyle(size: 12.5, tabular: true),
                          ),
                          if (q.status != QueueStatus.done) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                if (q.status == QueueStatus.waiting)
                                  Expanded(
                                    child: AutoPasButton.outline(
                                      label: 'Mulai Kerjakan',
                                      onPressed: () => ref
                                          .read(appStateProvider.notifier)
                                          .updateQueueStatus(
                                              q.id, QueueStatus.working),
                                    ),
                                  ),
                                if (q.status == QueueStatus.waiting)
                                  const SizedBox(width: 8),
                                Expanded(
                                  child: AutoPasButton.carbon(
                                    label: 'Kasir →',
                                    onPressed: () =>
                                        widget.onOpenCashierForQueue(q),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _tab(QueueStatus status, String label) {
    final active = _filter == status;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _filter = status),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? AutoPasColors.crimson
                : AutoPasColors.carbonSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: active
                  ? AutoPasColors.crimson
                  : AutoPasColors.carbonBorder,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: headingStyle(
              size: 12,
              weight: FontWeight.w700,
              color: active ? Colors.white : AutoPasColors.onDarkMuted,
            ),
          ),
        ),
      ),
    );
  }
}
