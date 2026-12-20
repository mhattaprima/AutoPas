enum CatalogItemType { service, oil, part }

enum QueueStatus { waiting, working, done }

enum QueueSource { walkinNoApp, app }

enum PaymentMethod { cash, qris }

enum OilStatus { safe, warn, overdue }

enum OilPreset {
  semiSynthetic(
    id: 'semi',
    label: 'Semi-Sintetik / Mineral',
    shortLabel: '5.000 km / 6 bln',
    intervalKm: 5000,
    intervalMonths: 6,
  ),
  fullSynthetic(
    id: 'full',
    label: 'Full Sintetik',
    shortLabel: '10.000 km / 12 bln',
    intervalKm: 10000,
    intervalMonths: 12,
  );

  const OilPreset({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.intervalKm,
    required this.intervalMonths,
  });

  final String id;
  final String label;
  final String shortLabel;
  final int intervalKm;
  final int intervalMonths;

  static OilPreset fromId(String? id) =>
      id == 'full' ? OilPreset.fullSynthetic : OilPreset.semiSynthetic;
}

class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.phoneWa,
    required this.hasAppAccount,
    this.notes = '',
  });

  final String id;
  final String name;
  final String phoneWa; // Normalized 628...
  final bool hasAppAccount;
  final String notes;

  Customer copyWith({
    String? name,
    String? phoneWa,
    bool? hasAppAccount,
    String? notes,
  }) =>
      Customer(
        id: id,
        name: name ?? this.name,
        phoneWa: phoneWa ?? this.phoneWa,
        hasAppAccount: hasAppAccount ?? this.hasAppAccount,
        notes: notes ?? this.notes,
      );
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.customerId,
    required this.plateNo,
    required this.brand,
    required this.model,
    required this.year,
    required this.lastOdometerKm,
    required this.color,
  });

  final String id;
  final String customerId;
  final String plateNo;
  final String brand;
  final String model;
  final int year;
  final int lastOdometerKm;
  final String color;

  String get displayName => '$brand $model'.trim();

  Vehicle copyWith({
    String? plateNo,
    String? brand,
    String? model,
    int? year,
    int? lastOdometerKm,
    String? color,
  }) =>
      Vehicle(
        id: id,
        customerId: customerId,
        plateNo: plateNo ?? this.plateNo,
        brand: brand ?? this.brand,
        model: model ?? this.model,
        year: year ?? this.year,
        lastOdometerKm: lastOdometerKm ?? this.lastOdometerKm,
        color: color ?? this.color,
      );
}

class OilReminder {
  const OilReminder({
    required this.vehicleId,
    required this.oilName,
    required this.preset,
    required this.lastServiceDate,
    required this.lastServiceKm,
    required this.targetKm,
    required this.targetDate,
  });

  final String vehicleId;
  final String oilName;
  final OilPreset preset;
  final DateTime lastServiceDate;
  final int lastServiceKm;
  final int targetKm;
  final DateTime targetDate;
}

class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.sku,
    required this.name,
    required this.type,
    required this.price,
    this.stock = 0,
    this.durationMin = 0,
    this.defaultOilPreset,
    this.isActive = true,
  });

  final String id;
  final String sku;
  final String name;
  final CatalogItemType type;
  final int price;
  final int stock;
  final int durationMin;
  final OilPreset? defaultOilPreset;
  final bool isActive;

  bool get tracksStock => type != CatalogItemType.service;
  bool get isLowStock => tracksStock && stock <= 5;

  CatalogItem copyWith({
    String? sku,
    String? name,
    CatalogItemType? type,
    int? price,
    int? stock,
    int? durationMin,
    OilPreset? defaultOilPreset,
    bool? isActive,
  }) =>
      CatalogItem(
        id: id,
        sku: sku ?? this.sku,
        name: name ?? this.name,
        type: type ?? this.type,
        price: price ?? this.price,
        stock: stock ?? this.stock,
        durationMin: durationMin ?? this.durationMin,
        defaultOilPreset: defaultOilPreset ?? this.defaultOilPreset,
        isActive: isActive ?? this.isActive,
      );
}

class QueueItem {
  const QueueItem({
    required this.id,
    required this.customerId,
    required this.vehicleId,
    required this.complaint,
    required this.status,
    required this.source,
    required this.sendWaReminder,
    required this.createdAt,
  });

  final String id;
  final String customerId;
  final String vehicleId;
  final String complaint;
  final QueueStatus status;
  final QueueSource source;
  final bool sendWaReminder;
  final DateTime createdAt;

  QueueItem copyWith({QueueStatus? status, String? complaint}) => QueueItem(
        id: id,
        customerId: customerId,
        vehicleId: vehicleId,
        complaint: complaint ?? this.complaint,
        status: status ?? this.status,
        source: source,
        sendWaReminder: sendWaReminder,
        createdAt: createdAt,
      );
}

class TransactionItem {
  const TransactionItem({
    required this.catalogItemId,
    required this.name,
    required this.type,
    required this.unitPrice,
    required this.qty,
  });

  final String catalogItemId;
  final String name;
  final CatalogItemType type;
  final int unitPrice;
  final int qty;

  int get lineTotal => unitPrice * qty;
}

class TransactionRecord {
  const TransactionRecord({
    required this.id,
    required this.invoiceNo,
    required this.customerId,
    required this.vehicleId,
    required this.odometerKm,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    required this.cashReceived,
    required this.changeAmount,
    required this.paidAt,
    required this.cashierName,
    this.nextOilTargetKm,
    this.nextOilTargetDate,
  });

  final String id;
  final String invoiceNo;
  final String customerId;
  final String vehicleId;
  final int odometerKm;
  final List<TransactionItem> items;
  final int subtotal;
  final int discount;
  final int total;
  final PaymentMethod paymentMethod;
  final int cashReceived;
  final int changeAmount;
  final DateTime paidAt;
  final String cashierName;
  final int? nextOilTargetKm;
  final DateTime? nextOilTargetDate;

  bool get includesOil => items.any((i) => i.type == CatalogItemType.oil);
}
