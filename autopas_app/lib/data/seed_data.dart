import 'models.dart';
import 'oil_logic.dart';

class AutoPasSnapshot {
  const AutoPasSnapshot({
    required this.customers,
    required this.vehicles,
    required this.oilReminders,
    required this.catalog,
    required this.queue,
    required this.transactions,
  });

  final List<Customer> customers;
  final List<Vehicle> vehicles;
  final List<OilReminder> oilReminders;
  final List<CatalogItem> catalog;
  final List<QueueItem> queue;
  final List<TransactionRecord> transactions;

  AutoPasSnapshot copyWith({
    List<Customer>? customers,
    List<Vehicle>? vehicles,
    List<OilReminder>? oilReminders,
    List<CatalogItem>? catalog,
    List<QueueItem>? queue,
    List<TransactionRecord>? transactions,
  }) =>
      AutoPasSnapshot(
        customers: customers ?? this.customers,
        vehicles: vehicles ?? this.vehicles,
        oilReminders: oilReminders ?? this.oilReminders,
        catalog: catalog ?? this.catalog,
        queue: queue ?? this.queue,
        transactions: transactions ?? this.transactions,
      );

  Customer? customerById(String id) {
    for (final c in customers) {
      if (c.id == id) return c;
    }
    return null;
  }

  Customer? customerByWa(String normalizedWa) {
    for (final c in customers) {
      if (c.phoneWa == normalizedWa) return c;
    }
    return null;
  }

  Vehicle? vehicleById(String id) {
    for (final v in vehicles) {
      if (v.id == id) return v;
    }
    return null;
  }

  List<Vehicle> vehiclesForCustomer(String customerId) =>
      vehicles.where((v) => v.customerId == customerId).toList();

  OilReminder? reminderForVehicle(String vehicleId) {
    for (final r in oilReminders) {
      if (r.vehicleId == vehicleId) return r;
    }
    return null;
  }
}

class SeedData {
  static AutoPasSnapshot initial({DateTime? now}) {
    final ref = now ?? DateTime.now();
    final today = dateOnly(ref);

    final customers = [
      const Customer(
        id: 'cust-budi',
        name: 'Budi Santoso',
        phoneWa: '6281234567890',
        hasAppAccount: true,
        notes: 'Pelanggan tetap Teaching Factory',
      ),
      const Customer(
        id: 'cust-hendra',
        name: 'Hendra Wijaya',
        phoneWa: '6281355214400',
        hasAppAccount: true,
      ),
      const Customer(
        id: 'cust-agus',
        name: 'Agus Salim',
        phoneWa: '6285299101212',
        hasAppAccount: true,
      ),
      const Customer(
        id: 'cust-slamet',
        name: 'Pak Slamet Riyadi',
        phoneWa: '6282144021988',
        hasAppAccount: false,
        notes: 'Walk-in tanpa aplikasi, kirim nota via WA',
      ),
    ];

    final vehicles = [
      const Vehicle(
        id: 'veh-avanza',
        customerId: 'cust-budi',
        plateNo: 'N 1428 YF',
        brand: 'Toyota',
        model: 'Avanza 1.5 G AT',
        year: 2021,
        lastOdometerKm: 64550,
        color: 'Putih',
      ),
      const Vehicle(
        id: 'veh-brio',
        customerId: 'cust-budi',
        plateNo: 'N 1752 YB',
        brand: 'Honda',
        model: 'Brio Satya E MT',
        year: 2022,
        lastOdometerKm: 31200,
        color: 'Merah',
      ),
      const Vehicle(
        id: 'veh-xpander',
        customerId: 'cust-hendra',
        plateNo: 'N 1089 YZ',
        brand: 'Mitsubishi',
        model: 'Xpander Ultimate',
        year: 2020,
        lastOdometerKm: 58320,
        color: 'Hitam',
      ),
      const Vehicle(
        id: 'veh-innova',
        customerId: 'cust-agus',
        plateNo: 'N 1190 ZA',
        brand: 'Toyota',
        model: 'Innova Reborn 2.4 G',
        year: 2021,
        lastOdometerKm: 74900,
        color: 'Silver',
      ),
      const Vehicle(
        id: 'veh-xenia',
        customerId: 'cust-slamet',
        plateNo: 'N 1604 YK',
        brand: 'Daihatsu',
        model: 'Xenia 1.3 R MT',
        year: 2019,
        lastOdometerKm: 52100,
        color: 'Abu-abu',
      ),
    ];

    final oilReminders = [
      OilReminder(
        vehicleId: 'veh-avanza',
        oilName: 'Fastron Techno 10W-40',
        preset: OilPreset.semiSynthetic,
        lastServiceDate: today.subtract(const Duration(days: 135)),
        lastServiceKm: 60000,
        targetKm: 65000,
        targetDate: today.add(const Duration(days: 45)),
      ),
      OilReminder(
        vehicleId: 'veh-brio',
        oilName: 'Castrol Magnatec 0W-20',
        preset: OilPreset.fullSynthetic,
        lastServiceDate: today.subtract(const Duration(days: 65)),
        lastServiceKm: 30000,
        targetKm: 40000,
        targetDate: today.add(const Duration(days: 300)),
      ),
      OilReminder(
        vehicleId: 'veh-xpander',
        oilName: 'Fastron Techno 10W-40',
        preset: OilPreset.semiSynthetic,
        lastServiceDate: today.subtract(const Duration(days: 192)),
        lastServiceKm: 53000,
        targetKm: 58000,
        targetDate: today.subtract(const Duration(days: 12)),
      ),
      OilReminder(
        vehicleId: 'veh-innova',
        oilName: 'Castrol Magnatec 0W-20',
        preset: OilPreset.fullSynthetic,
        lastServiceDate: today.subtract(const Duration(days: 345)),
        lastServiceKm: 65000,
        targetKm: 75000,
        targetDate: today.add(const Duration(days: 20)),
      ),
      OilReminder(
        vehicleId: 'veh-xenia',
        oilName: 'Fastron Techno 10W-40',
        preset: OilPreset.semiSynthetic,
        lastServiceDate: today,
        lastServiceKm: 52100,
        targetKm: 57100,
        targetDate: addMonthsClamped(today, 6),
      ),
    ];

    const catalog = [
      CatalogItem(
        id: 'svc-oil',
        sku: 'SVC-OL-01',
        name: 'Jasa Ganti Oli',
        type: CatalogItemType.service,
        price: 65000,
        durationMin: 30,
      ),
      CatalogItem(
        id: 'svc-tuneup',
        sku: 'SVC-TU-01',
        name: 'Tune-Up Injeksi',
        type: CatalogItemType.service,
        price: 185000,
        durationMin: 60,
      ),
      CatalogItem(
        id: 'svc-brake',
        sku: 'SVC-RM-01',
        name: 'Servis Rem 4 Roda',
        type: CatalogItemType.service,
        price: 150000,
        durationMin: 45,
      ),
      CatalogItem(
        id: 'svc-ac',
        sku: 'SVC-AC-01',
        name: 'Servis & Cek AC',
        type: CatalogItemType.service,
        price: 140000,
        durationMin: 45,
      ),
      CatalogItem(
        id: 'svc-elec',
        sku: 'SVC-EL-01',
        name: 'Cek Kelistrikan & Aki',
        type: CatalogItemType.service,
        price: 75000,
        durationMin: 25,
      ),
      CatalogItem(
        id: 'svc-balance',
        sku: 'SVC-BL-01',
        name: 'Balancing 2 Roda',
        type: CatalogItemType.service,
        price: 60000,
        durationMin: 20,
      ),
      CatalogItem(
        id: 'oil-fastron',
        sku: 'OIL-FT-1040',
        name: 'Fastron Techno 10W-40',
        type: CatalogItemType.oil,
        price: 235000,
        stock: 14,
        defaultOilPreset: OilPreset.semiSynthetic,
      ),
      CatalogItem(
        id: 'oil-castrol',
        sku: 'OIL-CM-0020',
        name: 'Castrol Magnatec 0W-20',
        type: CatalogItemType.oil,
        price: 420000,
        stock: 8,
        defaultOilPreset: OilPreset.fullSynthetic,
      ),
      CatalogItem(
        id: 'part-filter',
        sku: 'PRT-FO-TYT',
        name: 'Filter Oli Toyota Original',
        type: CatalogItemType.part,
        price: 45000,
        stock: 3,
      ),
      CatalogItem(
        id: 'part-busi',
        sku: 'PRT-BS-04',
        name: 'Busi Iridium (Set 4)',
        type: CatalogItemType.part,
        price: 95000,
        stock: 10,
      ),
      CatalogItem(
        id: 'part-brakefluid',
        sku: 'PRT-MR-04',
        name: 'Minyak Rem DOT-4',
        type: CatalogItemType.part,
        price: 45000,
        stock: 7,
      ),
    ];

    final queue = [
      QueueItem(
        id: 'q-1',
        customerId: 'cust-budi',
        vehicleId: 'veh-avanza',
        complaint: 'Ganti oli berkala & cek filter oli',
        status: QueueStatus.waiting,
        source: QueueSource.app,
        sendWaReminder: true,
        createdAt: today.add(const Duration(hours: 8, minutes: 15)),
      ),
      QueueItem(
        id: 'q-2',
        customerId: 'cust-hendra',
        vehicleId: 'veh-xpander',
        complaint: 'Oli lewat jadwal 320 km, cek bunyi mesin',
        status: QueueStatus.working,
        source: QueueSource.walkinNoApp,
        sendWaReminder: true,
        createdAt: today.add(const Duration(hours: 8, minutes: 40)),
      ),
      QueueItem(
        id: 'q-3',
        customerId: 'cust-agus',
        vehicleId: 'veh-innova',
        complaint: 'Tune-up ringan & cek rem depan',
        status: QueueStatus.waiting,
        source: QueueSource.app,
        sendWaReminder: true,
        createdAt: today.add(const Duration(hours: 9, minutes: 10)),
      ),
      QueueItem(
        id: 'q-4',
        customerId: 'cust-slamet',
        vehicleId: 'veh-xenia',
        complaint: 'Ganti oli Fastron Techno (tanpa aplikasi)',
        status: QueueStatus.done,
        source: QueueSource.walkinNoApp,
        sendWaReminder: true,
        createdAt: today.add(const Duration(hours: 7, minutes: 55)),
      ),
    ];

    final transactions = [
      TransactionRecord(
        id: 'tx-1',
        invoiceNo: 'INV-20261220-001',
        customerId: 'cust-budi',
        vehicleId: 'veh-brio',
        odometerKm: 30000,
        items: const [
          TransactionItem(
            catalogItemId: 'oil-castrol',
            name: 'Castrol Magnatec 0W-20',
            type: CatalogItemType.oil,
            unitPrice: 420000,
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
        subtotal: 530000,
        discount: 0,
        total: 530000,
        paymentMethod: PaymentMethod.qris,
        cashReceived: 530000,
        changeAmount: 0,
        paidAt: today.add(const Duration(hours: 8, minutes: 30)),
        cashierName: 'Rizky Pratama',
        nextOilTargetKm: 40000,
        nextOilTargetDate: addMonthsClamped(today, 12),
      ),
      TransactionRecord(
        id: 'tx-2',
        invoiceNo: 'INV-20261220-002',
        customerId: 'cust-hendra',
        vehicleId: 'veh-xpander',
        odometerKm: 58320,
        items: const [
          TransactionItem(
            catalogItemId: 'svc-brake',
            name: 'Servis Rem 4 Roda',
            type: CatalogItemType.service,
            unitPrice: 150000,
            qty: 1,
          ),
          TransactionItem(
            catalogItemId: 'part-brakefluid',
            name: 'Minyak Rem DOT-4',
            type: CatalogItemType.part,
            unitPrice: 45000,
            qty: 1,
          ),
        ],
        subtotal: 195000,
        discount: 0,
        total: 195000,
        paymentMethod: PaymentMethod.cash,
        cashReceived: 200000,
        changeAmount: 5000,
        paidAt: today.add(const Duration(hours: 9, minutes: 15)),
        cashierName: 'Rizky Pratama',
      ),
      TransactionRecord(
        id: 'tx-3',
        invoiceNo: 'INV-20261220-003',
        customerId: 'cust-agus',
        vehicleId: 'veh-innova',
        odometerKm: 74900,
        items: const [
          TransactionItem(
            catalogItemId: 'svc-tuneup',
            name: 'Tune-Up Injeksi',
            type: CatalogItemType.service,
            unitPrice: 185000,
            qty: 1,
          ),
          TransactionItem(
            catalogItemId: 'part-busi',
            name: 'Busi Iridium (Set 4)',
            type: CatalogItemType.part,
            unitPrice: 95000,
            qty: 1,
          ),
        ],
        subtotal: 280000,
        discount: 0,
        total: 280000,
        paymentMethod: PaymentMethod.qris,
        cashReceived: 280000,
        changeAmount: 0,
        paidAt: today.add(const Duration(hours: 9, minutes: 55)),
        cashierName: 'Rizky Pratama',
      ),
      TransactionRecord(
        id: 'tx-4',
        invoiceNo: 'INV-20261220-004',
        customerId: 'cust-slamet',
        vehicleId: 'veh-xenia',
        odometerKm: 52100,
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
        subtotal: 345000,
        discount: 0,
        total: 345000,
        paymentMethod: PaymentMethod.cash,
        cashReceived: 350000,
        changeAmount: 5000,
        paidAt: today.add(const Duration(hours: 10, minutes: 20)),
        cashierName: 'Rizky Pratama',
        nextOilTargetKm: 57100,
        nextOilTargetDate: addMonthsClamped(today, 6),
      ),
      TransactionRecord(
        id: 'tx-5',
        invoiceNo: 'INV-20261220-005',
        customerId: 'cust-budi',
        vehicleId: 'veh-avanza',
        odometerKm: 64550,
        items: const [
          TransactionItem(
            catalogItemId: 'svc-elec',
            name: 'Cek Kelistrikan & Aki',
            type: CatalogItemType.service,
            unitPrice: 75000,
            qty: 1,
          ),
          TransactionItem(
            catalogItemId: 'svc-balance',
            name: 'Balancing 2 Roda',
            type: CatalogItemType.service,
            unitPrice: 60000,
            qty: 1,
          ),
        ],
        subtotal: 135000,
        discount: 0,
        total: 135000,
        paymentMethod: PaymentMethod.cash,
        cashReceived: 150000,
        changeAmount: 15000,
        paidAt: today.add(const Duration(hours: 11, minutes: 5)),
        cashierName: 'Rizky Pratama',
      ),
    ];

    return AutoPasSnapshot(
      customers: customers,
      vehicles: vehicles,
      oilReminders: oilReminders,
      catalog: catalog,
      queue: queue,
      transactions: transactions,
    );
  }
}
