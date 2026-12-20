import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/oil_logic.dart';
import '../../data/providers.dart';

class C4GarageScreen extends ConsumerWidget {
  const C4GarageScreen({
    super.key,
    required this.onSelectVehicle,
    required this.onOpenOilDetail,
  });

  final ValueChanged<Vehicle> onSelectVehicle;
  final ValueChanged<Vehicle> onOpenOilDetail;

  Future<void> _showAddVehicle(
    BuildContext context,
    WidgetRef ref,
    String customerId,
  ) async {
    final plate = TextEditingController();
    final brand = TextEditingController();
    final model = TextEditingController();
    final odo = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AutoPasColors.ground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tambah Kendaraan', style: headingStyle(size: 20)),
              const SizedBox(height: 14),
              AppInputField(
                label: 'Nomor Polisi',
                controller: plate,
                hint: 'N 1234 XY',
              ),
              const SizedBox(height: 12),
              AppInputField(
                label: 'Merk',
                controller: brand,
                hint: 'Toyota',
              ),
              const SizedBox(height: 12),
              AppInputField(
                label: 'Tipe / Model',
                controller: model,
                hint: 'Avanza 1.5 G',
              ),
              const SizedBox(height: 12),
              AppInputField(
                label: 'Odometer Saat Ini (km)',
                controller: odo,
                hint: '45000',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 18),
              AutoPasButton.primary(
                label: 'Simpan Mobil',
                onPressed: () async {
                  if (plate.text.trim().isEmpty || brand.text.trim().isEmpty) {
                    return;
                  }
                  final v =
                      await ref.read(appStateProvider.notifier).addVehicle(
                            customerId: customerId,
                            plateNo: plate.text,
                            brand: brand.text,
                            model: model.text,
                            year: DateTime.now().year,
                            odometerKm: parseIntDigits(odo.text),
                          );
                  ref.read(activeVehicleIdProvider.notifier).set(v.id);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(appStateProvider).value;
    final customer = ref.watch(activeCustomerProvider);
    if (snap == null || customer == null) return const SizedBox.shrink();

    final vehicles = snap.vehiclesForCustomer(customer.id);
    final activeId = ref.watch(activeVehicleIdProvider);

    return Column(
      children: [
        V2TopBar(
          title: Text('Garasi Saya', style: headingStyle(size: 22)),
          trailing: AutoPasButton.primary(
            label: '+ Mobil',
            expand: false,
            height: 36,
            onPressed: () => _showAddVehicle(context, ref, customer.id),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              for (final v in vehicles) ...[
                Builder(builder: (_) {
                  final rem = snap.reminderForVehicle(v.id);
                  final eval = rem == null
                      ? null
                      : evaluateOilReminder(
                          reminder: rem,
                          currentOdometerKm: v.lastOdometerKm,
                          today: DateTime.now(),
                        );
                  final selected = v.id == activeId;
                  return Container(
                    color: selected
                        ? AutoPasColors.tonal
                        : AutoPasColors.ground,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              v.plateNo,
                              style: headingStyle(size: 19, tabular: true),
                            ),
                            const Spacer(),
                            if (eval != null)
                              StatusDotLabel.fromOilStatus(
                                eval.status,
                                eval.remainingKm <= 0
                                    ? 'Lewat ${formatKm(eval.remainingKm.abs())}'
                                    : '${eval.label[0]}${eval.label.substring(1).toLowerCase()} · ${formatKm(eval.remainingKm)}',
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${v.displayName} · ${v.year}',
                          style: bodyStyle(
                            size: 14,
                            weight: FontWeight.w600,
                            color: AutoPasColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Odometer ${formatKm(v.lastOdometerKm)}${rem == null ? '' : ' · ${rem.oilName}'}',
                          style: bodyStyle(
                            size: 12,
                            color: AutoPasColors.textMuted,
                            tabular: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: AutoPasButton.outline(
                                label: selected
                                    ? 'Aktif di Beranda'
                                    : 'Pilih Mobil',
                                height: 38,
                                onPressed: () => onSelectVehicle(v),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: selected
                                  ? AutoPasButton.primary(
                                      label: 'Detail Oli →',
                                      height: 38,
                                      onPressed: () => onOpenOilDetail(v),
                                    )
                                  : AutoPasButton.outline(
                                      label: 'Detail Oli →',
                                      height: 38,
                                      onPressed: () => onOpenOilDetail(v),
                                    ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
                const Hairline(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
