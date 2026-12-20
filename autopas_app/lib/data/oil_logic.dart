import 'models.dart';

class OilEvaluation {
  const OilEvaluation({
    required this.status,
    required this.remainingKm,
    required this.remainingDays,
    required this.distanceProgress,
    required this.timeProgress,
    required this.label,
  });

  final OilStatus status;
  final int remainingKm;
  final int remainingDays;
  final double distanceProgress;
  final double timeProgress;
  final String label;
}

DateTime addMonthsClamped(DateTime date, int months) {
  final totalMonths = (date.year * 12 + (date.month - 1)) + months;
  final targetYear = totalMonths ~/ 12;
  final targetMonth = (totalMonths % 12) + 1;
  final lastDayOfMonth = DateTime(targetYear, targetMonth + 1, 0).day;
  final day = date.day > lastDayOfMonth ? lastDayOfMonth : date.day;
  return DateTime(targetYear, targetMonth, day);
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

OilEvaluation evaluateOilReminder({
  required OilReminder reminder,
  required int currentOdometerKm,
  required DateTime today,
}) {
  final remainingKm = reminder.targetKm - currentOdometerKm;
  final remainingDays =
      dateOnly(reminder.targetDate).difference(dateOnly(today)).inDays;

  final totalKm = (reminder.targetKm - reminder.lastServiceKm).clamp(1, 1000000);
  final totalDays = dateOnly(reminder.targetDate)
      .difference(dateOnly(reminder.lastServiceDate))
      .inDays
      .clamp(1, 3650);

  final distProgress =
      ((currentOdometerKm - reminder.lastServiceKm) / totalKm).clamp(0.0, 1.0);
  final timeProgress = (dateOnly(today)
              .difference(dateOnly(reminder.lastServiceDate))
              .inDays /
          totalDays)
      .clamp(0.0, 1.0);

  final OilStatus status;
  final String label;
  if (remainingKm <= 0 || remainingDays <= 0) {
    status = OilStatus.overdue;
    label = 'LEWAT JADWAL';
  } else if (remainingKm <= 1000 || remainingDays <= 30) {
    status = OilStatus.warn;
    label = 'SEGERA GANTI';
  } else {
    status = OilStatus.safe;
    label = 'AMAN';
  }

  return OilEvaluation(
    status: status,
    remainingKm: remainingKm,
    remainingDays: remainingDays,
    distanceProgress: distProgress,
    timeProgress: timeProgress,
    label: label,
  );
}

String? validateOdometerInput({
  required int inputKm,
  required int lastOdometerKm,
}) {
  if (inputKm <= 0) {
    return 'Masukkan angka odometer yang valid.';
  }
  if (inputKm < lastOdometerKm) {
    return 'Odometer tidak boleh lebih kecil dari catatan terakhir ($lastOdometerKm km).';
  }
  return null;
}

int computeFinalTotal({required int subtotal, required int discount}) {
  final safeSubtotal = subtotal < 0 ? 0 : subtotal;
  final safeDiscount = discount < 0 ? 0 : discount;
  final result = safeSubtotal - safeDiscount;
  return result < 0 ? 0 : result;
}

int? computeCashChange({required int total, required int cashReceived}) {
  if (cashReceived < total) return null;
  return cashReceived - total;
}
