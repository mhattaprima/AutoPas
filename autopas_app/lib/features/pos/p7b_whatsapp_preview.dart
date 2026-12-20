import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../core/wa.dart';
import '../../core/widgets.dart';

class P7bWhatsappPreviewScreen extends StatelessWidget {
  const P7bWhatsappPreviewScreen({
    super.key,
    required this.title,
    required this.customerName,
    required this.phoneWa,
    required this.message,
  });

  final String title;
  final String customerName;
  final String phoneWa;
  final String message;

  @override
  Widget build(BuildContext context) {
    final waUrl = buildWaUrl(phone: phoneWa, message: message);

    return Scaffold(
      body: Column(
        children: [
          V2TopBar(
            showBack: true,
            title: Text(title, style: headingStyle(size: 20)),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  color: AutoPasColors.tonal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Text(
                    '$customerName · ${formatWaDisplay(phoneWa)}',
                    style: headingStyle(size: 15, tabular: true),
                  ),
                ),
                const Hairline(),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AutoPasColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AutoPasColors.hairline),
                    ),
                    child: SelectableText(
                      message,
                      style: bodyStyle(
                        size: 13.5,
                        color: AutoPasColors.ink,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Hairline(anchor: true),
          Container(
            color: AutoPasColors.surface,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  AutoPasButton.whatsapp(
                    label: 'Buka WhatsApp',
                    onPressed: () async {
                      final ok = await launchUrl(
                        waUrl,
                        mode: LaunchMode.externalApplication,
                      );
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Tidak dapat membuka WhatsApp. Silakan salin pesan.'),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  AutoPasButton.outline(
                    label: 'Salin Pesan',
                    height: 46,
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: message));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Pesan WhatsApp disalin.')),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
