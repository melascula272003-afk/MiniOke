import 'package:http/http.dart' as http;
import 'http_client_factory_web.dart'
    if (dart.library.io) 'http_client_factory_io.dart'
    as platform;

/// Platform-safe HTTP client factory for MiniOke.
///
/// This is deliberately *not* certificate pinning: mobile/desktop use a
/// `dart:io` client with connection timeouts, web uses the browser client.
/// If TLS pinning is added later it must live here with a rotation plan.
class AppHttpClient {
  AppHttpClient._();

  static http.Client create() {
    return platform.createPlatformHttpClient();
  }
}
