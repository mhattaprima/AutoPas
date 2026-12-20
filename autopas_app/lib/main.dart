import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme.dart';
import 'data/autopas_repository.dart';
import 'data/providers.dart';
import 'features/pos/pos_shell.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<AutoPasRepository> initAutoPasRepository() async {
  if (_supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(
      url: _supabaseUrl,
      publishableKey: _supabaseAnonKey,
    );
    return SupabaseAutoPasRepository(Supabase.instance.client);
  }
  return InMemoryAutoPasRepository();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await initAutoPasRepository();
  runApp(
    ProviderScope(
      overrides: [repoProvider.overrideWithValue(repo)],
      child: const AutoPasApp(),
    ),
  );
}

class AutoPasApp extends StatelessWidget {
  const AutoPasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AutoPas — Kasir SMKN Pasirian',
      debugShowCheckedModeBanner: false,
      theme: buildAutoPasTheme(),
      home: const AutoPasPosApp(),
    );
  }
}
