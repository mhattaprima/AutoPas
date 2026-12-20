import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
  bool _saving = false;
  String? _error;

  void _prefillFromVehicle(Vehicle v, Customer? c) {
    setState(() {
      _nameCtrl.text = c?.name ?? '';
      _waCtrl.text = c == null ? '' : c.phoneWa.replaceFirst(RegExp(r'^62'), '');
      _plateCtrl.text = v.plateNo;
      _brandCtrl.text = v.brand;
      _modelCtrl.text = v.model;
      _odoCtrl.text = '${v.lastOdometerKm}';
      _error = null;
    });
  }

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
                ? 'Servis umum'
                : _complaintCtrl.text,
            sendWaReminder: true,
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
    final snap = ref.watch(appStateProvider).value;
    final vehicles = snap?.vehicles ?? const <Vehicle>[];

    return Scaffold(
      body: Column(
        children: [
          V2TopBar(
            showBack: true,
            title: Text('Terima Mobil', style: headingStyle(size: 20)),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                if (vehicles.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    color: AutoPasColors.tonal,
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pelanggan lama (ketuk untuk isi otomatis)',
                          style: bodyStyle(
                            size: 12,
                            weight: FontWeight.w600,
                            color: AutoPasColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final v in vehicles) ...[
                                Builder(builder: (_) {
                                  final c = snap?.customerById(v.customerId);
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: InkWell(
                                      onTap: () => _prefillFromVehicle(v, c),
                                      borderRadius: BorderRadius.circular(6),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AutoPasColors.surface,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          border: Border.all(
                                              color: AutoPasColors.hairline),
                                        ),
                                        child: Text(
                                          '${v.plateNo} · ${c?.name ?? '-'}',
                                          style: bodyStyle(
                                            size: 12,
                                            weight: FontWeight.w600,
                                            color: AutoPasColors.ink,
                                            tabular: true,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Hairline(),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppInputField(
                        key: const Key('p3b_name'),
                        label: 'Nama Pelanggan',
                        controller: _nameCtrl,
                        hint: 'Pak Anton',
                      ),
                      const SizedBox(height: 14),
                      AppInputField(
                        key: const Key('p3b_wa'),
                        label: 'Nomor WhatsApp',
                        controller: _waCtrl,
                        prefixText: '+62 ',
                        hint: '821-9999-8888',
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),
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
                      const SizedBox(height: 14),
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
                      const SizedBox(height: 14),
                      AppInputField(
                        key: const Key('p3b_complaint'),
                        label: 'Keluhan / Permintaan Servis',
                        controller: _complaintCtrl,
                        hint: 'Ganti oli & cek rem',
                        maxLines: 2,
                      ),
                      const SizedBox(height: 10),
                      if (_error != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _error!,
                          style: bodyStyle(
                            size: 12.5,
                            weight: FontWeight.w600,
                            color: AutoPasColors.crimson,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      AutoPasButton.outline(
                        label: _saving ? 'Menyimpan...' : 'Masukkan Antrian',
                        height: 46,
                        onPressed:
                            _saving ? null : () => _submit(goCashier: false),
                      ),
                      const SizedBox(height: 8),
                      AutoPasButton.primary(
                        label: 'Langsung Kasir →',
                        onPressed:
                            _saving ? null : () => _submit(goCashier: true),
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
