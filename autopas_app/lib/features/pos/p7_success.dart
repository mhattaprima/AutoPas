import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/wa.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'p7b_whatsapp_preview.dart';

class P7SuccessScreen extends ConsumerWidget {
  const P7SuccessScreen({super.key, required this.transaction});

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

    final message = buildReceiptWaMessage(
      customerName: customer?.name ?? 'Pelanggan',
      invoiceNo: transaction.invoiceNo,
      vehicleLabel: vehicle?.displayName ?? '-',
      plateNo: vehicle?.plateNo ?? '-',
      odometerKm: transaction.odometerKm,
      total: transaction.total,
      paymentLabel: payLabel,
      nextOilSummary: nextOil,
    );

    return Scaffold(
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const StatusDotLabel(
                    label: 'Transaksi Berhasil',
                    color: AutoPasColors.safe,
                    dotSize: 8,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatRupiah(transaction.total),
                    style: headingStyle(size: 48, tabular: true, height: 1.0),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${transaction.invoiceNo} · $payLabel · ${vehicle?.plateNo ?? '-'}',
                    style: bodyStyle(
                      size: 13,
                      color: AutoPasColors.textMuted,
                      tabular: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Hairline(anchor: true),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _row('Pelanggan', customer?.name ?? '-'),
                const Hairline(),
                _row('Odometer', formatKm(transaction.odometerKm)),
                const Hairline(),
                if (transaction.paymentMethod == PaymentMethod.cash) ...[
                  _row('Kembalian', formatRupiah(transaction.changeAmount),
                      valueColor: AutoPasColors.safe),
                  const Hairline(),
                ],
                if (nextOil != null)
                  Container(
                    width: double.infinity,
                    color: AutoPasColors.tonal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pengingat Oli Diperbarui',
                          style: bodyStyle(
                            size: 12,
                            weight: FontWeight.w600,
                            color: AutoPasColors.warn,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          nextOil,
                          style: headingStyle(size: 18, tabular: true),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const Hairline(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  AutoPasButton.whatsapp(
                    label: 'Kirim Nota via WhatsApp',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => P7bWhatsappPreviewScreen(
                            title: 'Kirim Nota WhatsApp',
                            customerName: customer?.name ?? 'Pelanggan',
                            phoneWa: customer?.phoneWa ?? '',
                            message: message,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: AutoPasButton.outline(
                          label: 'Salin Nota',
                          height: 46,
                          onPressed: () async {
                            await Clipboard.setData(
                                ClipboardData(text: message));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Nota disalin.')),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AutoPasButton.ink(
                          label: 'Selesai',
                          height: 46,
                          onPressed: () =>
                              Navigator.of(context).popUntil((r) => r.isFirst),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String k, String v, {Color? valueColor}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k,
                style: bodyStyle(size: 13, color: AutoPasColors.textMuted)),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                v,
                overflow: TextOverflow.ellipsis,
                style: headingStyle(
                  size: 14,
                  color: valueColor ?? AutoPasColors.ink,
                  tabular: true,
                ),
              ),
            ),
          ],
        ),
      );
}
