import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/room_provider.dart';
import 'pages/home_page.dart';
import 'pages/room_lobby_page.dart';
import 'services/observability.dart';
import 'services/secure_session_storage.dart';
import 'utils/http_client_factory.dart';
import 'widgets/common/local_data_bootstrap.dart';

/// Entry point for MiniOke
void main() {
  Observability.runGuarded(() async {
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
        final httpClient = AppHttpClient.create();

        await Supabase.initialize(
          url: url,
          publishableKey: publishableKey,
          httpClient: httpClient,
          authOptions: FlutterAuthClientOptions(
            localStorage: SecureLocalStorage(),
          ),
        );
        supabaseClient = Supabase.instance.client;
      } on Exception catch (error) {
        configurationError = 'Could not initialize Supabase: $error';
      }
    }

    AppLog.info('MiniOke starting', {
      'supabase_configured': supabaseClient != null,
      'configuration_error': configurationError != null,
    });

    runApp(
      ProviderScope(
        overrides: [
          supabaseClientProvider.overrideWithValue(supabaseClient),
          configurationErrorProvider.overrideWithValue(configurationError),
        ],
        child: const LocalDataBootstrap(child: MiniOkeApp()),
      ),
    );
  });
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
      onGenerateRoute: (settings) {
        final name = settings.name ?? '';
        final uri = Uri.tryParse(name);
        // Handle deep links: minioke://room/ABC123 or /room/ABC123
        if (uri != null &&
            (uri.host == 'room' ||
                (uri.pathSegments.length >= 2 &&
                    uri.pathSegments.first == 'room'))) {
          final code = uri.host == 'room'
              ? (uri.pathSegments.isNotEmpty ? uri.pathSegments.first : '')
              : uri.pathSegments[1];
          if (code.trim().length == 6) {
            return MaterialPageRoute<void>(
              builder: (_) =>
                  _DeepLinkJoinRoomPage(roomCode: code.trim().toUpperCase()),
            );
          }
        }
        return null;
      },
    );
  }
}

class _DeepLinkJoinRoomPage extends ConsumerStatefulWidget {
  const _DeepLinkJoinRoomPage({required this.roomCode});

  final String roomCode;

  @override
  ConsumerState<_DeepLinkJoinRoomPage> createState() =>
      _DeepLinkJoinRoomPageState();
}

class _DeepLinkJoinRoomPageState extends ConsumerState<_DeepLinkJoinRoomPage> {
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _join());
  }

  Future<void> _join() async {
    try {
      final room = await ref
          .read(roomNotifierProvider.notifier)
          .joinRoom(widget.roomCode);
      if (!mounted) return;
      if (room == null) {
        setState(() => _error = 'Room ${widget.roomCode} was not found.');
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => RoomLobbyPage(room: room)),
      );
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not join room: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Joining ${widget.roomCode}')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _error != null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const HomePage()),
                      ),
                      child: const Text('Back to Home'),
                    ),
                  ],
                )
              : const CircularProgressIndicator(),
        ),
      ),
    );
  }
}
