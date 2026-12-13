import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Minimal key/value contract so session storage can be tested without the
/// platform plugin.
abstract interface class SecureKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterSecureKeyValueStore implements SecureKeyValueStore {
  FlutterSecureKeyValueStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Supabase session storage backed by the platform keystore/Keychain instead
/// of plain SharedPreferences.
///
/// On first launch it migrates (and removes) any session written by the old
/// SharedPreferences storage, so existing users stay signed in.
class SecureLocalStorage extends LocalStorage {
  SecureLocalStorage({SecureKeyValueStore? store})
    : _store = store ?? FlutterSecureKeyValueStore();

  static const storageKey = 'minioke.supabase.auth.session';

  final SecureKeyValueStore _store;

  @override
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    String? legacyKey;
    for (final key in prefs.getKeys()) {
      if (key.contains('-auth-token')) {
        legacyKey = key;
        break;
      }
    }
    if (legacyKey == null) return;

    final legacyValue = prefs.getString(legacyKey);
    if (legacyValue != null && await _store.read(storageKey) == null) {
      await _store.write(storageKey, legacyValue);
    }
    await prefs.remove(legacyKey);
  }

  @override
  Future<bool> hasAccessToken() async => await _store.read(storageKey) != null;

  @override
  Future<String?> accessToken() => _store.read(storageKey);

  @override
  Future<void> removePersistedSession() => _store.delete(storageKey);

  @override
  Future<void> persistSession(String persistSessionString) =>
      _store.write(storageKey, persistSessionString);
}
