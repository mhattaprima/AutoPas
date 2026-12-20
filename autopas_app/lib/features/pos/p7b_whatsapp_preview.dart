import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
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
          DarkScreenHeader(
            topRow: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: AutoPasColors.onDark),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 10),
                StatusPill.safe('WA.ME GRATIS'),
              ],
            ),
            title: widget.title,
            subtitle:
                '${widget.customerName} · ${formatWaDisplay(widget.phoneWa)}',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionCard(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _includeInvite,
                    activeThumbColor: AutoPasColors.crimson,
                    title: Text(
                      'Sertakan ajakan install AutoPas Customer',
                      style: bodyStyle(
                        size: 13,
                        weight: FontWeight.w600,
                        color: AutoPasColors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Opsional — pelanggan tetap terima nota tanpa aplikasi.',
                      style: bodyStyle(size: 11.5),
                    ),
                    onChanged: (v) => setState(() => _includeInvite = v),
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  color: const Color(0xFFECFDF5),
                  borderColor: const Color(0xFFA7F3D0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PRATINJAU PESAN WHATSAPP',
                        style: headingStyle(
                          size: 10.5,
                          weight: FontWeight.w800,
                          color: AutoPasColors.safeFg,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        message,
                        style: bodyStyle(
                          size: 13,
                          color: AutoPasColors.textPrimary,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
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
                  icon: Icons.copy_rounded,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: message));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Pesan WhatsApp disalin.')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
