import 'package:autopas_app/core/theme.dart';
import 'package:autopas_app/core/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Red Anti-Collision Rule holds for StatusPill and AutoPasButton',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAutoPasTheme(),
        home: Scaffold(
          body: Column(
            children: [
              const PlateBadge('N 1428 YF'),
              StatusPill.overdue('LEWAT JADWAL'),
              AutoPasButton.primary(
                label: 'Simpan & Bayar',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('N 1428 YF'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

    final pillContainer = tester.widget<Container>(
      find.ancestor(
        of: find.text('LEWAT JADWAL'),
        matching: find.byType(Container),
      ).first,
    );
    final pillDeco = pillContainer.decoration as BoxDecoration;
    expect(pillDeco.color, AutoPasColors.dangerBg);
    expect(pillDeco.color, isNot(AutoPasColors.crimson));

    final btn = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(
      btn.style?.backgroundColor?.resolve({}),
      AutoPasColors.crimson,
    );
  });
}
