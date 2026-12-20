import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/wa.dart';
import '../../core/widgets.dart';
import '../../data/providers.dart';

class C2LoginWaScreen extends ConsumerStatefulWidget {
  const C2LoginWaScreen({super.key, required this.onVerified});

  final VoidCallback onVerified;

  @override
  ConsumerState<C2LoginWaScreen> createState() => _C2LoginWaScreenState();
}

class _C2LoginWaScreenState extends ConsumerState<C2LoginWaScreen> {
  final _nameCtrl = TextEditingController();
  final _waCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  bool _otpSent = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _waCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _sendOtp() {
    final wa = _waCtrl.text.trim();
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Masukkan nama pelanggan terlebih dahulu.');
      return;
    }
    if (!isValidWaNumber(wa)) {
      setState(() => _error = 'Masukkan nomor WhatsApp Indonesia yang valid.');
      return;
    }
    setState(() {
      _error = null;
      _otpSent = true;
    });
  }

  Future<void> _verifyAndLogin() async {
    // shortcut: demo OTP 123456 for wa.me MVP; swap with Supabase Edge Function when Fonnte/Meta gateway is connected
    if (_otpCtrl.text.trim() != '123456') {
      setState(() => _error = 'Kode OTP salah. Gunakan kode demo: 123456.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final customer = await ref
          .read(appStateProvider.notifier)
          .loginOrRegisterCustomer(
            name: _nameCtrl.text.trim(),
            phoneWa: _waCtrl.text.trim(),
          );
      ref.read(activeCustomerIdProvider.notifier).set(customer.id);
      final snap = ref.read(appStateProvider).value;
      final vehicles = snap?.vehiclesForCustomer(customer.id) ?? const [];
      if (vehicles.isNotEmpty) {
        ref.read(activeVehicleIdProvider.notifier).set(vehicles.first.id);
      }
      widget.onVerified();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          V2TopBar(
            title: Text(
              'Masuk WhatsApp',
              style: headingStyle(size: 20, weight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gunakan nomor WA yang didaftarkan di kasir SMKN Pasirian agar mobil & riwayat nota langsung muncul.',
                        style: bodyStyle(size: 13.5, height: 1.4),
                      ),
                      const SizedBox(height: 18),
                      AppInputField(
                        key: const Key('c2_name_field'),
                        label: 'Nama Pelanggan',
                        controller: _nameCtrl,
                        hint: 'Contoh: Budi Santoso',
                      ),
                      const SizedBox(height: 16),
                      AppInputField(
                        key: const Key('c2_wa_field'),
                        label: 'Nomor WhatsApp Aktif',
                        controller: _waCtrl,
                        prefixText: '+62 ',
                        hint: '812-3456-7890',
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),
                      AutoPasButton.primary(
                        label: _otpSent ? 'Kirim Ulang OTP' : 'Kirim Kode OTP',
                        onPressed: _sendOtp,
                      ),
                    ],
                  ),
                ),
                const Hairline(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Kode Verifikasi 6 Digit',
                              overflow: TextOverflow.ellipsis,
                              style: bodyStyle(
                                size: 12.5,
                                weight: FontWeight.w600,
                                color: AutoPasColors.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _otpSent ? 'Demo: 123456' : 'Menunggu OTP',
                            style: bodyStyle(
                              size: 12,
                              weight: FontWeight.w600,
                              color: AutoPasColors.crimson,
                              tabular: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        key: const Key('c2_otp_field'),
                        controller: _otpCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        textAlign: TextAlign.center,
                        style: headingStyle(
                          size: 24,
                          weight: FontWeight.w700,
                          tabular: true,
                        ),
                        decoration: const InputDecoration(
                          counterText: '',
                          hintText: '123456',
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: bodyStyle(
                            size: 12,
                            weight: FontWeight.w600,
                            color: AutoPasColors.crimson,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      AutoPasButton.ink(
                        label: _loading
                            ? 'Memverifikasi...'
                            : 'Verifikasi & Masuk',
                        onPressed:
                            (_otpSent && !_loading) ? _verifyAndLogin : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Hairline(),
          Container(
            width: double.infinity,
            color: AutoPasColors.tonal,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: SafeArea(
              top: false,
              child: Text(
                'Mode OTP demo aktif selama menggunakan wa.me gratis. Data mobil & nota hanya terhubung ke nomor WhatsApp ini.',
                style: bodyStyle(
                  size: 12,
                  weight: FontWeight.w500,
                  color: AutoPasColors.safe,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
