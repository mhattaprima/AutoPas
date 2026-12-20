import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/oil_logic.dart';
import '../../data/providers.dart';
import 'p7_success.dart';

class P6PaymentScreen extends ConsumerStatefulWidget {
  const P6PaymentScreen({
    super.key,
    required this.customerId,
    required this.vehicleId,
    this.queueId,
    required this.odometerKm,
    this.oilPreset,
  });

  final String customerId;
  final String vehicleId;
  final String? queueId;
  final int odometerKm;
  final OilPreset? oilPreset;

  @override
  ConsumerState<P6PaymentScreen> createState() => _P6PaymentScreenState();
}

class _P6PaymentScreenState extends ConsumerState<P6PaymentScreen> {
  PaymentMethod _method = PaymentMethod.cash;
  final _discountCtrl = TextEditingController(text: '0');
  final _cashCtrl = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _discountCtrl.dispose();
    _cashCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(appStateProvider).value;
    final cart = ref.watch(cartProvider);
    final cashier = ref.watch(posCashierProvider);
    if (snap == null) return const SizedBox.shrink();

    final items = buildCartItems(cart, snap.catalog);
    final subtotal = items.fold<int>(0, (s, i) => s + i.lineTotal);
    final discount = parseIntDigits(_discountCtrl.text);
    final total = computeFinalTotal(subtotal: subtotal, discount: discount);
    final cashReceived = parseIntDigits(_cashCtrl.text);
    final change = _method == PaymentMethod.qris
        ? 0
        : computeCashChange(total: total, cashReceived: cashReceived);
    final canPay = items.isNotEmpty && !_saving && change != null;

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
                  'Langkah 3/3',
                  style: headingStyle(
                    size: 12,
                    weight: FontWeight.w700,
                    color: AutoPasColors.gold,
                  ),
                ),
              ],
            ),
            title: 'Pembayaran',
            subtitle: 'Pilih metode Tunai atau QRIS statis Teaching Factory.',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final it in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text('${it.name} (${it.qty}x)',
                                    style: bodyStyle(size: 13)),
                              ),
                              Text(
                                formatRupiah(it.lineTotal),
                                style: headingStyle(
                                  size: 13,
                                  weight: FontWeight.w700,
                                  tabular: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: 18),
                      AppInputField(
                        label: 'Diskon (Rp)',
                        controller: _discountCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text('Total Tagihan',
                              style: headingStyle(size: 15)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  formatRupiah(total),
                                  style: headingStyle(
                                    size: 22,
                                    weight: FontWeight.w800,
                                    color: AutoPasColors.crimson,
                                    tabular: true,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _methodBtn(PaymentMethod.cash, 'Tunai')),
                    const SizedBox(width: 8),
                    Expanded(child: _methodBtn(PaymentMethod.qris, 'QRIS')),
                  ],
                ),
                const SizedBox(height: 12),
                if (_method == PaymentMethod.cash)
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppInputField(
                          key: const Key('p6_cash_field'),
                          label: 'Uang Tunai Diterima (Rp)',
                          controller: _cashCtrl,
                          hint: '$total',
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() => _error = null),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _quickChip('Uang Pas', total),
                            _quickChip('Rp 300rb', 300000),
                            _quickChip('Rp 400rb', 400000),
                            _quickChip('Rp 500rb', 500000),
                          ],
                        ),
                        const Divider(height: 22),
                        Row(
                          children: [
                            Text('Kembalian', style: bodyStyle(size: 13)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    change == null
                                        ? 'Kurang ${formatRupiah(total - cashReceived)}'
                                        : formatRupiah(change),
                                    style: headingStyle(
                                      size: 17,
                                      weight: FontWeight.w800,
                                      color: change == null
                                          ? AutoPasColors.dangerFg
                                          : AutoPasColors.safeFg,
                                      tabular: true,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                else
                  SectionCard(
                    child: Column(
                      children: [
                        Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            color: AutoPasColors.canvas,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AutoPasColors.borderStrong),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.qr_code_2_rounded,
                              size: 112, color: AutoPasColors.carbon),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'QRIS Statis · SMKN Pasirian TeFa',
                          style: headingStyle(size: 14),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Pastikan pelanggan sudah scan & konfirmasi nominal ${formatRupiah(total)}.',
                          textAlign: TextAlign.center,
                          style: bodyStyle(size: 12),
                        ),
                      ],
                    ),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: bodyStyle(
                      size: 12,
                      weight: FontWeight.w600,
                      color: AutoPasColors.dangerFg,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                AutoPasButton.primary(
                  label: _saving
                      ? 'Menyimpan Transaksi...'
                      : 'Selesaikan Pembayaran',
                  onPressed: !canPay
                      ? null
                      : () async {
                          setState(() {
                            _saving = true;
                            _error = null;
                          });
                          try {
                            final tx = await ref
                                .read(appStateProvider.notifier)
                                .completeTransaction(
                                  customerId: widget.customerId,
                                  vehicleId: widget.vehicleId,
                                  queueId: widget.queueId,
                                  odometerKm: widget.odometerKm,
                                  items: items,
                                  discount: discount,
                                  paymentMethod: _method,
                                  cashReceived: _method == PaymentMethod.cash
                                      ? cashReceived
                                      : total,
                                  cashierName: cashier,
                                  oilPreset: widget.oilPreset,
                                );
                            ref.read(cartProvider.notifier).clear();
                            if (!context.mounted) return;
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    P7SuccessScreen(transaction: tx),
                              ),
                            );
                          } catch (e) {
                            setState(() => _error = e.toString());
                          } finally {
                            if (mounted) setState(() => _saving = false);
                          }
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _methodBtn(PaymentMethod method, String label) {
    final active = _method == method;
    return InkWell(
      onTap: () => setState(() => _method = method),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: active ? AutoPasColors.carbon : AutoPasColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AutoPasColors.carbon : AutoPasColors.borderStrong,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: headingStyle(
            size: 13.5,
            weight: FontWeight.w700,
            color: active ? Colors.white : AutoPasColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _quickChip(String label, int amount) => ActionChip(
        label: Text(
          label,
          style: headingStyle(
            size: 12,
            weight: FontWeight.w700,
            tabular: true,
          ),
        ),
        onPressed: () {
          setState(() {
            _cashCtrl.text = amount.toString();
            _error = null;
          });
        },
      );
}
