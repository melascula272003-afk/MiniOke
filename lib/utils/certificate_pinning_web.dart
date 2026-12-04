import 'package:http/http.dart' as http;

/// On Web, the browser manages TLS verification natively via Fetch/XHR.
http.Client createPlatformHttpClient() {
  return http.Client();
}
