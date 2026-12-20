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
                    if (onBackToLauncher != null)
                      Flexible(
                        child: InkWell(
                          onTap: onBackToLauncher,
                          child: Text(
                            '← Ganti Mode',
                            overflow: TextOverflow.ellipsis,
                            style: bodyStyle(
                              size: 12,
                              weight: FontWeight.w500,
                              color: AutoPasColors.textMuted,
                            ),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: Text(
                          'AutoPas Customer · Opsional',
                          overflow: TextOverflow.ellipsis,
                          style: bodyStyle(
                            size: 12,
                            weight: FontWeight.w500,
                            color: AutoPasColors.textMuted,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Text(
                      'SMKN Pasirian',
                      style: bodyStyle(
                        size: 12,
                        weight: FontWeight.w600,
                        color: AutoPasColors.crimson,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Hairline(),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/smkn_pasirian.png',
                    width: 72,
                    height: 92,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 16),
                  const AutoPasWordmark(size: 40),
                  const SizedBox(height: 8),
                  Text(
                    'Bengkel Mobil Teaching Factory TKRO\nWidya Margatama · Lumajang',
                    textAlign: TextAlign.center,
                    style: bodyStyle(
                      size: 14,
                      color: AutoPasColors.textMuted,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            const Hairline(anchor: true),
            Container(
              width: double.infinity,
              color: AutoPasColors.tonal,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aplikasi ini opsional. Nota servis & pengingat ganti oli dari kasir otomatis terhubung lewat nomor WhatsApp Anda.',
                    style: bodyStyle(
                      size: 13,
                      color: AutoPasColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AutoPasButton.primary(
                    label: 'Masuk dengan WhatsApp',
                    onPressed: onContinue,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
