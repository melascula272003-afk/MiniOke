import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:minioke/youtube_karaoke.dart';

void main() {
  test(
    'search uses Filipino and Philippines filters and parses videos',
    () async {
      final service = YoutubeKaraokeService(
        apiKey: 'test-key',
        client: MockClient((request) async {
          expect(request.url.host, 'www.googleapis.com');
          expect(request.url.path, '/youtube/v3/search');
          expect(request.url.queryParameters['regionCode'], 'PH');
          expect(request.url.queryParameters['relevanceLanguage'], 'fil');
          expect(
            request.url.queryParameters.containsKey('videoCategoryId'),
            isFalse,
          );
          expect(request.url.queryParameters['videoEmbeddable'], 'true');
          expect(
            request.url.queryParameters['q'],
            'Regine Velasquez karaoke OPM Filipino Tagalog',
          );
          return http.Response(
            jsonEncode({
              'items': [
                {
                  'id': {'videoId': 'video-123'},
                  'snippet': {
                    'title': 'OPM Karaoke',
                    'channelTitle': 'Filipino Karaoke',
                    'thumbnails': {
                      'medium': {'url': 'https://example.com/thumb.jpg'},
                    },
                  },
                },
              ],
            }),
            200,
          );
        }),
      );

      final videos = await service.search('Regine Velasquez');
      service.close();

      expect(videos, hasLength(1));
      expect(videos.single.id, 'video-123');
      expect(videos.single.title, 'OPM Karaoke');
      expect(videos.single.channelTitle, 'Filipino Karaoke');
      expect(videos.single.thumbnailUrl, 'https://example.com/thumb.jpg');
    },
  );

  test(
    'reports YouTube API errors instead of returning empty results',
    () async {
      final service = YoutubeKaraokeService(
        apiKey: 'test-key',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {
                'message': 'Requests to this API method are blocked.',
                'errors': [
                  {'reason': 'apiKeyServiceBlocked'},
                ],
              },
            }),
            403,
          ),
        ),
      );

      await expectLater(
        service.search('OPM'),
        throwsA(
          isA<YoutubeApiException>().having(
            (error) => error.message,
            'message',
            allOf(
              contains('YouTube Data API v3 is disabled or blocked'),
              contains('Google Cloud Console'),
            ),
          ),
        ),
      );
      service.close();
    },
  );

  test(
    'explains blocked API errors returned in Google error details',
    () async {
      final service = YoutubeKaraokeService(
        apiKey: 'test-key',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {
                'message': 'Requests to this API method are blocked.',
                'status': 'PERMISSION_DENIED',
                'details': [
                  {
                    'reason': 'API_KEY_SERVICE_BLOCKED',
                    'domain': 'googleapis.com',
                  },
                ],
              },
            }),
            403,
          ),
        ),
      );

      await expectLater(
        service.search('Pagsamo'),
        throwsA(
          isA<YoutubeApiException>().having(
            (error) => error.message,
            'message',
            contains('YouTube Data API v3 is disabled or blocked'),
          ),
        ),
      );
      service.close();
    },
  );

  test('explains YouTube API quota errors', () async {
    final service = YoutubeKaraokeService(
      apiKey: 'test-key',
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': {
              'message': 'Quota exceeded.',
              'errors': [
                {'reason': 'quotaExceeded'},
              ],
            },
          }),
          403,
        ),
      ),
    );

    await expectLater(
      service.search('OPM'),
      throwsA(
        isA<YoutubeApiException>().having(
          (error) => error.message,
          'message',
          contains('quota'),
        ),
      ),
    );
    service.close();
  });
}
