import 'package:autopas_app/data/autopas_repository.dart';
import 'package:autopas_app/data/models.dart';
import 'package:autopas_app/data/oil_logic.dart';
import 'package:autopas_app/data/seed_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loginOrRegisterCustomer normalizes WA and preserves existing vehicles',
      () async {
    final repo = InMemoryAutoPasRepository(
      initial: SeedData.initial(now: DateTime(2026, 12, 20)),
    );
    final customer = await repo.loginOrRegisterCustomer(
      name: 'Budi Santoso',
      phoneWa: '0812-3456-7890',
    );
    final snap = await repo.loadAll();
    expect(customer.id, 'cust-budi');
    expect(customer.phoneWa, '6281234567890');
    expect(snap.vehiclesForCustomer(customer.id).length, 2);
  });

  test('addWalkInQueue creates no-app customer and waiting queue item',
      () async {
    final repo = InMemoryAutoPasRepository(
      initial: SeedData.initial(now: DateTime(2026, 12, 20)),
    );
    final q = await repo.addWalkInQueue(
      customerName: 'Pak Anton',
      phoneWa: '082199998888',
      plateNo: 'N 1999 AA',
      brand: 'Toyota',
      model: 'Avanza',
      odometerKm: 50000,
      complaint: 'Ganti oli',
    );
    final snap = await repo.loadAll();
    final cust = snap.customerById(q.customerId)!;
    expect(cust.hasAppAccount, isFalse);
    expect(cust.phoneWa, '6282199998888');
    expect(q.status, QueueStatus.waiting);
    expect(q.source, QueueSource.walkinNoApp);
  });

  test('completeTransaction with oil updates stock, odometer, queue, reminder',
      () async {
    final repo = InMemoryAutoPasRepository(
      initial: SeedData.initial(now: DateTime(2026, 12, 20)),
    );
    final tx = await repo.completeTransaction(
      customerId: 'cust-budi',
      vehicleId: 'veh-avanza',
      queueId: 'q-1',
      odometerKm: 64550,
      items: const [
        TransactionItem(
          catalogItemId: 'oil-fastron',
          name: 'Fastron Techno 10W-40',
          type: CatalogItemType.oil,
          unitPrice: 235000,
          qty: 1,
        ),
        TransactionItem(
          catalogItemId: 'part-filter',
          name: 'Filter Oli Toyota Original',
          type: CatalogItemType.part,
          unitPrice: 45000,
          qty: 1,
        ),
        TransactionItem(
          catalogItemId: 'svc-oil',
          name: 'Jasa Ganti Oli',
          type: CatalogItemType.service,
          unitPrice: 65000,
          qty: 1,
        ),
      ],
      discount: 0,
      paymentMethod: PaymentMethod.cash,
      cashReceived: 400000,
      cashierName: 'Rizky Pratama',
      oilPreset: OilPreset.semiSynthetic,
      now: DateTime(2026, 12, 20),
    );
    final snap = await repo.loadAll();
    expect(tx.total, 345000);
    expect(tx.changeAmount, 55000);
    expect(tx.nextOilTargetKm, 69550);
    expect(tx.nextOilTargetDate, DateTime(2027, 6, 20));
    expect(snap.catalog.firstWhere((c) => c.id == 'oil-fastron').stock, 13);
    expect(snap.catalog.firstWhere((c) => c.id == 'part-filter').stock, 2);
    expect(snap.queue.firstWhere((q) => q.id == 'q-1').status, QueueStatus.done);
    expect(snap.reminderForVehicle('veh-avanza')!.targetKm, 69550);
  });

  test('non-oil transaction leaves existing oil_reminders untouched', () async {
    final repo = InMemoryAutoPasRepository(
      initial: SeedData.initial(now: DateTime(2026, 12, 20)),
    );
    final before = (await repo.loadAll()).reminderForVehicle('veh-avanza')!;
    final tx = await repo.completeTransaction(
      customerId: 'cust-budi',
      vehicleId: 'veh-avanza',
      queueId: 'q-1',
      odometerKm: 64600,
      items: const [
        TransactionItem(
          catalogItemId: 'svc-tuneup',
          name: 'Tune-Up Injeksi',
          type: CatalogItemType.service,
          unitPrice: 185000,
          qty: 1,
        ),
      ],
      discount: 0,
      paymentMethod: PaymentMethod.qris,
      cashReceived: 185000,
      cashierName: 'Rizky Pratama',
      now: DateTime(2026, 12, 20),
    );
    final afterSnap = await repo.loadAll();
    final after = afterSnap.reminderForVehicle('veh-avanza')!;
    expect(tx.nextOilTargetKm, isNull);
    expect(afterSnap.vehicleById('veh-avanza')!.lastOdometerKm, 64600);
    expect(after.targetKm, before.targetKm);
    expect(after.targetDate, before.targetDate);
  });

  test('discount clamp, underpayment guard, catalog CRUD, and stock clamp',
      () async {
    expect(computeFinalTotal(subtotal: 100000, discount: 150000), 0);
    expect(computeCashChange(total: 345000, cashReceived: 300000), isNull);

    final repo = InMemoryAutoPasRepository(
      initial: SeedData.initial(now: DateTime(2026, 12, 20)),
    );
    await repo.saveCatalogItem(const CatalogItem(
      id: 'svc-spooring',
      sku: 'SVC-SP-03',
      name: 'Spooring 3D',
      type: CatalogItemType.service,
      price: 150000,
      durationMin: 45,
    ));
    final stocked = await repo.adjustStock('part-filter', -10);
    final snap = await repo.loadAll();
    expect(snap.catalog.any((c) => c.name == 'Spooring 3D'), isTrue);
    expect(stocked.stock, 0);
  });
}
