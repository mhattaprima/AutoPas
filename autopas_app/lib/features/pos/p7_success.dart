import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

    return Scaffold(
      body: Column(
        children: [
          DarkScreenHeader(
            topRow: StatusPill.safe('TRANSAKSI BERHASIL'),
            title: formatRupiah(transaction.total),
            subtitle:
                '${transaction.invoiceNo} · $payLabel · ${vehicle?.plateNo ?? '-'}',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('RINGKASAN PEMBAYARAN',
                          style: headingStyle(
                            size: 11,
                            weight: FontWeight.w700,
                            color: AutoPasColors.textSecondary,
                          )),
                      const SizedBox(height: 10),
                      _row('Pelanggan', customer?.name ?? '-'),
                      _row('Odometer', formatKm(transaction.odometerKm)),
                      _row('Metode', payLabel),
                      if (transaction.paymentMethod == PaymentMethod.cash)
                        _row('Kembalian',
                            formatRupiah(transaction.changeAmount)),
                      const SizedBox(height: 6),
                      StatusPill(
                        label: customer?.hasAppAccount == true
                            ? 'TERSINKRON KE AUTOPAS CUSTOMER'
                            : 'PELANGGAN TANPA APP (KIRIM WA)',
                        backgroundColor: customer?.hasAppAccount == true
                            ? AutoPasColors.safeBg
                            : AutoPasColors.warnBg,
                        foregroundColor: customer?.hasAppAccount == true
                            ? AutoPasColors.safeFg
                            : AutoPasColors.warnFg,
                      ),
                    ],
                  ),
                ),
                if (nextOil != null) ...[
                  const SizedBox(height: 12),
                  SectionCard(
                    color: AutoPasColors.warnBg,
                    borderColor: const Color(0xFFFDE68A),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PENGINGAT OLI DIPERBARUI',
                            style: headingStyle(
                              size: 11,
                              weight: FontWeight.w800,
                              color: AutoPasColors.warnFg,
                            )),
                        const SizedBox(height: 4),
                        Text(
                          nextOil,
                          style: headingStyle(
                            size: 15,
                            weight: FontWeight.w800,
                            color: AutoPasColors.warnFg,
                            tabular: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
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
                          messageBuilder: (includeInvite) =>
                              buildReceiptWaMessage(
                            customerName: customer?.name ?? 'Pelanggan',
                            invoiceNo: transaction.invoiceNo,
                            vehicleLabel: vehicle?.displayName ?? '-',
                            plateNo: vehicle?.plateNo ?? '-',
                            odometerKm: transaction.odometerKm,
                            total: transaction.total,
                            paymentLabel: payLabel,
                            nextOilSummary: nextOil,
                            includeAppInvite: includeInvite,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                AutoPasButton.carbon(
                  label: 'Selesai & Kembali ke Beranda',
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: bodyStyle(size: 12.5)),
            Text(
              v,
              style: headingStyle(
                size: 13,
                weight: FontWeight.w700,
                tabular: true,
              ),
            ),
          ],
        ),
      );
}
