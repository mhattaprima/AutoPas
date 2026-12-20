import 'package:autopas_app/core/theme.dart';
import 'package:autopas_app/features/pos/pos_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('POS checkout P4 -> P5 -> P6 underpayment -> P7 -> P7b WA preview',
      (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildAutoPasTheme(),
          home: const AutoPasPosApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Unlock P1
    for (final d in ['1', '2', '3', '4', '5', '6']) {
      await tester.tap(find.text(d));
    }
    await tester.pumpAndSettle();

    // Open P4
    await tester.tap(find.text('Kasir POS'));
    await tester.pumpAndSettle();

    // Select Jasa Ganti Oli (65k) + Fastron Techno 10W-40 (235k) + Filter Oli (45k) = 345k
    await tester.tap(find.byKey(const Key('add_svc-oil')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('add_oil-fastron')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('add_oil-fastron')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('add_part-filter')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('add_part-filter')));
    await tester.pumpAndSettle();

    expect(find.text('Rp 345.000'), findsOneWidget);

    await tester.tap(find.text('Lanjut →'));
    await tester.pumpAndSettle();

    // P5 preview should show 69.550 km (Avanza 64550 + 5000)
    expect(find.textContaining('69.550 km'), findsOneWidget);
    await tester.tap(find.text('Lanjut Pembayaran →'));
    await tester.pumpAndSettle();

    // P6 underpayment disables finish button
    await tester.tap(find.text('Rp 300rb'));
    await tester.pumpAndSettle();
    final finishBtn = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Selesaikan Pembayaran'),
    );
    expect(finishBtn.onPressed, isNull);

    // Tap Rp 400rb -> change Rp 55.000
    await tester.tap(find.text('Rp 400rb'));
    await tester.pumpAndSettle();
    expect(find.text('Rp 55.000'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Selesaikan Pembayaran'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Selesaikan Pembayaran'));
    await tester.pumpAndSettle();

    // P7 -> P7b
    await tester.tap(find.text('Kirim Nota via WhatsApp'));
    await tester.pumpAndSettle();

    expect(find.textContaining('INV-'), findsOneWidget);
    expect(find.textContaining('69.550 km'), findsOneWidget);
    expect(find.textContaining('Sertakan ajakan install'), findsOneWidget);
  });
}
