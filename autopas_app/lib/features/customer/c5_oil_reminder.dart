import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
          V2TopBar(
            showBack: true,
            title: Text('Pengingat Ganti Oli', style: headingStyle(size: 20)),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                if (reminder != null && eval != null) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              vehicle.plateNo,
                              style: headingStyle(size: 17, tabular: true),
                            ),
                            const Spacer(),
                            StatusDotLabel.fromOilStatus(
                              eval.status,
                              eval.label,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${reminder.oilName} · ${reminder.preset.label}',
                          style: bodyStyle(size: 13),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          eval.remainingKm <= 0
                              ? 'Lewat ${formatKm(eval.remainingKm.abs())}'
                              : '${formatKm(eval.remainingKm)} tersisa',
                          style: headingStyle(
                            size: 38,
                            color: eval.status == OilStatus.overdue
                                ? AutoPasColors.crimson
                                : AutoPasColors.ink,
                            tabular: true,
                          ),
                        ),
                        const SizedBox(height: 16),
                        OilMeterTrack(
                          label: 'Target jarak',
                          value: formatKm(reminder.targetKm),
                          progress: eval.distanceProgress,
                          status: eval.remainingKm <= 0
                              ? OilStatus.overdue
                              : eval.remainingKm <= 1000
                                  ? OilStatus.warn
                                  : OilStatus.safe,
                        ),
                        const SizedBox(height: 12),
                        OilMeterTrack(
                          label: 'Target waktu',
                          value:
                              '${formatDateId(reminder.targetDate)} (${eval.remainingDays <= 0 ? 'lewat ${eval.remainingDays.abs()} hr' : '${eval.remainingDays} hr'})',
                          progress: eval.timeProgress,
                          status: eval.remainingDays <= 0
                              ? OilStatus.overdue
                              : eval.remainingDays <= 30
                                  ? OilStatus.warn
                                  : OilStatus.safe,
                        ),
                      ],
                    ),
                  ),
                  const Hairline(),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Update Odometer Manual',
                          style: headingStyle(size: 18)),
                      const SizedBox(height: 4),
                      Text(
                        'Catatan terakhir: ${formatKm(vehicle.lastOdometerKm)}. Angka baru tidak boleh lebih kecil.',
                        style: bodyStyle(
                          size: 12.5,
                          color: AutoPasColors.textMuted,
                          tabular: true,
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppInputField(
                        key: const Key('c5_odo_field'),
                        label: 'Odometer Terbaru (km)',
                        controller: _odoCtrl,
                        hint: '${vehicle.lastOdometerKm + 500}',
                        keyboardType: TextInputType.number,
                        errorText: _error,
                      ),
                      const SizedBox(height: 14),
                      AutoPasButton.primary(
                        label: _saving ? 'Menyimpan...' : 'Simpan Odometer',
                        onPressed:
                            _saving ? null : () => _saveOdometer(vehicle),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Hairline(),
          Container(
            color: AutoPasColors.tonal,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Interval Standar SMKN Pasirian',
                      style: headingStyle(size: 14)),
                  const SizedBox(height: 6),
                  _intervalRow('Semi-Sintetik / Mineral', '5.000 km / 6 bln'),
                  const SizedBox(height: 4),
                  _intervalRow('Full Sintetik', '10.000 km / 12 bln'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _intervalRow(String label, String val) => Row(
        children: [
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: bodyStyle(size: 12.5, color: AutoPasColors.textMuted),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              val,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: headingStyle(size: 13, tabular: true),
            ),
          ),
        ],
      );
}
