import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'core/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase (skip in dev mode)
  if (!AppConstants.devMode) {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );
  }

  // Initialize local storage
  await Hive.initFlutter();

  runApp(
    const ProviderScope(
      child: NyotaQuestApp(),
    ),
  );
}

class NyotaQuestApp extends ConsumerWidget {
  const NyotaQuestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'NYOTA Quest',
      theme: NyotaTheme.light,
      darkTheme: NyotaTheme.dark,
      themeMode: ThemeMode.dark, // Default to dark — game aesthetic
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
