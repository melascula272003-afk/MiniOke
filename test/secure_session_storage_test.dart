import 'package:flutter_test/flutter_test.dart';
import 'package:minioke/services/secure_session_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryStore implements SecureKeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SecureLocalStorage', () {
    test('migrates a legacy SharedPreferences auth token', () async {
      SharedPreferences.setMockInitialValues({
        'sb-abc-auth-token': 'legacy-session-json',
        'minioke_favorite_song_ids': ['song-001'],
      });
      final store = _MemoryStore();
      final storage = SecureLocalStorage(store: store);
      await storage.initialize();

      expect(
        store.values[SecureLocalStorage.storageKey],
        'legacy-session-json',
      );
      expect(await storage.hasAccessToken(), isTrue);
      expect(await storage.accessToken(), 'legacy-session-json');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('sb-abc-auth-token'), isFalse);
      expect(prefs.getStringList('minioke_favorite_song_ids'), ['song-001']);
    });

    test('does not overwrite an existing secure session', () async {
      SharedPreferences.setMockInitialValues({
        'sb-abc-auth-token': 'old-session',
      });
      final store = _MemoryStore()
        ..values[SecureLocalStorage.storageKey] = 'new-session';
      await SecureLocalStorage(store: store).initialize();
      expect(store.values[SecureLocalStorage.storageKey], 'new-session');
    });

    test('persists and removes a session', () async {
      SharedPreferences.setMockInitialValues({});
      final store = _MemoryStore();
      final storage = SecureLocalStorage(store: store);

      await storage.persistSession('session-1');
      expect(await storage.accessToken(), 'session-1');
      expect(await storage.hasAccessToken(), isTrue);

      await storage.removePersistedSession();
      expect(await storage.accessToken(), isNull);
      expect(await storage.hasAccessToken(), isFalse);
    });

    test('initialize is a no-op without a legacy token', () async {
      SharedPreferences.setMockInitialValues({'other': 'value'});
      final store = _MemoryStore();
      await SecureLocalStorage(store: store).initialize();
      expect(store.values, isEmpty);
    });
  });
}
