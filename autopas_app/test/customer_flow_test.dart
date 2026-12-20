import 'package:autopas_app/core/theme.dart';
import 'package:autopas_app/features/customer/customer_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Customer flow C1 -> C2 -> C3 -> C5 odometer rollback & overdue',
      (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildAutoPasTheme(),
          home: const AutoPasCustomerApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // C1 Splash -> C2 Login
    await tester.tap(find.text('Masuk dengan WhatsApp'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('c2_name_field')),
        matching: find.byType(TextField),
      ),
      'Budi Santoso',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('c2_wa_field')),
        matching: find.byType(TextField),
      ),
      '0812-3456-7890',
    );
    await tester.tap(find.text('Kirim Kode OTP'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('c2_otp_field')), '123456');
    await tester.tap(find.text('Verifikasi & Masuk'));
    await tester.pumpAndSettle();

    // C3 Home shows N 1428 YF and 450 km
    expect(find.text('N 1428 YF'), findsOneWidget);
    expect(find.textContaining('450 km'), findsOneWidget);

    // Open C5 and test rollback rejection then overdue update
    await tester.tap(find.text('Update Odometer & Detail'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('c5_odo_field')),
        matching: find.byType(TextField),
      ),
      '59000',
    );
    await tester.tap(find.text('Simpan Odometer'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Odometer tidak boleh lebih kecil'),
      findsOneWidget,
    );

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('c5_odo_field')),
        matching: find.byType(TextField),
      ),
      '65200',
    );
    await tester.tap(find.text('Simpan Odometer'));
    await tester.pumpAndSettle();
    expect(find.text('LEWAT JADWAL'), findsOneWidget);
  });
}
