import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'pages/home_page.dart';

/// Entry point for MiniOke
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase from environment variables
  final url = const String.fromEnvironment('SUPABASE_URL');
  final publishableKey = const String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  String? configurationError;
  SupabaseClient? supabaseClient;

  if (url.isNotEmpty != publishableKey.isNotEmpty) {
    configurationError =
        'Set both SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY to connect your database.';
  } else if (url.isNotEmpty) {
    try {
      await Supabase.initialize(url: url, publishableKey: publishableKey);
      supabaseClient = Supabase.instance.client;
    } on Exception catch (error) {
      configurationError = 'Could not initialize Supabase: $error';
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        supabaseClientProvider.overrideWithValue(supabaseClient),
        configurationErrorProvider.overrideWithValue(configurationError),
      ],
      child: const MiniOkeApp(),
    ),
  );
}

class MiniOkeApp extends ConsumerWidget {
  const MiniOkeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'MiniOke',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomePage(),
    );
  }
}
