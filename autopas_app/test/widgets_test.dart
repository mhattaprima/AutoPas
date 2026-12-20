import 'package:autopas_app/core/theme.dart';
import 'package:autopas_app/core/widgets.dart';
import 'package:autopas_app/data/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('v2 Papan Tarif tokens render light ground, dot status, and crimson CTA',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAutoPasTheme(),
        home: Scaffold(
          body: Column(
            children: [
              const PlateBadge('N 1428 YF'),
              StatusDotLabel.fromOilStatus(OilStatus.overdue, 'LEWAT JADWAL'),
              AutoPasButton.primary(
                label: 'Simpan & Bayar',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, isNull); // inherits theme scaffold ground
    expect(buildAutoPasTheme().scaffoldBackgroundColor, AutoPasColors.ground);
    expect(find.text('N 1428 YF'), findsOneWidget);
    expect(find.text('LEWAT JADWAL'), findsOneWidget);

    final btn = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(
      btn.style?.backgroundColor?.resolve({}),
      AutoPasColors.crimson,
    );
  });
}
