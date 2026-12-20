import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/oil_logic.dart';
import '../../data/providers.dart';
import 'p6_payment.dart';

class P5VehicleOilPresetScreen extends ConsumerStatefulWidget {
  const P5VehicleOilPresetScreen({super.key, this.queueItem});

  final QueueItem? queueItem;

  @override
  ConsumerState<P5VehicleOilPresetScreen> createState() =>
      _P5VehicleOilPresetScreenState();
}

class _P5VehicleOilPresetScreenState
    extends ConsumerState<P5VehicleOilPresetScreen> {
  String? _selectedVehicleId;
  final _odoCtrl = TextEditingController();
  OilPreset _preset = OilPreset.semiSynthetic;
  String? _error;
  bool _initialized = false;

  @override
  void dispose() {
    _odoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(appStateProvider).value;
    final cart = ref.watch(cartProvider);
    if (snap == null) return const SizedBox.shrink();

    final items = buildCartItems(cart, snap.catalog);
    final hasOil = items.any((i) => i.type == CatalogItemType.oil);

    if (!_initialized && snap.vehicles.isNotEmpty) {
      final initialVeh = widget.queueItem != null
          ? snap.vehicleById(widget.queueItem!.vehicleId)
          : snap.vehicles.first;
      if (initialVeh != null) {
        _selectedVehicleId = initialVeh.id;
        _odoCtrl.text = initialVeh.lastOdometerKm.toString();
      }
      final oilItem =
          items.where((i) => i.type == CatalogItemType.oil).toList();
      if (oilItem.isNotEmpty) {
        final catalogOil = snap.catalog
            .firstWhere((c) => c.id == oilItem.first.catalogItemId);
        if (catalogOil.defaultOilPreset != null) {
          _preset = catalogOil.defaultOilPreset!;
        }
      }
      _initialized = true;
    }

    final vehicle = _selectedVehicleId == null
        ? null
        : snap.vehicleById(_selectedVehicleId!);
    final parsedOdo = parseIntDigits(_odoCtrl.text);
    final nextKm = parsedOdo + _preset.intervalKm;
    final nextDate = addMonthsClamped(dateOnly(DateTime.now()), _preset.intervalMonths);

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
                  'Langkah 2/3',
                  style: headingStyle(
                    size: 12,
                    weight: FontWeight.w700,
                    color: AutoPasColors.gold,
                  ),
                ),
              ],
            ),
            title: 'Kendaraan & Interval Oli',
            subtitle: 'Pastikan odometer benar sebelum lanjut ke pembayaran.',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PILIH KENDARAAN',
                          style: headingStyle(
                            size: 11,
                            weight: FontWeight.w700,
                            color: AutoPasColors.textSecondary,
                          )),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedVehicleId,
                        isExpanded: true,
                        items: [
                          for (final v in snap.vehicles)
                            DropdownMenuItem(
                              value: v.id,
                              child: Text(
                                '${v.plateNo} · ${v.displayName}',
                                overflow: TextOverflow.ellipsis,
                                style: headingStyle(
                                    size: 13.5, weight: FontWeight.w700),
                              ),
                            ),
                        ],
                        onChanged: (id) {
                          if (id == null) return;
                          final v = snap.vehicleById(id);
                          setState(() {
                            _selectedVehicleId = id;
                            if (v != null) {
                              _odoCtrl.text = v.lastOdometerKm.toString();
                            }
                            _error = null;
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      AppInputField(
                        key: const Key('p5_odo_field'),
                        label: 'Odometer Saat Servis (km)',
                        controller: _odoCtrl,
                        keyboardType: TextInputType.number,
                        errorText: _error,
                        onChanged: (_) => setState(() => _error = null),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (hasOil)
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PRESET PENGINGAT OLI',
                            style: headingStyle(
                              size: 11,
                              weight: FontWeight.w700,
                              color: AutoPasColors.textSecondary,
                            )),
                        const SizedBox(height: 10),
                        for (final p in OilPreset.values)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: InkWell(
                              onTap: () => setState(() => _preset = p),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _preset == p
                                        ? AutoPasColors.crimson
                                        : AutoPasColors.border,
                                    width: _preset == p ? 1.5 : 1,
                                  ),
                                  color: _preset == p
                                      ? AutoPasColors.crimsonSoft
                                          .withValues(alpha: 0.35)
                                      : AutoPasColors.surface,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _preset == p
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_off,
                                      color: _preset == p
                                          ? AutoPasColors.crimson
                                          : AutoPasColors.textMuted,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(p.label,
                                              style: headingStyle(size: 13.5)),
                                          Text(p.shortLabel,
                                              style: bodyStyle(size: 12)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AutoPasColors.carbon,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PRATINJAU JADWAL OLI BERIKUTNYA',
                                style: headingStyle(
                                  size: 10.5,
                                  weight: FontWeight.w700,
                                  color: AutoPasColors.onDarkMuted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${formatKm(nextKm)} · ${formatDateId(nextDate)}',
                                style: headingStyle(
                                  size: 16,
                                  weight: FontWeight.w800,
                                  color: Colors.white,
                                  tabular: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  SectionCard(
                    color: AutoPasColors.infoBg,
                    borderColor: const Color(0xFFBAE6FD),
                    child: Text(
                      'Transaksi non-oli: pengingat oli kendaraan tidak diubah, tetapi odometer & riwayat servis tetap diperbarui.',
                      style: bodyStyle(
                        size: 12.5,
                        color: AutoPasColors.infoFg,
                        height: 1.35,
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                AutoPasButton.primary(
                  label: 'Lanjut Pembayaran →',
                  onPressed: vehicle == null
                      ? null
                      : () {
                          final odo = parseIntDigits(_odoCtrl.text);
                          final err = validateOdometerInput(
                            inputKm: odo,
                            lastOdometerKm: vehicle.lastOdometerKm,
                          );
                          if (err != null) {
                            setState(() => _error = err);
                            return;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => P6PaymentScreen(
                                customerId: vehicle.customerId,
                                vehicleId: vehicle.id,
                                queueId: widget.queueItem?.id,
                                odometerKm: odo,
                                oilPreset: hasOil ? _preset : null,
                              ),
                            ),
                          );
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
