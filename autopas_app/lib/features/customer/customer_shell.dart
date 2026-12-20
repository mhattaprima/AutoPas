import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'c1_splash.dart';
import 'c2_login_wa.dart';
import 'c3_home.dart';
import 'c4_garage.dart';
import 'c5_oil_reminder.dart';
import 'c6_history.dart';
import 'c7_receipt_detail.dart';
import 'c8_workshop_info.dart';

enum _CustomerStage { splash, login, home }

class AutoPasCustomerApp extends ConsumerStatefulWidget {
  const AutoPasCustomerApp({super.key, this.onBackToLauncher});

  final VoidCallback? onBackToLauncher;

  @override
  ConsumerState<AutoPasCustomerApp> createState() => _AutoPasCustomerAppState();
}

class _AutoPasCustomerAppState extends ConsumerState<AutoPasCustomerApp> {
  _CustomerStage _stage = _CustomerStage.splash;
  int _tab = 0;

  void _openOilReminder(Vehicle v) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => C5OilReminderScreen(vehicleId: v.id)),
    );
  }

  void _openReceipt(TransactionRecord tx) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => C7ReceiptDetailScreen(transaction: tx)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return switch (_stage) {
      _CustomerStage.splash => C1SplashScreen(
          onContinue: () => setState(() => _stage = _CustomerStage.login),
          onBackToLauncher: widget.onBackToLauncher,
        ),
      _CustomerStage.login => C2LoginWaScreen(
          onVerified: () => setState(() {
            _stage = _CustomerStage.home;
            _tab = 0;
          }),
        ),
      _CustomerStage.home => Scaffold(
          body: switch (_tab) {
            0 => C3HomeScreen(
                onOpenOilReminder: _openOilReminder,
                onOpenGarage: () => setState(() => _tab = 1),
                onOpenReceipt: _openReceipt,
                onOpenWorkshop: () => setState(() => _tab = 3),
              ),
            1 => C4GarageScreen(
                onSelectVehicle: (v) {
                  ref.read(activeVehicleIdProvider.notifier).set(v.id);
                  setState(() => _tab = 0);
                },
                onOpenOilDetail: _openOilReminder,
              ),
            2 => C6HistoryScreen(onOpenReceipt: _openReceipt),
            _ => C8WorkshopInfoScreen(
                onLogout: () {
                  ref.read(activeCustomerIdProvider.notifier).set(null);
                  setState(() => _stage = _CustomerStage.splash);
                },
                onBackToLauncher: widget.onBackToLauncher,
              ),
          },
          bottomNavigationBar: AutoPasBottomNav(
            currentIndex: _tab,
            onTap: (i) => setState(() => _tab = i),
            items: const [
              AutoPasNavItem(label: 'Beranda', icon: Icons.home_rounded),
              AutoPasNavItem(label: 'Garasi', icon: Icons.directions_car_rounded),
              AutoPasNavItem(label: 'Riwayat', icon: Icons.receipt_long_rounded),
              AutoPasNavItem(label: 'Bengkel', icon: Icons.storefront_rounded),
            ],
          ),
        ),
    };
  }
}
