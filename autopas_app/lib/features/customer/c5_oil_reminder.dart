import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/oil_logic.dart';
import '../../data/providers.dart';

class C5OilReminderScreen extends ConsumerStatefulWidget {
  const C5OilReminderScreen({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  ConsumerState<C5OilReminderScreen> createState() =>
      _C5OilReminderScreenState();
}

class _C5OilReminderScreenState extends ConsumerState<C5OilReminderScreen> {
  final _odoCtrl = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _odoCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveOdometer(Vehicle vehicle) async {
    final inputKm = parseIntDigits(_odoCtrl.text);
    final err = validateOdometerInput(
      inputKm: inputKm,
      lastOdometerKm: vehicle.lastOdometerKm,
    );
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(appStateProvider.notifier)
          .updateOdometer(vehicleId: vehicle.id, odometerKm: inputKm);
      _odoCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Odometer diperbarui ke ${formatKm(inputKm)}.'),
          ),
        );
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(appStateProvider).value;
    final vehicle = snap?.vehicleById(widget.vehicleId);
    final reminder = snap?.reminderForVehicle(widget.vehicleId);
    if (snap == null || vehicle == null) {
      return const Scaffold(body: Center(child: Text('Mobil tidak ditemukan')));
    }

    final eval = reminder == null
        ? null
        : evaluateOilReminder(
            reminder: reminder,
            currentOdometerKm: vehicle.lastOdometerKm,
            today: DateTime.now(),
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
                PlateBadge(vehicle.plateNo, onDark: true),
                const Spacer(),
                if (eval != null)
                  StatusPill.fromOilStatus(eval.status, eval.label),
              ],
            ),
            title: 'Pengingat Ganti Oli',
            subtitle: vehicle.displayName,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (reminder != null && eval != null) ...[
                  if (eval.status == OilStatus.overdue) ...[
                    UrgentAlertCard(
                      title: 'Segera ganti oli kendaraan Anda',
                      subtitle: eval.remainingKm <= 0
                          ? 'Melewati batas ${formatKm(eval.remainingKm.abs())}.'
                          : 'Melewati batas ${eval.remainingDays.abs()} hari.',
                    ),
                    const SizedBox(height: 12),
                  ],
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reminder.oilName,
                          style: headingStyle(size: 16),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${reminder.preset.label} (${reminder.preset.shortLabel})',
                          style: bodyStyle(size: 12.5),
                        ),
                        const SizedBox(height: 12),
                        OilProgressGauge(
                          distanceProgress: eval.distanceProgress,
                          timeProgress: eval.timeProgress,
                          status: eval.status,
                          distanceLabel:
                              '${formatKm(vehicle.lastOdometerKm)} / ${formatKm(reminder.targetKm)}',
                          timeLabel: formatDateId(reminder.targetDate),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Sisa jarak', style: bodyStyle(size: 12.5)),
                            Text(
                              eval.remainingKm <= 0
                                  ? 'Lewat ${formatKm(eval.remainingKm.abs())}'
                                  : formatKm(eval.remainingKm),
                              style: headingStyle(
                                size: 13.5,
                                weight: FontWeight.w800,
                                color: eval.status == OilStatus.overdue
                                    ? AutoPasColors.dangerFg
                                    : AutoPasColors.textPrimary,
                                tabular: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Sisa waktu', style: bodyStyle(size: 12.5)),
                            Text(
                              eval.remainingDays <= 0
                                  ? 'Lewat ${eval.remainingDays.abs()} hari'
                                  : '${eval.remainingDays} hari lagi',
                              style: headingStyle(
                                size: 13.5,
                                weight: FontWeight.w800,
                                color: eval.status == OilStatus.overdue
                                    ? AutoPasColors.dangerFg
                                    : AutoPasColors.textPrimary,
                                tabular: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Update Odometer Manual',
                          style: headingStyle(size: 15)),
                      const SizedBox(height: 4),
                      Text(
                        'Catatan terakhir: ${formatKm(vehicle.lastOdometerKm)}. Angka baru tidak boleh lebih kecil.',
                        style: bodyStyle(size: 12, tabular: true),
                      ),
                      const SizedBox(height: 12),
                      AppInputField(
                        key: const Key('c5_odo_field'),
                        label: 'Odometer Terbaru (km)',
                        controller: _odoCtrl,
                        hint: '${vehicle.lastOdometerKm + 500}',
                        keyboardType: TextInputType.number,
                        errorText: _error,
                      ),
                      const SizedBox(height: 12),
                      AutoPasButton.primary(
                        label: _saving ? 'Menyimpan...' : 'Simpan Odometer',
                        onPressed: _saving ? null : () => _saveOdometer(vehicle),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
