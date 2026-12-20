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

  testWidgets('P8 -> P10 add service appears under Jasa, P9 shows overdue',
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

    for (final d in ['1', '2', '3', '4', '5', '6']) {
      await tester.tap(find.text(d));
    }
    await tester.pumpAndSettle();

    // Open Katalog (P8) -> Tambah (P10)
    await tester.tap(find.text('Katalog'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Tambah'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('p10_name')),
        matching: find.byType(TextField),
      ),
      'Spooring 3D',
    );
    // Leave SKU empty to verify optional auto-SKU generation
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('p10_price')),
        matching: find.byType(TextField),
      ),
      '120000',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('p10_duration')),
        matching: find.byType(TextField),
      ),
      '45',
    );

    await tester.scrollUntilVisible(
      find.text('Simpan ke Katalog'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Simpan ke Katalog'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Jasa ('));
    await tester.pumpAndSettle();
    expect(find.text('Spooring 3D'), findsOneWidget);

    // Edit & Hapus (CRUD) on Spooring 3D must go through Edit button
    await tester.tap(find.text('Spooring 3D'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Item & Harga'), findsNothing);
    await tester.tap(find.descendant(
      of: find.ancestor(
        of: find.text('Spooring 3D'),
        matching: find.byType(Row),
      ),
      matching: find.text('Edit'),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus Item'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Spooring 3D'), findsNothing);

    // Oil/Part row text does not open edit; only its Edit button does
    await tester.tap(find.textContaining('Semua ('));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Fastron Techno 10W-40'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Fastron Techno 10W-40'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Item & Harga'), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const Key('edit_oil-fastron')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('edit_oil-fastron')));
    await tester.pumpAndSettle();
    expect(find.text('Edit Item & Harga'), findsOneWidget);
    expect(find.text('Hapus Item'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Open Laporan (P9): verify date chips, date text on row, and tap-to-detail
    await tester.tap(find.text('Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Hari Ini'), findsOneWidget);
    expect(find.text('7 Hari'), findsOneWidget);
    expect(find.text('Pilih Tanggal'), findsOneWidget);
    expect(find.textContaining('· 08:30'), findsOneWidget);

    await tester.tap(find.text('INV-20261220-001'));
    await tester.pumpAndSettle();
    expect(find.text('Castrol Magnatec 0W-20 (1x)'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Perlu Diingatkan'));
    await tester.pumpAndSettle();
    expect(find.text('N 1089 YZ'), findsOneWidget);
  });
}
