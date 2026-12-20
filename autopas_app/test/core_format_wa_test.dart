import 'package:autopas_app/core/format.dart';
import 'package:autopas_app/core/wa.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatters output Indonesian Rupiah, km, and date', () {
    expect(formatRupiah(1485000), 'Rp 1.485.000');
    expect(formatRupiah(0), 'Rp 0');
    expect(formatKm(64550), '64.550 km');
    expect(formatDateId(DateTime(2027, 6, 20)), '20 Jun 2027');
    expect(parseIntDigits('Rp 345.000'), 345000);
  });

  test('normalizeWaNumber handles all common Indonesian formats', () {
    const expected = '6281234567890';
    expect(normalizeWaNumber('0812-3456-7890'), expected);
    expect(normalizeWaNumber('81234567890'), expected);
    expect(normalizeWaNumber('+62 812 3456 7890'), expected);
    expect(normalizeWaNumber('6281234567890'), expected);
    expect(isValidWaNumber('0812-3456-7890'), isTrue);
    expect(isValidWaNumber('12345'), isFalse);
  });

  test('buildWaUrl and receipt message toggle optional app invite', () {
    final withInvite = buildReceiptWaMessage(
      customerName: 'Pak Slamet',
      invoiceNo: 'INV-20261220-006',
      vehicleLabel: 'Xenia 1.3 R MT',
      plateNo: 'N 1604 YK',
      odometerKm: 52100,
      total: 345000,
      paymentLabel: 'Tunai',
      nextOilSummary: '57.100 km atau 20 Jun 2027',
      includeAppInvite: true,
    );
    final withoutInvite = buildReceiptWaMessage(
      customerName: 'Pak Slamet',
      invoiceNo: 'INV-20261220-006',
      vehicleLabel: 'Xenia 1.3 R MT',
      plateNo: 'N 1604 YK',
      odometerKm: 52100,
      total: 345000,
      paymentLabel: 'Tunai',
      includeAppInvite: false,
    );

    expect(withInvite, contains('AutoPas Customer'));
    expect(withInvite, contains('57.100 km'));
    expect(withoutInvite, isNot(contains('AutoPas Customer')));

    final uri = buildWaUrl(phone: '0812-3456-7890', message: 'Halo');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/6281234567890');
    expect(uri.queryParameters['text'], 'Halo');
  });
}
