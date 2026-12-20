import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
        DarkScreenHeader(
          title: 'Bengkel & Akun',
          subtitle: 'Teaching Factory TKRO · SMK Negeri Pasirian',
          topRow: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AutoPasWordmark(onDark: true, size: 19),
              StatusPill.gold('WIDYA MARGATAMA'),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionCard(
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/smkn_pasirian.png',
                      width: 56,
                      height: 68,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Bengkel Mobil AutoPas',
                              style: headingStyle(size: 16)),
                          const SizedBox(height: 3),
                          Text(
                            'Jl. Raya Condro, Pasirian, Kab. Lumajang\nSenin–Jumat · 07.30–15.00 WIB',
                            style: bodyStyle(size: 12.5, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('AKUN WHATSAPP',
                        style: headingStyle(
                          size: 11,
                          weight: FontWeight.w700,
                          color: AutoPasColors.textSecondary,
                        )),
                    const SizedBox(height: 8),
                    Text(customer?.name ?? '-', style: headingStyle(size: 16)),
                    const SizedBox(height: 2),
                    Text(
                      customer == null
                          ? '-'
                          : formatWaDisplay(customer.phoneWa),
                      style: bodyStyle(size: 13, tabular: true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (onBackToLauncher != null) ...[
                AutoPasButton.outline(
                  label: 'Kembali ke Pilih Mode (Demo)',
                  icon: Icons.swap_horiz_rounded,
                  onPressed: onBackToLauncher,
                ),
                const SizedBox(height: 8),
              ],
              AutoPasButton.carbon(
                label: 'Keluar Akun',
                icon: Icons.logout_rounded,
                onPressed: onLogout,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
