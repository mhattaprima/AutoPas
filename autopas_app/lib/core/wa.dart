import 'format.dart';

String normalizeWaNumber(String raw) {
  final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return '';
  if (digits.startsWith('62')) return digits;
  if (digits.startsWith('0')) return '62${digits.substring(1)}';
  if (digits.startsWith('8')) return '62$digits';
  return digits;
}

bool isValidWaNumber(String raw) {
  final n = normalizeWaNumber(raw);
  return n.startsWith('628') && n.length >= 10 && n.length <= 15;
}

String formatWaDisplay(String raw) {
  final n = normalizeWaNumber(raw);
  if (!n.startsWith('62') || n.length < 6) return raw;
  final local = n.substring(2);
  final buf = StringBuffer('+62 ');
  for (var i = 0; i < local.length; i++) {
    if (i == 3 || i == 7) buf.write('-');
    buf.write(local[i]);
  }
  return buf.toString();
}

Uri buildWaUrl({required String phone, required String message}) =>
    Uri.https('wa.me', '/${normalizeWaNumber(phone)}', {'text': message});

String buildReceiptWaMessage({
  required String customerName,
  required String invoiceNo,
  required String vehicleLabel,
  required String plateNo,
  required int odometerKm,
  required int total,
  required String paymentLabel,
  String? nextOilSummary,
  bool includeAppInvite = true,
}) {
  final lines = [
    'Halo $customerName,',
    'Terima kasih telah servis di *Bengkel AutoPas — SMKN Pasirian* (Teaching Factory TKRO).',
    '',
    'Nota: *$invoiceNo*',
    'Kendaraan: $vehicleLabel ($plateNo)',
    'Odometer: ${formatKm(odometerKm)}',
    'Total: *${formatRupiah(total)}* ($paymentLabel)',
    if (nextOilSummary != null && nextOilSummary.isNotEmpty) ...[
      '',
      'Jadwal Ganti Oli Berikutnya:',
      nextOilSummary,
    ],
    if (includeAppInvite) ...[
      '',
      'Opsional: Anda bisa install aplikasi AutoPas Customer untuk memantau pengingat oli & riwayat nota cukup dengan nomor WA ini.',
    ],
    '',
    'Salam hangat,\nTim AutoPas SMKN Pasirian',
  ];
  return lines.join('\n');
}

String buildOilReminderWaMessage({
  required String customerName,
  required String vehicleLabel,
  required String plateNo,
  required String oilStatusLabel,
  required String targetSummary,
  bool includeAppInvite = true,
}) {
  final lines = [
    'Halo $customerName,',
    'Pengingat perawatan oli dari *Bengkel AutoPas — SMKN Pasirian*.',
    '',
    'Kendaraan: $vehicleLabel ($plateNo)',
    'Status: *$oilStatusLabel*',
    'Jadwal: $targetSummary',
    '',
    'Silakan mampir ke Bengkel Teaching Factory SMKN Pasirian untuk ganti oli & cek kendaraan.',
    if (includeAppInvite) ...[
      '',
      'Opsional: Pantau riwayat servis Anda lewat aplikasi AutoPas Customer menggunakan nomor WA ini.',
    ],
  ];
  return lines.join('\n');
}
