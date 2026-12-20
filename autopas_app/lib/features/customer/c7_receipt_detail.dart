import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
          DarkScreenHeader(
            topRow: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: AutoPasColors.onDark),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 10),
                Text(
                  transaction.invoiceNo,
                  style: headingStyle(
                    size: 13,
                    weight: FontWeight.w700,
                    color: AutoPasColors.onDarkMuted,
                    tabular: true,
                  ),
                ),
              ],
            ),
            title: 'Nota Digital',
            subtitle: formatDateTimeId(transaction.paidAt),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (vehicle != null) PlateBadge(vehicle.plateNo),
                          const Spacer(),
                          StatusPill.safe('LUNAS · $payLabel'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(vehicle?.displayName ?? '-',
                          style: headingStyle(size: 16)),
                      Text(
                        '${customer?.name ?? '-'} · Odometer ${formatKm(transaction.odometerKm)}',
                        style: bodyStyle(size: 12.5, tabular: true),
                      ),
                      const Divider(height: 24),
                      for (final item in transaction.items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.name} (${item.qty}x)',
                                  style: bodyStyle(
                                    size: 13,
                                    color: AutoPasColors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                formatRupiah(item.lineTotal),
                                style: headingStyle(
                                  size: 13,
                                  weight: FontWeight.w700,
                                  tabular: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: 20),
                      if (transaction.discount > 0) ...[
                        _kv('Diskon', '-${formatRupiah(transaction.discount)}'),
                        const SizedBox(height: 4),
                      ],
                      _kv(
                        'Total Bayar',
                        formatRupiah(transaction.total),
                        bold: true,
                      ),
                      if (transaction.paymentMethod == PaymentMethod.cash) ...[
                        const SizedBox(height: 4),
                        _kv('Tunai Diterima',
                            formatRupiah(transaction.cashReceived)),
                        const SizedBox(height: 4),
                        _kv('Kembalian',
                            formatRupiah(transaction.changeAmount)),
                      ],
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
                        Text(
                          'JADWAL GANTI OLI BERIKUTNYA',
                          style: headingStyle(
                            size: 11,
                            weight: FontWeight.w800,
                            color: AutoPasColors.warnFg,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          nextOil,
                          style: headingStyle(
                            size: 14,
                            weight: FontWeight.w700,
                            color: AutoPasColors.warnFg,
                            tabular: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                AutoPasButton.outline(
                  label: 'Salin Ringkasan Nota',
                  icon: Icons.copy_rounded,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: summaryText));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Ringkasan nota disalin.')),
                      );
                    }
                  },
                ),
                const SizedBox(height: 8),
                AutoPasButton.whatsapp(
                  label: 'Kirim / Tanya Bengkel via WA',
                  onPressed: () async {
                    final uri = buildWaUrl(
                      phone: customer?.phoneWa ?? '6281234567890',
                      message: summaryText,
                    );
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v, {bool bold = false}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            k,
            style: bodyStyle(
              size: bold ? 14 : 12.5,
              weight: bold ? FontWeight.w700 : FontWeight.w400,
              color: bold
                  ? AutoPasColors.textPrimary
                  : AutoPasColors.textSecondary,
            ),
          ),
          Text(
            v,
            style: headingStyle(
              size: bold ? 16 : 13,
              weight: bold ? FontWeight.w800 : FontWeight.w600,
              tabular: true,
            ),
          ),
        ],
      );
}
