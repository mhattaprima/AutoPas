import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'data/providers.dart';
import 'features/pos/pos_shell.dart';
import 'main.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await initAutoPasRepository();
  runApp(
    ProviderScope(
      overrides: [repoProvider.overrideWithValue(repo)],
      child: MaterialApp(
        title: 'AutoPas POS — SMKN Pasirian',
        debugShowCheckedModeBanner: false,
        theme: buildAutoPasTheme(),
        home: const AutoPasPosApp(),
      ),
    ),
  );
}
