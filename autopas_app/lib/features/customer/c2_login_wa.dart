import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
          DarkScreenHeader(
            topRow: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const AutoPasWordmark(onDark: true, size: 19),
                StatusPill.gold('CUSTOMER'),
              ],
            ),
            title: 'Masuk dengan Nomor WA',
            subtitle:
                'Gunakan nomor WhatsApp yang didaftarkan di kasir SMKN Pasirian agar mobil & pengingat oli otomatis muncul.',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppInputField(
                        key: const Key('c2_name_field'),
                        label: 'Nama Pelanggan',
                        controller: _nameCtrl,
                        hint: 'Contoh: Budi Santoso',
                      ),
                      const SizedBox(height: 14),
                      AppInputField(
                        key: const Key('c2_wa_field'),
                        label: 'Nomor WhatsApp Aktif',
                        controller: _waCtrl,
                        prefixText: '+62 ',
                        hint: '812-3456-7890',
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),
                      AutoPasButton.primary(
                        label: _otpSent ? 'Kirim Ulang OTP' : 'Kirim Kode OTP',
                        onPressed: _sendOtp,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'KODE VERIFIKASI (OTP 6 DIGIT)',
                              overflow: TextOverflow.ellipsis,
                              style: headingStyle(
                                size: 11,
                                weight: FontWeight.w700,
                                color: AutoPasColors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _otpSent ? 'Demo: 123456' : 'Menunggu OTP',
                            style: headingStyle(
                              size: 11,
                              weight: FontWeight.w700,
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
                          size: 22,
                          weight: FontWeight.w800,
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
                            color: AutoPasColors.dangerFg,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      AutoPasButton.carbon(
                        label: _loading ? 'Memverifikasi...' : 'Verifikasi & Masuk',
                        onPressed: (_otpSent && !_loading) ? _verifyAndLogin : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AutoPasColors.safeBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_user_outlined,
                          color: AutoPasColors.safeFg, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Data mobil & riwayat nota Anda hanya terhubung ke nomor WhatsApp ini. Mode OTP demo aktif selama menggunakan wa.me gratis.',
                          style: bodyStyle(
                            size: 12,
                            color: AutoPasColors.safeFg,
                            height: 1.35,
                          ),
                        ),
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
