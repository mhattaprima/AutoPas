import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    final nextDate =
        addMonthsClamped(dateOnly(DateTime.now()), _preset.intervalMonths);

    return Scaffold(
      body: Column(
        children: [
          V2TopBar(
            showBack: true,
            title: Text('Mobil & Interval Oli', style: headingStyle(size: 20)),
            trailing: Text(
              '2 / 3',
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
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kendaraan',
                        style: bodyStyle(
                          size: 12.5,
                          weight: FontWeight.w600,
                          color: AutoPasColors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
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
                                style: headingStyle(size: 15, tabular: true),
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
                      const SizedBox(height: 16),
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
                const Hairline(),
                if (hasOil)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Preset Pengingat Oli',
                            style: headingStyle(size: 16)),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: AutoPasColors.hairline),
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < OilPreset.values.length; i++) ...[
                                if (i > 0) const Hairline(),
                                Builder(builder: (_) {
                                  final p = OilPreset.values[i];
                                  final active = _preset == p;
                                  return InkWell(
                                    onTap: () => setState(() => _preset = p),
                                    child: Container(
                                      color: active
                                          ? AutoPasColors.tonal
                                          : AutoPasColors.ground,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            active
                                                ? Icons.radio_button_checked
                                                : Icons.radio_button_off,
                                            color: active
                                                ? AutoPasColors.crimson
                                                : AutoPasColors.textMuted,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  p.label,
                                                  style: bodyStyle(
                                                    size: 13.5,
                                                    weight: FontWeight.w600,
                                                    color: AutoPasColors.ink,
                                                  ),
                                                ),
                                                Text(
                                                  p.shortLabel,
                                                  style: bodyStyle(
                                                    size: 12,
                                                    color: AutoPasColors
                                                        .textMuted,
                                                    tabular: true,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          color: AutoPasColors.tonal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Jadwal ganti oli berikutnya',
                                style: bodyStyle(
                                  size: 12,
                                  weight: FontWeight.w500,
                                  color: AutoPasColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${formatKm(nextKm)} · ${formatDateId(nextDate)}',
                                style: headingStyle(size: 20, tabular: true),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    color: AutoPasColors.tonal,
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Transaksi non-oli: pengingat oli kendaraan tidak diubah, tetapi odometer & riwayat servis tetap diperbarui.',
                      style: bodyStyle(size: 13, height: 1.4),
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
            ),
          ),
        ],
      ),
    );
  }
}
