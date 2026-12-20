import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme.dart';
import 'core/widgets.dart';
import 'data/autopas_repository.dart';
import 'data/providers.dart';
import 'features/customer/customer_shell.dart';
import 'features/pos/pos_shell.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<AutoPasRepository> initAutoPasRepository() async {
  if (_supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(
      url: _supabaseUrl,
      publishableKey: _supabaseAnonKey,
    );
    return SupabaseAutoPasRepository(Supabase.instance.client);
  }
  return InMemoryAutoPasRepository();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await initAutoPasRepository();
  runApp(
    ProviderScope(
      overrides: [repoProvider.overrideWithValue(repo)],
      child:
          AutoPasLauncherApp(isSupabaseLive: repo is SupabaseAutoPasRepository),
    ),
  );
}

enum _AppMode { launcher, pos, customer }

class AutoPasLauncherApp extends StatefulWidget {
  const AutoPasLauncherApp({super.key, this.isSupabaseLive = false});

  final bool isSupabaseLive;

  @override
  State<AutoPasLauncherApp> createState() => _AutoPasLauncherAppState();
}

class _AutoPasLauncherAppState extends State<AutoPasLauncherApp> {
  _AppMode _mode = _AppMode.launcher;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AutoPas — SMKN Pasirian',
      debugShowCheckedModeBanner: false,
      theme: buildAutoPasTheme(),
      home: switch (_mode) {
        _AppMode.launcher => _ModeLauncherScreen(
            isSupabaseLive: widget.isSupabaseLive,
            onPickPos: () => setState(() => _mode = _AppMode.pos),
            onPickCustomer: () => setState(() => _mode = _AppMode.customer),
          ),
        _AppMode.pos => AutoPasPosApp(
            onBackToLauncher: () => setState(() => _mode = _AppMode.launcher),
          ),
        _AppMode.customer => AutoPasCustomerApp(
            onBackToLauncher: () => setState(() => _mode = _AppMode.launcher),
          ),
      },
    );
  }
}

class _ModeLauncherScreen extends StatelessWidget {
  const _ModeLauncherScreen({
    required this.isSupabaseLive,
    required this.onPickPos,
    required this.onPickCustomer,
  });

  final bool isSupabaseLive;
  final VoidCallback onPickPos;
  final VoidCallback onPickCustomer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Teaching Factory TKRO',
                      style: bodyStyle(
                        size: 12,
                        weight: FontWeight.w500,
                        color: AutoPasColors.textMuted,
                      ),
                    ),
                    StatusDotLabel(
                      label: isSupabaseLive ? 'Supabase Live' : 'Demo Lokal',
                      color: isSupabaseLive
                          ? AutoPasColors.safe
                          : AutoPasColors.warn,
                    ),
                  ],
                ),
              ),
            ),
            const Hairline(),
            const Spacer(),
            Image.asset(
              'assets/images/smkn_pasirian.png',
              width: 78,
              height: 98,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 14),
            const AutoPasWordmark(size: 38),
            const SizedBox(height: 6),
            Text(
              'Bengkel Mobil SMK Negeri Pasirian\nWidya Margatama',
              textAlign: TextAlign.center,
              style: bodyStyle(
                size: 13.5,
                color: AutoPasColors.textMuted,
                height: 1.45,
              ),
            ),
            const Spacer(),
            const Hairline(anchor: true),
            _ModeRow(
              badge: 'Wajib Pegawai',
              title: 'AutoPas POS (Kasir)',
              subtitle:
                  'Antrian walk-in tanpa app, Tunai/QRIS, katalog jasa & harga, nota wa.me · PIN: 123456',
              accent: AutoPasColors.crimson,
              onTap: onPickPos,
            ),
            const Hairline(),
            _ModeRow(
              badge: 'Opsional Pelanggan',
              title: 'AutoPas Customer',
              subtitle:
                  'Pengingat ganti oli, update odometer manual, riwayat nota digital · OTP: 123456',
              accent: AutoPasColors.ink,
              onTap: onPickCustomer,
            ),
            const Hairline(),
            Container(
              width: double.infinity,
              color: AutoPasColors.tonal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Text(
                'POS & Customer berbagi data real-time selama mode demo lokal.',
                textAlign: TextAlign.center,
                style: bodyStyle(size: 12, color: AutoPasColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeRow extends StatelessWidget {
  const _ModeRow({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final String badge;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: AutoPasColors.surface,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    badge,
                    style: bodyStyle(
                      size: 11.5,
                      weight: FontWeight.w600,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(title, style: headingStyle(size: 20)),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: bodyStyle(
                      size: 12.5,
                      color: AutoPasColors.textMuted,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(Icons.arrow_forward_rounded, color: accent, size: 22),
          ],
        ),
      ),
    );
  }
}
