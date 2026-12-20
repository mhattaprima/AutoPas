import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/wa.dart';
import 'models.dart';
import 'oil_logic.dart';
import 'seed_data.dart';

abstract class AutoPasRepository {
  Future<AutoPasSnapshot> loadAll();

  Future<Customer> loginOrRegisterCustomer({
    required String name,
    required String phoneWa,
  });

  Future<Vehicle> addVehicle({
    required String customerId,
    required String plateNo,
    required String brand,
    required String model,
    required int year,
    required int odometerKm,
    String color = '',
  });

  Future<Vehicle> updateOdometer({
    required String vehicleId,
    required int odometerKm,
  });

  Future<QueueItem> addWalkInQueue({
    required String customerName,
    required String phoneWa,
    required String plateNo,
    required String brand,
    required String model,
    required int odometerKm,
    required String complaint,
    bool sendWaReminder = true,
  });

  Future<QueueItem> updateQueueStatus(String queueId, QueueStatus status);

  Future<CatalogItem> saveCatalogItem(CatalogItem item);

  Future<CatalogItem> adjustStock(String itemId, int delta);

  Future<void> deleteCatalogItem(String itemId);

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
    DateTime? now,
  });
}

String _nextId(String prefix, int seed) =>
    '$prefix-${DateTime.now().microsecondsSinceEpoch}-$seed';

String _formatInvoiceNo(DateTime now, int seq) {
  final y = now.year.toString();
  final m = now.month.toString().padLeft(2, '0');
  final d = now.day.toString().padLeft(2, '0');
  return 'INV-$y$m$d-${seq.toString().padLeft(3, '0')}';
}

String _typeToDb(CatalogItemType t) => t.name;
CatalogItemType _typeFromDb(String s) => CatalogItemType.values.firstWhere(
      (e) => e.name == s,
      orElse: () => CatalogItemType.service,
    );

String _queueStatusToDb(QueueStatus s) => s.name;
QueueStatus _queueStatusFromDb(String s) => QueueStatus.values.firstWhere(
      (e) => e.name == s,
      orElse: () => QueueStatus.waiting,
    );

QueueSource _sourceFromDb(String s) =>
    s == 'app' ? QueueSource.app : QueueSource.walkinNoApp;

class InMemoryAutoPasRepository implements AutoPasRepository {
  InMemoryAutoPasRepository({AutoPasSnapshot? initial})
      : _state = initial ?? SeedData.initial();

  AutoPasSnapshot _state;
  int _seq = 1;

  @override
  Future<AutoPasSnapshot> loadAll() async => _state;

  @override
  Future<Customer> loginOrRegisterCustomer({
    required String name,
    required String phoneWa,
  }) async {
    final norm = normalizeWaNumber(phoneWa);
    if (!isValidWaNumber(norm)) {
      throw ArgumentError('Nomor WhatsApp tidak valid.');
    }
    final existing = _state.customerByWa(norm);
    if (existing != null) {
      final updated = existing.copyWith(
        hasAppAccount: true,
        name: name.trim().isNotEmpty ? name.trim() : existing.name,
      );
      _state = _state.copyWith(
        customers: [
          for (final c in _state.customers) c.id == existing.id ? updated : c,
        ],
      );
      return updated;
    }

    final created = Customer(
      id: _nextId('cust', _seq++),
      name: name.trim().isEmpty ? 'Pelanggan AutoPas' : name.trim(),
      phoneWa: norm,
      hasAppAccount: true,
    );
    _state = _state.copyWith(customers: [..._state.customers, created]);
    return created;
  }

  @override
  Future<Vehicle> addVehicle({
    required String customerId,
    required String plateNo,
    required String brand,
    required String model,
    required int year,
    required int odometerKm,
    String color = '',
  }) async {
    final vehicle = Vehicle(
      id: _nextId('veh', _seq++),
      customerId: customerId,
      plateNo: plateNo.trim().toUpperCase(),
      brand: brand.trim(),
      model: model.trim(),
      year: year,
      lastOdometerKm: odometerKm < 0 ? 0 : odometerKm,
      color: color.trim(),
    );
    _state = _state.copyWith(vehicles: [..._state.vehicles, vehicle]);
    return vehicle;
  }

  @override
  Future<Vehicle> updateOdometer({
    required String vehicleId,
    required int odometerKm,
  }) async {
    final current = _state.vehicleById(vehicleId);
    if (current == null) {
      throw StateError('Kendaraan tidak ditemukan.');
    }
    final err = validateOdometerInput(
      inputKm: odometerKm,
      lastOdometerKm: current.lastOdometerKm,
    );
    if (err != null) throw ArgumentError(err);

    final updated = current.copyWith(lastOdometerKm: odometerKm);
    _state = _state.copyWith(
      vehicles: [
        for (final v in _state.vehicles) v.id == vehicleId ? updated : v,
      ],
    );
    return updated;
  }

  @override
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
    final normWa = normalizeWaNumber(phoneWa);
    if (!isValidWaNumber(normWa)) {
      throw ArgumentError('Nomor WhatsApp tidak valid.');
    }
    var customer = _state.customerByWa(normWa);
    if (customer == null) {
      customer = Customer(
        id: _nextId('cust', _seq++),
        name: customerName.trim(),
        phoneWa: normWa,
        hasAppAccount: false,
      );
      _state = _state.copyWith(customers: [..._state.customers, customer]);
    }

    final normPlate = plateNo.trim().toUpperCase();
    Vehicle? vehicle;
    for (final v in _state.vehicles) {
      if (v.plateNo.toUpperCase() == normPlate) {
        vehicle = v;
        break;
      }
    }
    if (vehicle == null) {
      vehicle = Vehicle(
        id: _nextId('veh', _seq++),
        customerId: customer.id,
        plateNo: normPlate,
        brand: brand.trim().isEmpty ? 'Mobil' : brand.trim(),
        model: model.trim(),
        year: DateTime.now().year,
        lastOdometerKm: odometerKm < 0 ? 0 : odometerKm,
        color: '',
      );
      _state = _state.copyWith(vehicles: [..._state.vehicles, vehicle]);
    } else if (odometerKm > vehicle.lastOdometerKm) {
      final updatedVeh = vehicle.copyWith(lastOdometerKm: odometerKm);
      _state = _state.copyWith(
        vehicles: [
          for (final v in _state.vehicles) v.id == vehicle.id ? updatedVeh : v,
        ],
      );
      vehicle = updatedVeh;
    }

    final item = QueueItem(
      id: _nextId('q', _seq++),
      customerId: customer.id,
      vehicleId: vehicle.id,
      complaint: complaint.trim(),
      status: QueueStatus.waiting,
      source: QueueSource.walkinNoApp,
      sendWaReminder: sendWaReminder,
      createdAt: DateTime.now(),
    );
    _state = _state.copyWith(queue: [item, ..._state.queue]);
    return item;
  }

  @override
  Future<QueueItem> updateQueueStatus(
    String queueId,
    QueueStatus status,
  ) async {
    QueueItem? updated;
    final nextQueue = [
      for (final q in _state.queue)
        if (q.id == queueId) (updated = q.copyWith(status: status)) else q,
    ];
    if (updated == null) throw StateError('Antrian tidak ditemukan.');
    _state = _state.copyWith(queue: nextQueue);
    return updated;
  }

  @override
  Future<CatalogItem> saveCatalogItem(CatalogItem item) async {
    final idx = _state.catalog.indexWhere((c) => c.id == item.id);
    final sanitized = item.copyWith(
      name: item.name.trim(),
      sku: item.sku.trim().toUpperCase(),
      price: item.price < 0 ? 0 : item.price,
      stock: item.tracksStock ? (item.stock < 0 ? 0 : item.stock) : 0,
    );
    final List<CatalogItem> next = idx >= 0
        ? [
            for (var i = 0; i < _state.catalog.length; i++)
              i == idx ? sanitized : _state.catalog[i],
          ]
        : [sanitized, ..._state.catalog];
    _state = _state.copyWith(catalog: next);
    return sanitized;
  }

  @override
  Future<CatalogItem> adjustStock(String itemId, int delta) async {
    CatalogItem? updated;
    final next = [
      for (final c in _state.catalog)
        if (c.id == itemId)
          (updated = c.copyWith(stock: (c.stock + delta).clamp(0, 99999)))
        else
          c,
    ];
    if (updated == null) throw StateError('Item katalog tidak ditemukan.');
    _state = _state.copyWith(catalog: next);
    return updated;
  }

  @override
  Future<void> deleteCatalogItem(String itemId) async {
    if (!_state.catalog.any((c) => c.id == itemId)) {
      throw StateError('Item katalog tidak ditemukan.');
    }
    _state = _state.copyWith(
      catalog: _state.catalog.where((c) => c.id != itemId).toList(),
    );
  }

  @override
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
    DateTime? now,
  }) async {
    if (items.isEmpty) {
      throw ArgumentError('Keranjang tidak boleh kosong.');
    }
    final vehicle = _state.vehicleById(vehicleId);
    if (vehicle == null) throw StateError('Kendaraan tidak ditemukan.');
    final odoErr = validateOdometerInput(
      inputKm: odometerKm,
      lastOdometerKm: vehicle.lastOdometerKm,
    );
    if (odoErr != null) throw ArgumentError(odoErr);

    final subtotal = items.fold<int>(0, (s, i) => s + i.lineTotal);
    final total = computeFinalTotal(subtotal: subtotal, discount: discount);
    final effectiveCash =
        paymentMethod == PaymentMethod.cash ? cashReceived : total;
    final change =
        computeCashChange(total: total, cashReceived: effectiveCash);
    if (change == null) {
      throw ArgumentError('Uang tunai kurang dari total tagihan.');
    }

    final paidAt = now ?? DateTime.now();
    final oilItem = items.where((i) => i.type == CatalogItemType.oil).toList();
    final hasOil = oilItem.isNotEmpty;
    final chosenPreset = oilPreset ?? OilPreset.semiSynthetic;
    final nextKm = hasOil ? odometerKm + chosenPreset.intervalKm : null;
    final nextDate =
        hasOil ? addMonthsClamped(dateOnly(paidAt), chosenPreset.intervalMonths) : null;

    final tx = TransactionRecord(
      id: _nextId('tx', _seq++),
      invoiceNo: _formatInvoiceNo(paidAt, _state.transactions.length + 1),
      customerId: customerId,
      vehicleId: vehicleId,
      odometerKm: odometerKm,
      items: List.unmodifiable(items),
      subtotal: subtotal,
      discount: discount < 0 ? 0 : discount,
      total: total,
      paymentMethod: paymentMethod,
      cashReceived: effectiveCash,
      changeAmount: change,
      paidAt: paidAt,
      cashierName: cashierName,
      nextOilTargetKm: nextKm,
      nextOilTargetDate: nextDate,
    );

    final updatedCatalog = _state.catalog.map((c) {
      if (!c.tracksStock) return c;
      final sold = items
          .where((i) => i.catalogItemId == c.id)
          .fold<int>(0, (s, i) => s + i.qty);
      if (sold == 0) return c;
      return c.copyWith(stock: (c.stock - sold).clamp(0, 99999));
    }).toList();

    final updatedVehicles = [
      for (final v in _state.vehicles)
        v.id == vehicleId ? v.copyWith(lastOdometerKm: odometerKm) : v,
    ];

    final updatedQueue = [
      for (final q in _state.queue)
        if (queueId != null && q.id == queueId)
          q.copyWith(status: QueueStatus.done)
        else
          q,
    ];

    final updatedReminders = List<OilReminder>.from(_state.oilReminders);
    if (hasOil && nextKm != null && nextDate != null) {
      final reminder = OilReminder(
        vehicleId: vehicleId,
        oilName: oilItem.first.name,
        preset: chosenPreset,
        lastServiceDate: dateOnly(paidAt),
        lastServiceKm: odometerKm,
        targetKm: nextKm,
        targetDate: nextDate,
      );
      final idx = updatedReminders.indexWhere((r) => r.vehicleId == vehicleId);
      if (idx >= 0) {
        updatedReminders[idx] = reminder;
      } else {
        updatedReminders.add(reminder);
      }
    }

    _state = _state.copyWith(
      catalog: updatedCatalog,
      vehicles: updatedVehicles,
      queue: updatedQueue,
      oilReminders: updatedReminders,
      transactions: [tx, ..._state.transactions],
    );
    return tx;
  }
}

class SupabaseAutoPasRepository implements AutoPasRepository {
  SupabaseAutoPasRepository(this._client);

  final SupabaseClient _client;
  int _seq = 1;

  @override
  Future<AutoPasSnapshot> loadAll() async {
    final results = await Future.wait([
      _client.from('customers').select(),
      _client.from('vehicles').select(),
      _client.from('oil_reminders').select(),
      _client.from('catalog_items').select(),
      _client.from('queue_items').select().order('created_at', ascending: false),
      _client
          .from('transactions')
          .select('*, transaction_items(*)')
          .order('paid_at', ascending: false),
    ]);

    return AutoPasSnapshot(
      customers: (results[0] as List)
          .map((e) => Customer(
                id: e['id'] as String,
                name: e['name'] as String,
                phoneWa: e['phone_wa'] as String,
                hasAppAccount: e['has_app_account'] as bool? ?? false,
                notes: e['notes'] as String? ?? '',
              ))
          .toList(),
      vehicles: (results[1] as List)
          .map((e) => Vehicle(
                id: e['id'] as String,
                customerId: e['customer_id'] as String,
                plateNo: e['plate_no'] as String,
                brand: e['brand'] as String,
                model: e['model'] as String,
                year: e['year'] as int,
                lastOdometerKm: e['last_odometer_km'] as int,
                color: e['color'] as String? ?? '',
              ))
          .toList(),
      oilReminders: (results[2] as List)
          .map((e) => OilReminder(
                vehicleId: e['vehicle_id'] as String,
                oilName: e['oil_name'] as String,
                preset: OilPreset.fromId(e['preset_id'] as String?),
                lastServiceDate: DateTime.parse(e['last_service_date'] as String),
                lastServiceKm: e['last_service_km'] as int,
                targetKm: e['target_km'] as int,
                targetDate: DateTime.parse(e['target_date'] as String),
              ))
          .toList(),
      catalog: (results[3] as List)
          .map((e) => CatalogItem(
                id: e['id'] as String,
                sku: e['sku'] as String,
                name: e['name'] as String,
                type: _typeFromDb(e['type'] as String),
                price: e['price'] as int,
                stock: e['stock'] as int? ?? 0,
                durationMin: e['duration_min'] as int? ?? 0,
                defaultOilPreset: e['default_oil_preset'] == null
                    ? null
                    : OilPreset.fromId(e['default_oil_preset'] as String?),
                isActive: e['is_active'] as bool? ?? true,
              ))
          .toList(),
      queue: (results[4] as List)
          .map((e) => QueueItem(
                id: e['id'] as String,
                customerId: e['customer_id'] as String,
                vehicleId: e['vehicle_id'] as String,
                complaint: e['complaint'] as String? ?? '',
                status: _queueStatusFromDb(e['status'] as String),
                source: _sourceFromDb(e['source'] as String),
                sendWaReminder: e['send_wa_reminder'] as bool? ?? true,
                createdAt: DateTime.parse(e['created_at'] as String),
              ))
          .toList(),
      transactions: (results[5] as List).map((e) {
        final rawItems = (e['transaction_items'] as List?) ?? const [];
        return TransactionRecord(
          id: e['id'] as String,
          invoiceNo: e['invoice_no'] as String,
          customerId: e['customer_id'] as String,
          vehicleId: e['vehicle_id'] as String,
          odometerKm: e['odometer_km'] as int,
          items: rawItems
              .map((it) => TransactionItem(
                    catalogItemId: it['catalog_item_id'] as String,
                    name: it['name'] as String,
                    type: _typeFromDb(it['type'] as String),
                    unitPrice: it['unit_price'] as int,
                    qty: it['qty'] as int,
                  ))
              .toList(),
          subtotal: e['subtotal'] as int,
          discount: e['discount'] as int,
          total: e['total'] as int,
          paymentMethod:
              e['payment_method'] == 'qris' ? PaymentMethod.qris : PaymentMethod.cash,
          cashReceived: e['cash_received'] as int,
          changeAmount: e['change_amount'] as int,
          paidAt: DateTime.parse(e['paid_at'] as String),
          cashierName: e['cashier_name'] as String,
          nextOilTargetKm: e['next_oil_target_km'] as int?,
          nextOilTargetDate: e['next_oil_target_date'] == null
              ? null
              : DateTime.parse(e['next_oil_target_date'] as String),
        );
      }).toList(),
    );
  }

  @override
  Future<Customer> loginOrRegisterCustomer({
    required String name,
    required String phoneWa,
  }) async {
    final norm = normalizeWaNumber(phoneWa);
    if (!isValidWaNumber(norm)) throw ArgumentError('Nomor WhatsApp tidak valid.');
    final existing = await _client
        .from('customers')
        .select()
        .eq('phone_wa', norm)
        .maybeSingle();
    if (existing != null) {
      final updated = await _client
          .from('customers')
          .update({
            'has_app_account': true,
            if (name.trim().isNotEmpty) 'name': name.trim(),
          })
          .eq('id', existing['id'] as String)
          .select()
          .single();
      return Customer(
        id: updated['id'] as String,
        name: updated['name'] as String,
        phoneWa: updated['phone_wa'] as String,
        hasAppAccount: true,
        notes: updated['notes'] as String? ?? '',
      );
    }
    final id = _nextId('cust', _seq++);
    final row = await _client
        .from('customers')
        .insert({
          'id': id,
          'name': name.trim().isEmpty ? 'Pelanggan AutoPas' : name.trim(),
          'phone_wa': norm,
          'has_app_account': true,
        })
        .select()
        .single();
    return Customer(
      id: row['id'] as String,
      name: row['name'] as String,
      phoneWa: row['phone_wa'] as String,
      hasAppAccount: true,
    );
  }

  @override
  Future<Vehicle> addVehicle({
    required String customerId,
    required String plateNo,
    required String brand,
    required String model,
    required int year,
    required int odometerKm,
    String color = '',
  }) async {
    final id = _nextId('veh', _seq++);
    final row = await _client
        .from('vehicles')
        .insert({
          'id': id,
          'customer_id': customerId,
          'plate_no': plateNo.trim().toUpperCase(),
          'brand': brand.trim(),
          'model': model.trim(),
          'year': year,
          'last_odometer_km': odometerKm < 0 ? 0 : odometerKm,
          'color': color.trim(),
        })
        .select()
        .single();
    return Vehicle(
      id: row['id'] as String,
      customerId: row['customer_id'] as String,
      plateNo: row['plate_no'] as String,
      brand: row['brand'] as String,
      model: row['model'] as String,
      year: row['year'] as int,
      lastOdometerKm: row['last_odometer_km'] as int,
      color: row['color'] as String? ?? '',
    );
  }

  @override
  Future<Vehicle> updateOdometer({
    required String vehicleId,
    required int odometerKm,
  }) async {
    final current =
        await _client.from('vehicles').select().eq('id', vehicleId).single();
    final err = validateOdometerInput(
      inputKm: odometerKm,
      lastOdometerKm: current['last_odometer_km'] as int,
    );
    if (err != null) throw ArgumentError(err);
    final row = await _client
        .from('vehicles')
        .update({'last_odometer_km': odometerKm})
        .eq('id', vehicleId)
        .select()
        .single();
    return Vehicle(
      id: row['id'] as String,
      customerId: row['customer_id'] as String,
      plateNo: row['plate_no'] as String,
      brand: row['brand'] as String,
      model: row['model'] as String,
      year: row['year'] as int,
      lastOdometerKm: row['last_odometer_km'] as int,
      color: row['color'] as String? ?? '',
    );
  }

  @override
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
    final normWa = normalizeWaNumber(phoneWa);
    if (!isValidWaNumber(normWa)) throw ArgumentError('Nomor WhatsApp tidak valid.');
    var cust = await _client
        .from('customers')
        .select()
        .eq('phone_wa', normWa)
        .maybeSingle();
    cust ??= await _client
        .from('customers')
        .insert({
          'id': _nextId('cust', _seq++),
          'name': customerName.trim(),
          'phone_wa': normWa,
          'has_app_account': false,
        })
        .select()
        .single();

    final normPlate = plateNo.trim().toUpperCase();
    var veh = await _client
        .from('vehicles')
        .select()
        .eq('plate_no', normPlate)
        .maybeSingle();
    veh ??= await _client
        .from('vehicles')
        .insert({
          'id': _nextId('veh', _seq++),
          'customer_id': cust['id'],
          'plate_no': normPlate,
          'brand': brand.trim().isEmpty ? 'Mobil' : brand.trim(),
          'model': model.trim(),
          'year': DateTime.now().year,
          'last_odometer_km': odometerKm < 0 ? 0 : odometerKm,
        })
        .select()
        .single();

    final row = await _client
        .from('queue_items')
        .insert({
          'id': _nextId('q', _seq++),
          'customer_id': cust['id'],
          'vehicle_id': veh['id'],
          'complaint': complaint.trim(),
          'status': 'waiting',
          'source': 'walkin_no_app',
          'send_wa_reminder': sendWaReminder,
        })
        .select()
        .single();
    return QueueItem(
      id: row['id'] as String,
      customerId: row['customer_id'] as String,
      vehicleId: row['vehicle_id'] as String,
      complaint: row['complaint'] as String? ?? '',
      status: QueueStatus.waiting,
      source: QueueSource.walkinNoApp,
      sendWaReminder: row['send_wa_reminder'] as bool? ?? true,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  @override
  Future<QueueItem> updateQueueStatus(
    String queueId,
    QueueStatus status,
  ) async {
    final row = await _client
        .from('queue_items')
        .update({'status': _queueStatusToDb(status)})
        .eq('id', queueId)
        .select()
        .single();
    return QueueItem(
      id: row['id'] as String,
      customerId: row['customer_id'] as String,
      vehicleId: row['vehicle_id'] as String,
      complaint: row['complaint'] as String? ?? '',
      status: _queueStatusFromDb(row['status'] as String),
      source: _sourceFromDb(row['source'] as String),
      sendWaReminder: row['send_wa_reminder'] as bool? ?? true,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  @override
  Future<CatalogItem> saveCatalogItem(CatalogItem item) async {
    final row = await _client
        .from('catalog_items')
        .upsert({
          'id': item.id,
          'sku': item.sku.trim().toUpperCase(),
          'name': item.name.trim(),
          'type': _typeToDb(item.type),
          'price': item.price < 0 ? 0 : item.price,
          'stock': item.tracksStock ? (item.stock < 0 ? 0 : item.stock) : 0,
          'duration_min': item.durationMin,
          'default_oil_preset': item.defaultOilPreset?.id,
          'is_active': item.isActive,
        })
        .select()
        .single();
    return CatalogItem(
      id: row['id'] as String,
      sku: row['sku'] as String,
      name: row['name'] as String,
      type: _typeFromDb(row['type'] as String),
      price: row['price'] as int,
      stock: row['stock'] as int? ?? 0,
      durationMin: row['duration_min'] as int? ?? 0,
      defaultOilPreset: row['default_oil_preset'] == null
          ? null
          : OilPreset.fromId(row['default_oil_preset'] as String?),
      isActive: row['is_active'] as bool? ?? true,
    );
  }

  @override
  Future<CatalogItem> adjustStock(String itemId, int delta) async {
    final current =
        await _client.from('catalog_items').select().eq('id', itemId).single();
    final nextStock = ((current['stock'] as int? ?? 0) + delta).clamp(0, 99999);
    final row = await _client
        .from('catalog_items')
        .update({'stock': nextStock})
        .eq('id', itemId)
        .select()
        .single();
    return CatalogItem(
      id: row['id'] as String,
      sku: row['sku'] as String,
      name: row['name'] as String,
      type: _typeFromDb(row['type'] as String),
      price: row['price'] as int,
      stock: row['stock'] as int? ?? 0,
      durationMin: row['duration_min'] as int? ?? 0,
      defaultOilPreset: row['default_oil_preset'] == null
          ? null
          : OilPreset.fromId(row['default_oil_preset'] as String?),
      isActive: row['is_active'] as bool? ?? true,
    );
  }

  @override
  Future<void> deleteCatalogItem(String itemId) async {
    try {
      await _client.from('catalog_items').delete().eq('id', itemId);
    } on PostgrestException catch (e) {
      // shortcut: FK-referenced items deactivate instead of hard-delete to preserve receipt history
      if (e.code == '23503') {
        await _client
            .from('catalog_items')
            .update({'is_active': false})
            .eq('id', itemId);
      } else {
        rethrow;
      }
    }
  }

  @override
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
    DateTime? now,
  }) async {
    final paidAt = now ?? DateTime.now();
    final hasOil = items.any((i) => i.type == CatalogItemType.oil);
    final chosenPreset = oilPreset ?? OilPreset.semiSynthetic;
    final nextKm = hasOil ? odometerKm + chosenPreset.intervalKm : null;
    final nextDate =
        hasOil ? addMonthsClamped(dateOnly(paidAt), chosenPreset.intervalMonths) : null;
    final id = _nextId('tx', _seq++);
    final invoiceNo = _formatInvoiceNo(paidAt, _seq);
    final subtotal = items.fold<int>(0, (s, i) => s + i.lineTotal);
    final total = computeFinalTotal(subtotal: subtotal, discount: discount);
    final effectiveCash =
        paymentMethod == PaymentMethod.cash ? cashReceived : total;
    final change =
        computeCashChange(total: total, cashReceived: effectiveCash);
    if (change == null) {
      throw ArgumentError('Uang tunai kurang dari total tagihan.');
    }

    await _client.rpc('complete_pos_transaction', params: {
      'p_id': id,
      'p_invoice_no': invoiceNo,
      'p_customer_id': customerId,
      'p_vehicle_id': vehicleId,
      'p_queue_id': queueId,
      'p_odometer_km': odometerKm,
      'p_discount': discount < 0 ? 0 : discount,
      'p_payment_method': paymentMethod.name,
      'p_cash_received': effectiveCash,
      'p_cashier_name': cashierName,
      'p_oil_preset_id': chosenPreset.id,
      'p_next_oil_target_km': nextKm,
      'p_next_oil_target_date': nextDate?.toIso8601String().split('T').first,
      'p_items': [
        for (final it in items)
          {
            'catalog_item_id': it.catalogItemId,
            'name': it.name,
            'type': _typeToDb(it.type),
            'unit_price': it.unitPrice,
            'qty': it.qty,
          },
      ],
    });

    return TransactionRecord(
      id: id,
      invoiceNo: invoiceNo,
      customerId: customerId,
      vehicleId: vehicleId,
      odometerKm: odometerKm,
      items: List.unmodifiable(items),
      subtotal: subtotal,
      discount: discount < 0 ? 0 : discount,
      total: total,
      paymentMethod: paymentMethod,
      cashReceived: effectiveCash,
      changeAmount: change,
      paidAt: paidAt,
      cashierName: cashierName,
      nextOilTargetKm: nextKm,
      nextOilTargetDate: nextDate,
    );
  }
}
