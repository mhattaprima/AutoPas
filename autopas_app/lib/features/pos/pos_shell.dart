import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/wa.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'p1_pin_login.dart';
import 'p2_dashboard.dart';
import 'p3_queue.dart';
import 'p3b_walkin_form.dart';
import 'p4_catalog_cart.dart';
import 'p7b_whatsapp_preview.dart';
import 'p8_catalog_stock.dart';
import 'p9_reports.dart';

class AutoPasPosApp extends ConsumerStatefulWidget {
  const AutoPasPosApp({super.key, this.onBackToLauncher});

  final VoidCallback? onBackToLauncher;

  @override
  ConsumerState<AutoPasPosApp> createState() => _AutoPasPosAppState();
}

class _AutoPasPosAppState extends ConsumerState<AutoPasPosApp> {
  bool _unlocked = false;
  int _tab = 0;

  void _openCashier([QueueItem? queueItem]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => P4CatalogCartScreen(initialQueueItem: queueItem),
      ),
    );
  }

  void _openWalkIn() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => P3bWalkInFormScreen(onProceedToCashier: _openCashier),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_unlocked) {
      return P1PinLoginScreen(
        onUnlocked: () => setState(() => _unlocked = true),
        onBackToLauncher: widget.onBackToLauncher,
      );
    }

    return Scaffold(
      body: switch (_tab) {
        0 => P2DashboardScreen(
            onOpenQueue: () => setState(() => _tab = 1),
            onOpenWalkIn: _openWalkIn,
            onOpenCashier: () => _openCashier(),
            onOpenCatalog: () => setState(() => _tab = 2),
            onSendReminderWa: (v, c, ev) {
              final rem = ref
                  .read(appStateProvider)
                  .value
                  ?.reminderForVehicle(v.id);
              final target = rem == null
                  ? 'segera'
                  : '${formatKm(rem.targetKm)} atau ${formatDateId(rem.targetDate)}';
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => P7bWhatsappPreviewScreen(
                    title: 'Pengingat Ganti Oli',
                    customerName: c.name,
                    phoneWa: c.phoneWa,
                    messageBuilder: (includeInvite) =>
                        buildOilReminderWaMessage(
                      customerName: c.name,
                      vehicleLabel: v.displayName,
                      plateNo: v.plateNo,
                      oilStatusLabel: ev.label,
                      targetSummary: target,
                      includeAppInvite: includeInvite,
                    ),
                  ),
                ),
              );
            },
          ),
        1 => P3QueueScreen(
            onAddWalkIn: _openWalkIn,
            onOpenCashierForQueue: _openCashier,
          ),
        2 => const P8CatalogStockScreen(),
        _ => P9ReportsScreen(onBackToLauncher: widget.onBackToLauncher),
      },
      bottomNavigationBar: AutoPasBottomNav(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          AutoPasNavItem(label: 'Beranda', icon: Icons.dashboard_rounded),
          AutoPasNavItem(label: 'Antrian', icon: Icons.format_list_bulleted_rounded),
          AutoPasNavItem(label: 'Katalog', icon: Icons.inventory_2_rounded),
          AutoPasNavItem(label: 'Laporan', icon: Icons.bar_chart_rounded),
        ],
      ),
    );
  }
}
