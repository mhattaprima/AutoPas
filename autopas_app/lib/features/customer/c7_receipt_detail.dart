import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/wa.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class C7ReceiptDetailScreen extends ConsumerWidget {
  const C7ReceiptDetailScreen({super.key, required this.transaction});

  final TransactionRecord transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(appStateProvider).value;
    final customer = snap?.customerById(transaction.customerId);
    final vehicle = snap?.vehicleById(transaction.vehicleId);
    final payLabel =
        transaction.paymentMethod == PaymentMethod.qris ? 'QRIS' : 'Tunai';

    final nextOil = transaction.nextOilTargetKm != null &&
            transaction.nextOilTargetDate != null
        ? '${formatKm(transaction.nextOilTargetKm!)} atau ${formatDateId(transaction.nextOilTargetDate!)}'
        : null;

    final summaryText = buildReceiptWaMessage(
      customerName: customer?.name ?? 'Pelanggan',
      invoiceNo: transaction.invoiceNo,
      vehicleLabel: vehicle?.displayName ?? '-',
      plateNo: vehicle?.plateNo ?? '-',
      odometerKm: transaction.odometerKm,
      total: transaction.total,
      paymentLabel: payLabel,
      nextOilSummary: nextOil,
      includeAppInvite: false,
    );

    return Scaffold(
      body: Column(
        children: [
          V2TopBar(
            showBack: true,
            title: Text(
              transaction.invoiceNo,
              style: headingStyle(size: 18, tabular: true),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              formatRupiah(transaction.total),
                              style: headingStyle(size: 38, tabular: true),
                            ),
                          ),
                          StatusDotLabel(
                            label: 'Lunas · $payLabel',
                            color: AutoPasColors.safe,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${vehicle?.displayName ?? '-'} · ${vehicle?.plateNo ?? '-'} · ${formatKm(transaction.odometerKm)}\n${customer?.name ?? '-'} · ${formatDateTimeId(transaction.paidAt)}',
                        style: bodyStyle(
                          size: 12.5,
                          color: AutoPasColors.textMuted,
                          tabular: true,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const Hairline(),
                for (final item in transaction.items) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.name} (${item.qty}x)',
                            style: bodyStyle(
                              size: 13.5,
                              weight: FontWeight.w500,
                              color: AutoPasColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          formatRupiah(item.lineTotal),
                          style: headingStyle(size: 14, tabular: true),
                        ),
                      ],
                    ),
                  ),
                  const Hairline(),
                ],
                if (transaction.discount > 0) ...[
                  _kvRow('Diskon', '-${formatRupiah(transaction.discount)}'),
                  const Hairline(),
                ],
                if (transaction.paymentMethod == PaymentMethod.cash) ...[
                  _kvRow(
                    'Tunai Diterima',
                    formatRupiah(transaction.cashReceived),
                  ),
                  const Hairline(),
                  _kvRow('Kembalian', formatRupiah(transaction.changeAmount)),
                  const Hairline(),
                ],
                if (nextOil != null)
                  Container(
                    width: double.infinity,
                    color: AutoPasColors.tonal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jadwal Oli Berikutnya',
                          style: bodyStyle(
                            size: 12,
                            weight: FontWeight.w600,
                            color: AutoPasColors.warn,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          nextOil,
                          style: headingStyle(size: 17, tabular: true),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const Hairline(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  AutoPasButton.outline(
                    label: 'Salin Ringkasan Nota',
                    height: 46,
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: summaryText));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Ringkasan nota disalin.')),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  AutoPasButton.whatsapp(
                    label: 'Hubungi Bengkel via WA',
                    onPressed: () async {
                      final uri = buildWaUrl(
                        phone: customer?.phoneWa ?? '6281234567890',
                        message: summaryText,
                      );
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kvRow(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k,
                style: bodyStyle(size: 13, color: AutoPasColors.textMuted)),
            Text(v, style: headingStyle(size: 14, tabular: true)),
          ],
        ),
      );
}
