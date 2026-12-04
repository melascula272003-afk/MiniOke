import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;

/// Creates an HTTP client configured with sensible timeouts and full header/body
/// forwarding for IO platforms (Android, iOS, Desktop).
http.Client createPlatformHttpClient() {
  final innerClient = HttpClient()
    ..connectionTimeout = const Duration(seconds: 30)
    ..idleTimeout = const Duration(seconds: 60);
  return _IoHttpClient(innerClient);
}

class _IoHttpClient extends http.BaseClient {
  final HttpClient _innerClient;

  _IoHttpClient(this._innerClient);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final ioRequest = await _innerClient.openUrl(request.method, request.url);
    ioRequest.followRedirects = request.followRedirects;
    ioRequest.maxRedirects = request.maxRedirects;
    ioRequest.persistentConnection = request.persistentConnection;

    request.headers.forEach((key, value) {
      ioRequest.headers.set(key, value);
    });

    final byteStream = request.finalize();
    await ioRequest.addStream(byteStream);

    final ioResponse = await ioRequest.close();

    final responseHeaders = <String, String>{};
    ioResponse.headers.forEach((name, values) {
      responseHeaders[name] = values.join(', ');
    });

    return http.StreamedResponse(
      ioResponse,
      ioResponse.statusCode,
      contentLength:
          ioResponse.contentLength == -1 ? null : ioResponse.contentLength,
      request: request,
      headers: responseHeaders,
      isRedirect: ioResponse.isRedirect,
      persistentConnection: ioResponse.persistentConnection,
      reasonPhrase: ioResponse.reasonPhrase,
    );
  }

  @override
  void close() {
    _innerClient.close();
    super.close();
  }
}
