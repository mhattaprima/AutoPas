import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
          V2TopBar(
            showBack: true,
            title: Text('Pembayaran', style: headingStyle(size: 20)),
            trailing: Text(
              '3 / 3',
              style: headingStyle(
                size: 14,
                weight: FontWeight.w600,
                color: AutoPasColors.textMuted,
                tabular: true,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Tagihan · ${items.fold<int>(0, (s, i) => s + i.qty)} item',
                        style: bodyStyle(
                          size: 12.5,
                          weight: FontWeight.w500,
                          color: AutoPasColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatRupiah(total),
                          style: headingStyle(
                            size: 44,
                            tabular: true,
                            height: 1.05,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      AppInputField(
                        label: 'Diskon (Rp)',
                        controller: _discountCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  ),
                ),
                const Hairline(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                  child: Row(
                    children: [
                      Expanded(child: _methodBtn(PaymentMethod.cash, 'Tunai')),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _methodBtn(PaymentMethod.qris, 'QRIS Statis')),
                    ],
                  ),
                ),
                if (_method == PaymentMethod.cash)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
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
                        const SizedBox(height: 16),
                        const Hairline(),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Text(
                              'Kembalian',
                              style: bodyStyle(
                                size: 13.5,
                                weight: FontWeight.w500,
                                color: AutoPasColors.textMuted,
                              ),
                            ),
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
                                      size: 24,
                                      color: change == null
                                          ? AutoPasColors.crimson
                                          : AutoPasColors.safe,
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: Column(
                      children: [
                        Container(
                          width: 156,
                          height: 156,
                          decoration: BoxDecoration(
                            color: AutoPasColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AutoPasColors.hairline),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.qr_code_2_rounded,
                              size: 118, color: AutoPasColors.ink),
                        ),
                        const SizedBox(height: 10),
                        Text('QRIS Statis · SMKN Pasirian TeFa',
                            style: headingStyle(size: 15)),
                        const SizedBox(height: 2),
                        Text(
                          'Pastikan pelanggan sudah scan & konfirmasi ${formatRupiah(total)}.',
                          textAlign: TextAlign.center,
                          style: bodyStyle(
                            size: 12.5,
                            color: AutoPasColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      _error!,
                      style: bodyStyle(
                        size: 12.5,
                        weight: FontWeight.w600,
                        color: AutoPasColors.crimson,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Hairline(anchor: true),
          Container(
            color: AutoPasColors.surface,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: SafeArea(
              top: false,
              child: AutoPasButton.primary(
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
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: active ? AutoPasColors.ink : AutoPasColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? AutoPasColors.ink : AutoPasColors.hairline,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: bodyStyle(
            size: 13.5,
            weight: FontWeight.w600,
            color: active ? Colors.white : AutoPasColors.ink,
          ),
        ),
      ),
    );
  }

  Widget _quickChip(String label, int amount) {
    final active = parseIntDigits(_cashCtrl.text) == amount;
    return InkWell(
      onTap: () => setState(() {
        _cashCtrl.text = amount.toString();
        _error = null;
      }),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: active ? AutoPasColors.ink : AutoPasColors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: active ? AutoPasColors.ink : AutoPasColors.hairline,
          ),
        ),
        child: Text(
          label,
          style: bodyStyle(
            size: 12,
            weight: FontWeight.w600,
            color: active ? Colors.white : AutoPasColors.ink,
            tabular: true,
          ),
        ),
      ),
    );
  }
}
