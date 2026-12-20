import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/oil_logic.dart';
import '../../data/providers.dart';
import 'p7_success.dart';

/// Step 2/2 — Cek odometer, preset oli (jika beli oli), lalu bayar Tunai/QRIS.
class P5PaymentScreen extends ConsumerStatefulWidget {
  const P5PaymentScreen({
    super.key,
    required this.customerId,
    required this.vehicleId,
    this.queueId,
  });

  final String customerId;
  final String vehicleId;
  final String? queueId;

  @override
  ConsumerState<P5PaymentScreen> createState() => _P5PaymentScreenState();
}

class _P5PaymentScreenState extends ConsumerState<P5PaymentScreen> {
  final _odoCtrl = TextEditingController();
  final _discountCtrl = TextEditingController(text: '0');
  final _cashCtrl = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;
  OilPreset _preset = OilPreset.semiSynthetic;
  bool _showDiscount = false;
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _odoCtrl.dispose();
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

    final vehicle = snap.vehicleById(widget.vehicleId);
    final customer = snap.customerById(widget.customerId);
    if (vehicle == null) return const SizedBox.shrink();

    final items = buildCartItems(cart, snap.catalog);
    final hasOil = items.any((i) => i.type == CatalogItemType.oil);

    if (!_initialized) {
      _odoCtrl.text = vehicle.lastOdometerKm.toString();
      final oilItem =
          items.where((i) => i.type == CatalogItemType.oil).toList();
      if (oilItem.isNotEmpty) {
        final catOil = snap.catalog
            .firstWhere((c) => c.id == oilItem.first.catalogItemId);
        if (catOil.defaultOilPreset != null) {
          _preset = catOil.defaultOilPreset!;
        }
      }
      _initialized = true;
    }

    final parsedOdo = parseIntDigits(_odoCtrl.text);
    final nextKm = parsedOdo + _preset.intervalKm;
    final nextDate =
        addMonthsClamped(dateOnly(DateTime.now()), _preset.intervalMonths);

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
              '2 / 2',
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
                Container(
                  color: AutoPasColors.tonal,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          PlateBadge(vehicle.plateNo),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${customer?.name ?? '-'} · ${vehicle.model}',
                              overflow: TextOverflow.ellipsis,
                              style: bodyStyle(
                                size: 13.5,
                                weight: FontWeight.w600,
                                color: AutoPasColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      AppInputField(
                        key: const Key('p5_odo_field'),
                        label: 'Odometer Saat Servis (km)',
                        controller: _odoCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() => _error = null),
                      ),
                      if (hasOil) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (final p in OilPreset.values) ...[
                              Expanded(
                                child: InkWell(
                                  onTap: () => setState(() => _preset = p),
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _preset == p
                                          ? AutoPasColors.ink
                                          : AutoPasColors.surface,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: _preset == p
                                            ? AutoPasColors.ink
                                            : AutoPasColors.hairline,
                                      ),
                                    ),
                                    child: Text(
                                      p.shortLabel,
                                      textAlign: TextAlign.center,
                                      style: bodyStyle(
                                        size: 12,
                                        weight: FontWeight.w600,
                                        color: _preset == p
                                            ? Colors.white
                                            : AutoPasColors.ink,
                                        tabular: true,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (p == OilPreset.semiSynthetic)
                                const SizedBox(width: 8),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Oli berikutnya: ${formatKm(nextKm)} · ${formatDateId(nextDate)}',
                          style: bodyStyle(
                            size: 12,
                            weight: FontWeight.w600,
                            color: AutoPasColors.warn,
                            tabular: true,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Hairline(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Total Tagihan (${items.fold<int>(0, (s, i) => s + i.qty)} item)',
                              overflow: TextOverflow.ellipsis,
                              style: bodyStyle(
                                size: 12.5,
                                weight: FontWeight.w500,
                                color: AutoPasColors.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () =>
                                setState(() => _showDiscount = !_showDiscount),
                            child: Text(
                              _showDiscount
                                  ? 'Tutup diskon'
                                  : (discount > 0
                                      ? 'Diskon -${formatRupiah(discount)}'
                                      : '+ Diskon'),
                              style: bodyStyle(
                                size: 12.5,
                                weight: FontWeight.w600,
                                color: AutoPasColors.crimson,
                                tabular: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatRupiah(total),
                          style: headingStyle(size: 42, tabular: true),
                        ),
                      ),
                      if (_showDiscount) ...[
                        const SizedBox(height: 10),
                        AppInputField(
                          label: 'Diskon (Rp)',
                          controller: _discountCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                        ),
                      ],
                    ],
                  ),
                ),
                const Hairline(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                  child: Row(
                    children: [
                      Expanded(child: _methodBtn(PaymentMethod.cash, 'Tunai')),
                      const SizedBox(width: 8),
                      Expanded(child: _methodBtn(PaymentMethod.qris, 'QRIS')),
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
                        const SizedBox(height: 12),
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
                          width: 148,
                          height: 148,
                          decoration: BoxDecoration(
                            color: AutoPasColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AutoPasColors.hairline),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.qr_code_2_rounded,
                              size: 112, color: AutoPasColors.ink),
                        ),
                        const SizedBox(height: 10),
                        Text('QRIS Statis · SMKN Pasirian',
                            style: headingStyle(size: 15)),
                        Text(
                          'Pastikan pelanggan sudah bayar ${formatRupiah(total)}.',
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
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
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
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: SafeArea(
              top: false,
              child: AutoPasButton.primary(
                label: _saving ? 'Menyimpan...' : 'Selesaikan Pembayaran',
                onPressed: !canPay
                    ? null
                    : () async {
                        final odo = parseIntDigits(_odoCtrl.text);
                        final odoErr = validateOdometerInput(
                          inputKm: odo,
                          lastOdometerKm: vehicle.lastOdometerKm,
                        );
                        if (odoErr != null) {
                          setState(() => _error = odoErr);
                          return;
                        }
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
                                odometerKm: odo,
                                items: items,
                                discount: discount,
                                paymentMethod: _method,
                                cashReceived: _method == PaymentMethod.cash
                                    ? cashReceived
                                    : total,
                                cashierName: cashier,
                                oilPreset: hasOil ? _preset : null,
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
