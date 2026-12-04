import 'package:http/http.dart' as http;
import 'certificate_pinning_web.dart'
    if (dart.library.io) 'certificate_pinning_io.dart'
    as platform;

/// Platform-safe HTTP client factory for MiniOke.
/// Uses dart:io HttpClient with timeouts on mobile/desktop and standard browser
/// http.Client on Web, preserving all headers, redirects, and multipart bodies.
class CertificatePinning {
  CertificatePinning._();

  static http.Client createPinnedHttpClient() {
    return platform.createPlatformHttpClient();
  }
}
