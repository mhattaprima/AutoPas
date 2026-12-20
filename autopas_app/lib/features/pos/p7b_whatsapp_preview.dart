import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../core/wa.dart';
import '../../core/widgets.dart';

class P7bWhatsappPreviewScreen extends StatefulWidget {
  const P7bWhatsappPreviewScreen({
    super.key,
    required this.title,
    required this.customerName,
    required this.phoneWa,
    required this.messageBuilder,
  });

  final String title;
  final String customerName;
  final String phoneWa;
  final String Function(bool includeAppInvite) messageBuilder;

  @override
  State<P7bWhatsappPreviewScreen> createState() =>
      _P7bWhatsappPreviewScreenState();
}

class _P7bWhatsappPreviewScreenState extends State<P7bWhatsappPreviewScreen> {
  bool _includeInvite = true;

  @override
  Widget build(BuildContext context) {
    final message = widget.messageBuilder(_includeInvite);
    final waUrl = buildWaUrl(phone: widget.phoneWa, message: message);

    return Scaffold(
      body: Column(
        children: [
          V2TopBar(
            showBack: true,
            title: Text(widget.title, style: headingStyle(size: 20)),
            trailing: Text(
              'Gratis',
              style: bodyStyle(
                size: 12,
                weight: FontWeight.w600,
                color: AutoPasColors.safe,
              ),
            ),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.customerName} · ${formatWaDisplay(widget.phoneWa)}',
                        style: headingStyle(size: 15, tabular: true),
                      ),
                      Text(
                        'Nota & pengingat dikirim langsung via tautan wa.me.',
                        style: bodyStyle(
                          size: 12,
                          color: AutoPasColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Hairline(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _includeInvite,
                    activeThumbColor: AutoPasColors.safe,
                    title: Text(
                      'Sertakan ajakan install AutoPas Customer',
                      style: bodyStyle(
                        size: 13,
                        weight: FontWeight.w600,
                        color: AutoPasColors.ink,
                      ),
                    ),
                    subtitle: Text(
                      'Opsional — pelanggan tetap terima nota tanpa aplikasi.',
                      style: bodyStyle(
                        size: 11.5,
                        color: AutoPasColors.textMuted,
                      ),
                    ),
                    onChanged: (v) => setState(() => _includeInvite = v),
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
                        size: 13,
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
                    label: 'Buka WhatsApp (wa.me)',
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
