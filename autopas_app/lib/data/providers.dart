import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'autopas_repository.dart';
import 'models.dart';
import 'seed_data.dart';

final repoProvider = Provider<AutoPasRepository>(
  (ref) => InMemoryAutoPasRepository(),
);

class AppStateNotifier extends AsyncNotifier<AutoPasSnapshot> {
  @override
  Future<AutoPasSnapshot> build() => ref.watch(repoProvider).loadAll();

  AutoPasRepository get _repo => ref.read(repoProvider);

  Future<void> refresh() async {
    state = AsyncData(await _repo.loadAll());
  }

  Future<Customer> loginOrRegisterCustomer({
    required String name,
    required String phoneWa,
  }) async {
    final c = await _repo.loginOrRegisterCustomer(name: name, phoneWa: phoneWa);
    await refresh();
    return c;
  }

  Future<Vehicle> addVehicle({
    required String customerId,
    required String plateNo,
    required String brand,
    required String model,
    required int year,
    required int odometerKm,
    String color = '',
  }) async {
    final v = await _repo.addVehicle(
      customerId: customerId,
      plateNo: plateNo,
      brand: brand,
      model: model,
      year: year,
      odometerKm: odometerKm,
      color: color,
    );
    await refresh();
    return v;
  }

  Future<Vehicle> updateOdometer({
    required String vehicleId,
    required int odometerKm,
  }) async {
    final v =
        await _repo.updateOdometer(vehicleId: vehicleId, odometerKm: odometerKm);
    await refresh();
    return v;
  }

  Future<QueueItem> addWalkInQueue({
    required String customerName,
    required String phoneWa,
    required String plateNo,
    required String brand,
    required String model,
    required int odometerKm,
    required String complaint,
    bool sendWaReminder = true,
  }) async {
    final q = await _repo.addWalkInQueue(
      customerName: customerName,
      phoneWa: phoneWa,
      plateNo: plateNo,
      brand: brand,
      model: model,
      odometerKm: odometerKm,
      complaint: complaint,
      sendWaReminder: sendWaReminder,
    );
    await refresh();
    return q;
  }

  Future<void> updateQueueStatus(String queueId, QueueStatus status) async {
    await _repo.updateQueueStatus(queueId, status);
    await refresh();
  }

  Future<void> saveCatalogItem(CatalogItem item) async {
    await _repo.saveCatalogItem(item);
    await refresh();
  }

  Future<void> adjustStock(String itemId, int delta) async {
    await _repo.adjustStock(itemId, delta);
    await refresh();
  }

  Future<void> deleteCatalogItem(String itemId) async {
    await _repo.deleteCatalogItem(itemId);
    await refresh();
  }

  Future<TransactionRecord> completeTransaction({
    required String customerId,
    required String vehicleId,
    String? queueId,
    required int odometerKm,
    required List<TransactionItem> items,
    required int discount,
    required PaymentMethod paymentMethod,
    required int cashReceived,
    required String cashierName,
    OilPreset? oilPreset,
  }) async {
    final tx = await _repo.completeTransaction(
      customerId: customerId,
      vehicleId: vehicleId,
      queueId: queueId,
      odometerKm: odometerKm,
      items: items,
      discount: discount,
      paymentMethod: paymentMethod,
      cashReceived: cashReceived,
      cashierName: cashierName,
      oilPreset: oilPreset,
    );
    await refresh();
    return tx;
  }
}

final appStateProvider =
    AsyncNotifierProvider<AppStateNotifier, AutoPasSnapshot>(
  AppStateNotifier.new,
);

class CartNotifier extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => const {};

  void add(String catalogItemId) {
    state = {...state, catalogItemId: (state[catalogItemId] ?? 0) + 1};
  }

  void decrement(String catalogItemId) {
    final current = state[catalogItemId] ?? 0;
    if (current <= 1) {
      final copy = Map<String, int>.from(state)..remove(catalogItemId);
      state = copy;
    } else {
      state = {...state, catalogItemId: current - 1};
    }
  }

  void clear() => state = const {};
}

final cartProvider =
    NotifierProvider<CartNotifier, Map<String, int>>(CartNotifier.new);

class NullableStringNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? value) => state = value;
}

final activeCustomerIdProvider =
    NotifierProvider<NullableStringNotifier, String?>(
  NullableStringNotifier.new,
);

final activeVehicleIdProvider =
    NotifierProvider<NullableStringNotifier, String?>(
  NullableStringNotifier.new,
);

final activeCustomerProvider = Provider<Customer?>((ref) {
  final id = ref.watch(activeCustomerIdProvider);
  final snap = ref.watch(appStateProvider).value;
  if (id == null || snap == null) return null;
  return snap.customerById(id);
});

final posCashierProvider = Provider<String>((ref) => 'Rizky Pratama');

/// Shared helper to resolve cart quantities into line items.
List<TransactionItem> buildCartItems(
  Map<String, int> cart,
  List<CatalogItem> catalog,
) {
  final out = <TransactionItem>[];
  for (final entry in cart.entries) {
    if (entry.value <= 0) continue;
    for (final c in catalog) {
      if (c.id == entry.key) {
        out.add(TransactionItem(
          catalogItemId: c.id,
          name: c.name,
          type: c.type,
          unitPrice: c.price,
          qty: entry.value,
        ));
        break;
      }
    }
  }
  return out;
}
