const _monthsId = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String formatThousandsId(int value) {
  final neg = value < 0;
  final digits = value.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
    buf.write(digits[i]);
  }
  return neg ? '-$buf' : buf.toString();
}

String formatRupiah(int amount) => 'Rp ${formatThousandsId(amount)}';

String formatKm(int km) => '${formatThousandsId(km)} km';

String formatDateId(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${_monthsId[d.month - 1]} ${d.year}';

String formatDateTimeId(DateTime d) {
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return '${formatDateId(d)} · $hh:$mm';
}

int parseIntDigits(String raw) {
  final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  return digits.isEmpty ? 0 : int.parse(digits);
}
