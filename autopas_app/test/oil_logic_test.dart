import 'package:autopas_app/data/models.dart';
import 'package:autopas_app/data/oil_logic.dart';
import 'package:autopas_app/data/seed_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('addMonthsClamped clamps month-end dates safely', () {
    expect(addMonthsClamped(DateTime(2026, 8, 31), 6), DateTime(2027, 2, 28));
    expect(addMonthsClamped(DateTime(2027, 8, 31), 6), DateTime(2028, 2, 29));
    expect(addMonthsClamped(DateTime(2026, 12, 20), 6), DateTime(2027, 6, 20));
  });

  test('evaluateOilReminder picks the worst of distance and time', () {
    final today = DateTime(2026, 12, 20);
    final base = OilReminder(
      vehicleId: 'v1',
      oilName: 'Fastron',
      preset: OilPreset.semiSynthetic,
      lastServiceDate: DateTime(2026, 6, 20),
      lastServiceKm: 60000,
      targetKm: 65000,
      targetDate: DateTime(2027, 6, 20),
    );

    expect(
      evaluateOilReminder(reminder: base, currentOdometerKm: 62000, today: today)
          .status,
      OilStatus.safe,
    );
    expect(
      evaluateOilReminder(reminder: base, currentOdometerKm: 64550, today: today)
          .status,
      OilStatus.warn,
    );
    expect(
      evaluateOilReminder(
        reminder: base,
        currentOdometerKm: 62000,
        today: DateTime(2027, 6, 5), // 15 days left
      ).status,
      OilStatus.warn,
    );
    expect(
      evaluateOilReminder(reminder: base, currentOdometerKm: 65320, today: today)
          .status,
      OilStatus.overdue,
    );
    expect(
      evaluateOilReminder(
        reminder: base,
        currentOdometerKm: 62000,
        today: DateTime(2027, 6, 21), // -1 day
      ).status,
      OilStatus.overdue,
    );
  });

  test('validateOdometerInput rejects rollback', () {
    expect(
      validateOdometerInput(inputKm: 59000, lastOdometerKm: 60000),
      isNotNull,
    );
    expect(
      validateOdometerInput(inputKm: 64550, lastOdometerKm: 60000),
      isNull,
    );
  });

  test('seed data matches Rp 1.485.000 omzet and QRIS/Tunai split', () {
    final snap = SeedData.initial(now: DateTime(2026, 12, 20));
    final total = snap.transactions.fold<int>(0, (s, t) => s + t.total);
    final qris = snap.transactions
        .where((t) => t.paymentMethod == PaymentMethod.qris)
        .fold<int>(0, (s, t) => s + t.total);
    final cash = snap.transactions
        .where((t) => t.paymentMethod == PaymentMethod.cash)
        .fold<int>(0, (s, t) => s + t.total);
    expect(total, 1485000);
    expect(qris, 810000);
    expect(cash, 675000);
    expect(snap.catalog.where((i) => i.type == CatalogItemType.service).length, 6);
  });
}
