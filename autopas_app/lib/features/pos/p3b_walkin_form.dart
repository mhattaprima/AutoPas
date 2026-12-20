import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/wa.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class P3bWalkInFormScreen extends ConsumerStatefulWidget {
  const P3bWalkInFormScreen({super.key, this.onProceedToCashier});

  final ValueChanged<QueueItem>? onProceedToCashier;

  @override
  ConsumerState<P3bWalkInFormScreen> createState() =>
      _P3bWalkInFormScreenState();
}

class _P3bWalkInFormScreenState extends ConsumerState<P3bWalkInFormScreen> {
  final _nameCtrl = TextEditingController();
  final _waCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _odoCtrl = TextEditingController();
  final _brandCtrl = TextEditingController(text: 'Toyota');
  final _modelCtrl = TextEditingController();
  final _complaintCtrl = TextEditingController();
  bool _sendWa = true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _waCtrl.dispose();
    _plateCtrl.dispose();
    _odoCtrl.dispose();
    _brandCtrl.dispose();
    _modelCtrl.dispose();
    _complaintCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool goCashier}) async {
    if (_nameCtrl.text.trim().isEmpty || _plateCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Nama pelanggan dan nomor polisi wajib diisi.');
      return;
    }
    if (!isValidWaNumber(_waCtrl.text)) {
      setState(() => _error = 'Nomor WhatsApp Indonesia tidak valid.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final q = await ref.read(appStateProvider.notifier).addWalkInQueue(
            customerName: _nameCtrl.text,
            phoneWa: _waCtrl.text,
            plateNo: _plateCtrl.text,
            brand: _brandCtrl.text,
            model: _modelCtrl.text,
            odometerKm: parseIntDigits(_odoCtrl.text),
            complaint: _complaintCtrl.text.trim().isEmpty
                ? 'Permintaan servis walk-in'
                : _complaintCtrl.text,
            sendWaReminder: _sendWa,
          );
      if (!mounted) return;
      if (goCashier && widget.onProceedToCashier != null) {
        Navigator.pop(context);
        widget.onProceedToCashier!(q);
      } else {
        Navigator.pop(context, q);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                StatusPill.gold('TANPA APLIKASI'),
              ],
            ),
            title: 'Input Walk-in Baru',
            subtitle:
                'Pelanggan tidak wajib mengunduh aplikasi AutoPas Customer.',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AutoPasColors.infoBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Nota & pengingat oli tetap tersinkron otomatis jika suatu hari pelanggan install aplikasi memakai nomor WA ini.',
                    style: bodyStyle(
                      size: 12,
                      color: AutoPasColors.infoFg,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  child: Column(
                    children: [
                      AppInputField(
                        key: const Key('p3b_name'),
                        label: 'Nama Pelanggan',
                        controller: _nameCtrl,
                        hint: 'Pak Anton',
                      ),
                      const SizedBox(height: 12),
                      AppInputField(
                        key: const Key('p3b_wa'),
                        label: 'Nomor WhatsApp',
                        controller: _waCtrl,
                        prefixText: '+62 ',
                        hint: '821-9999-8888',
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: AppInputField(
                              key: const Key('p3b_plate'),
                              label: 'Nomor Polisi',
                              controller: _plateCtrl,
                              hint: 'N 1999 AA',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppInputField(
                              key: const Key('p3b_odo'),
                              label: 'Odometer (km)',
                              controller: _odoCtrl,
                              hint: '50000',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: AppInputField(
                              key: const Key('p3b_brand'),
                              label: 'Merk',
                              controller: _brandCtrl,
                              hint: 'Toyota',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppInputField(
                              key: const Key('p3b_model'),
                              label: 'Model',
                              controller: _modelCtrl,
                              hint: 'Avanza',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      AppInputField(
                        key: const Key('p3b_complaint'),
                        label: 'Keluhan / Permintaan Servis',
                        controller: _complaintCtrl,
                        hint: 'Ganti oli & cek rem',
                        maxLines: 2,
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _sendWa,
                        activeThumbColor: AutoPasColors.crimson,
                        title: Text(
                          'Kirim pengingat oli via WhatsApp',
                          style: bodyStyle(
                            size: 13,
                            weight: FontWeight.w600,
                            color: AutoPasColors.textPrimary,
                          ),
                        ),
                        onChanged: (v) => setState(() => _sendWa = v),
                      ),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: bodyStyle(
                      size: 12.5,
                      weight: FontWeight.w600,
                      color: AutoPasColors.dangerFg,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                AutoPasButton.carbon(
                  label: _saving ? 'Menyimpan...' : 'Simpan ke Antrian',
                  onPressed: _saving ? null : () => _submit(goCashier: false),
                ),
                const SizedBox(height: 8),
                AutoPasButton.primary(
                  label: 'Langsung Kasir →',
                  onPressed: _saving ? null : () => _submit(goCashier: true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
