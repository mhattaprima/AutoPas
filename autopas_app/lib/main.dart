import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    await Supabase.initialize(url: _supabaseUrl, publishableKey: _supabaseAnonKey);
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
      child: AutoPasLauncherApp(isSupabaseLive: repo is SupabaseAutoPasRepository),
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
      backgroundColor: AutoPasColors.carbon,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StatusPill.gold('TEFA TKRO'),
                  StatusPill(
                    label: isSupabaseLive ? 'SUPABASE LIVE' : 'DEMO LOKAL',
                    backgroundColor: isSupabaseLive
                        ? AutoPasColors.safeBg
                        : AutoPasColors.carbonSurface,
                    foregroundColor: isSupabaseLive
                        ? AutoPasColors.safeFg
                        : AutoPasColors.onDarkMuted,
                  ),
                ],
              ),
              const Spacer(),
              Center(
                child: Image.asset(
                  'assets/images/smkn_pasirian.png',
                  width: 82,
                  height: 98,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 18),
              const Center(child: AutoPasWordmark(onDark: true, size: 34)),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  'Bengkel Mobil SMK Negeri Pasirian\nWidya Margatama',
                  textAlign: TextAlign.center,
                  style: bodyStyle(
                    size: 13.5,
                    color: AutoPasColors.onDarkMuted,
                    height: 1.4,
                  ),
                ),
              ),
              const Spacer(),
              _ModeCard(
                badge: 'WAJIB PEGAWAI',
                title: 'AutoPas POS (Kasir)',
                subtitle:
                    'Antrian walk-in tanpa app, checkout Tunai/QRIS, katalog jasa & stok, kirim nota wa.me. PIN demo: 123456',
                icon: Icons.point_of_sale_rounded,
                accent: AutoPasColors.crimson,
                onTap: onPickPos,
              ),
              const SizedBox(height: 12),
              _ModeCard(
                badge: 'OPSIONAL PELANGGAN',
                title: 'AutoPas Customer',
                subtitle:
                    'Pengingat ganti oli, update odometer manual, riwayat nota digital. OTP demo: 123456',
                icon: Icons.directions_car_rounded,
                accent: AutoPasColors.gold,
                onTap: onPickCustomer,
              ),
              const SizedBox(height: 18),
              Center(
                child: Text(
                  'Data POS & Customer berbagi state real-time di mode demo.',
                  style: bodyStyle(
                    size: 11.5,
                    color: AutoPasColors.onDarkMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String badge;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AutoPasColors.carbonSurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AutoPasColors.carbonBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      badge,
                      style: headingStyle(
                        size: 10,
                        weight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: headingStyle(
                        size: 16,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: bodyStyle(
                        size: 12,
                        color: AutoPasColors.onDarkMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AutoPasColors.onDarkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
