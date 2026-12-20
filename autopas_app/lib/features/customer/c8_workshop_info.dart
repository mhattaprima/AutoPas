import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/wa.dart';
import '../../core/widgets.dart';
import '../../data/providers.dart';

class C8WorkshopInfoScreen extends ConsumerWidget {
  const C8WorkshopInfoScreen({
    super.key,
    required this.onLogout,
    this.onBackToLauncher,
  });

  final VoidCallback onLogout;
  final VoidCallback? onBackToLauncher;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(activeCustomerProvider);

    return Column(
      children: [
        V2TopBar(
          title: Text('Bengkel & Akun', style: headingStyle(size: 22)),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/smkn_pasirian.png',
                      width: 50,
                      height: 64,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Bengkel Mobil AutoPas',
                              style: headingStyle(size: 19)),
                          const SizedBox(height: 3),
                          Text(
                            'Teaching Factory TKRO · SMKN Pasirian\nJl. Raya Condro, Pasirian, Lumajang',
                            style: bodyStyle(
                              size: 12.5,
                              color: AutoPasColors.textMuted,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Hairline(),
              _infoRow('Jam Operasional', 'Sen–Jum · 07:30–15:00 WIB'),
              const Hairline(),
              _infoRow(
                'Akun WhatsApp',
                customer == null
                    ? '-'
                    : '${customer.name} · ${formatWaDisplay(customer.phoneWa)}',
              ),
              const Hairline(),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    if (onBackToLauncher != null) ...[
                      AutoPasButton.outline(
                        label: 'Kembali ke Pilih Mode (Demo)',
                        onPressed: onBackToLauncher,
                      ),
                      const SizedBox(height: 10),
                    ],
                    AutoPasButton.ink(
                      label: 'Keluar Akun',
                      onPressed: onLogout,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: bodyStyle(size: 13, color: AutoPasColors.textMuted)),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: headingStyle(size: 13.5, tabular: true),
              ),
            ),
          ],
        ),
      );
}
