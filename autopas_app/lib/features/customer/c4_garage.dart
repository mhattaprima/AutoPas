import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      backgroundColor: AutoPasColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tambah Kendaraan', style: headingStyle(size: 18)),
              const SizedBox(height: 12),
              AppInputField(
                label: 'Nomor Polisi',
                controller: plate,
                hint: 'N 1234 XY',
              ),
              const SizedBox(height: 10),
              AppInputField(
                label: 'Merk',
                controller: brand,
                hint: 'Toyota',
              ),
              const SizedBox(height: 10),
              AppInputField(
                label: 'Tipe / Model',
                controller: model,
                hint: 'Avanza 1.5 G',
              ),
              const SizedBox(height: 10),
              AppInputField(
                label: 'Odometer Saat Ini (km)',
                controller: odo,
                hint: '45000',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              AutoPasButton.primary(
                label: 'Simpan Mobil',
                onPressed: () async {
                  if (plate.text.trim().isEmpty || brand.text.trim().isEmpty) {
                    return;
                  }
                  final v = await ref.read(appStateProvider.notifier).addVehicle(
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
        DarkScreenHeader(
          title: 'Garasi Saya',
          subtitle: '${vehicles.length} kendaraan terhubung ke nomor WA ini.',
          topRow: const AutoPasWordmark(onDark: true, size: 19),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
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
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SectionCard(
                      borderColor: selected
                          ? AutoPasColors.crimson
                          : AutoPasColors.border,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              PlateBadge(v.plateNo),
                              const Spacer(),
                              if (eval != null)
                                StatusPill.fromOilStatus(
                                    eval.status, eval.label),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(v.displayName, style: headingStyle(size: 16)),
                          const SizedBox(height: 2),
                          Text(
                            'Tahun ${v.year} · Odometer ${formatKm(v.lastOdometerKm)}',
                            style: bodyStyle(size: 12.5, tabular: true),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: AutoPasButton.outline(
                                  label: selected ? 'Aktif' : 'Pilih Mobil',
                                  onPressed: () => onSelectVehicle(v),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: AutoPasButton.carbon(
                                  label: 'Pengingat Oli',
                                  onPressed: () => onOpenOilDetail(v),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
              AutoPasButton.primary(
                label: 'Tambah Kendaraan',
                icon: Icons.add_rounded,
                onPressed: () => _showAddVehicle(context, ref, customer.id),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
