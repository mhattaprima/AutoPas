import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';

class C1SplashScreen extends StatelessWidget {
  const C1SplashScreen({
    super.key,
    required this.onContinue,
    this.onBackToLauncher,
  });

  final VoidCallback onContinue;
  final VoidCallback? onBackToLauncher;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AutoPasColors.carbon,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (onBackToLauncher != null)
                    TextButton.icon(
                      onPressed: onBackToLauncher,
                      icon: const Icon(Icons.swap_horiz_rounded,
                          size: 18, color: AutoPasColors.onDarkMuted),
                      label: Text(
                        'Ganti Mode',
                        style: bodyStyle(
                            size: 12, color: AutoPasColors.onDarkMuted),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  StatusPill.gold('CUSTOMER'),
                ],
              ),
              const Spacer(),
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AutoPasColors.carbonSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AutoPasColors.carbonBorder),
                  ),
                  child: Image.asset(
                    'assets/images/smkn_pasirian.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Center(child: AutoPasWordmark(onDark: true, size: 34)),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Bengkel Teaching Factory TKRO\nSMK Negeri Pasirian · Widya Margatama',
                  textAlign: TextAlign.center,
                  style: bodyStyle(
                    size: 13.5,
                    color: AutoPasColors.onDarkMuted,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AutoPasColors.carbonSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AutoPasColors.carbonBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: AutoPasColors.gold, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Aplikasi ini opsional. Data servis & pengingat oli dari kasir otomatis tersinkron lewat nomor WhatsApp Anda.',
                        style: bodyStyle(
                          size: 12,
                          color: AutoPasColors.onDarkMuted,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              AutoPasButton.primary(
                label: 'Masuk dengan WhatsApp',
                icon: Icons.arrow_forward_rounded,
                onPressed: onContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
