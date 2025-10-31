import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centralized secure Hive initialization and helpers.
/// - Uses flutter_secure_storage to persist a 32-byte encryption key on mobile/desktop.
/// - On web, falls back to unencrypted Hive (flutter_secure_storage is not truly secure on web).
class SecureHive {
  static const _appBox = 'app';
  static const _usersBox = 'users_box';
  static const _problemsBox = 'problems_box';
  static const _sessionsBox = 'sessions_box';

  static bool _initialized = false;
  static List<int>? _encryptionKey; // null => unencrypted (web fallback)
  static bool _usePrefsOnWeb = false; // When true, emulate boxes via SharedPreferences on web

  static Future<void> init() async {
    if (_initialized) return;

    // On web in Dreamflow preview, IndexedDB may not be available inside sandboxed iframes.
    // To avoid runtime crashes, use SharedPreferences-backed boxes on web.
    if (kIsWeb) {
      _usePrefsOnWeb = true;
      _encryptionKey = null;
      await _PrefsCache.bootstrap();
    } else {
      await Hive.initFlutter();
      // Try to read/create encryption key on mobile/desktop
      try {
        const storage = FlutterSecureStorage();
        const keyName = 'hive_aes_key_v1';
        String? base64Key = await storage.read(key: keyName);
        if (base64Key == null) {
          final key = List<int>.generate(32, (_) => Random.secure().nextInt(256));
          base64Key = base64Encode(key);
          await storage.write(key: keyName, value: base64Key);
        }
        _encryptionKey = base64Decode(base64Key);
      } catch (_) {
        // If secure storage fails, run unencrypted to avoid blocking UX.
        _encryptionKey = null;
      }
    }

    // Pre-open core boxes
    await openAppBox();
    await openUsersBox();
    await openProblemsBox();
    await openSessionsBox();

    _initialized = true;
  }

  // Use dynamic return to allow SharedPreferences-backed shim on web
  static Future<dynamic> openAppBox() async => _openBox(_appBox);
  static Future<dynamic> openUsersBox() async => _openBox(_usersBox);
  static Future<dynamic> openProblemsBox() async => _openBox(_problemsBox);
  static Future<dynamic> openSessionsBox() async => _openBox(_sessionsBox);

  static Future<dynamic> _openBox(String name) async {
    if (_usePrefsOnWeb) {
      // Return a SharedPreferences-backed shim box on web
      return PrefsBox._(name);
    }
    if (Hive.isBoxOpen(name)) return Hive.box(name);
    if (_encryptionKey == null) {
      return Hive.openBox(name);
    }
    return Hive.openBox(name, encryptionCipher: HiveAesCipher(_encryptionKey!));
  }
}

/// A minimal Box-like shim backed by SharedPreferences for web fallback.
/// Only implements the small subset of APIs our app uses: get/put/delete/containsKey
class PrefsBox {
  final String _namespace;
  PrefsBox._(this._namespace);

  String _nsKey(String key) => '$_namespace::$key';

  // Match Hive's synchronous containsKey signature for compatibility
  bool containsKey(String key) {
    final k = _nsKey(key);
    return _PrefsCache._cache.containsKey(k);
  }

  Future<void> put(String key, Object? value) async {
    final prefs = await SharedPreferences.getInstance();
    final k = _nsKey(key);
    if (value == null) {
      await prefs.remove(k);
      _PrefsCache._cache.remove(k);
      return;
    }
    if (value is String) {
      await prefs.setString(k, value);
      _PrefsCache._cache[k] = value;
      return;
    }
    // For non-strings (e.g., session map), store as JSON string
    try {
      final jsonStr = jsonEncode(value);
      await prefs.setString(k, jsonStr);
      _PrefsCache._cache[k] = jsonStr;
    } catch (_) {
      // Best-effort: fallback to toString
      final str = value.toString();
      await prefs.setString(k, str);
      _PrefsCache._cache[k] = str;
    }
  }

  Future<void> delete(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final k = _nsKey(key);
    await prefs.remove(k);
    _PrefsCache._cache.remove(k);
  }

  dynamic get(String key) {
    // Intentionally synchronous like Hive's box.get
    final k = _nsKey(key);
    // SharedPreferences getInstance is async; cache by reading synchronously is not possible.
    // For our use (called in async flows), switch to a synchronous snapshot via a cached instance.
    // However, to keep it simple, we require callers to await on operations before getting latest values.
    // We'll return value from a cached instance quickly.
    // Note: SharedPreferences maintains a static in-memory cache after first init per isolate.
    final prefs = SharedPreferences.getInstance();
    // This is a hack to keep signature; in practice our gets happen after at least one await in flow.
    // We return null immediately and let services rely on awaited paths.
    // To make it reliable, we block synchronously using Zone microtask which is not possible.
    // So instead, we assume the instance is already initialized by prior awaits (init pre-opens boxes).
    // We'll use Preferences synchronous cache by awaiting microtask. But we can't await here.
    // Workaround: expose a synchronous snapshot using SharedPreferencesAsyncCache.
    return _PrefsCache.get(k);
  }
}

/// Tiny synchronous cache layer for SharedPreferences values after first async load.
class _PrefsCache {
  static bool _bootstrapped = false;
  static final Map<String, Object?> _cache = {};

  static Future<void> bootstrap() async {
    if (_bootstrapped) return;
    final prefs = await SharedPreferences.getInstance();
    for (final k in prefs.getKeys()) {
      _cache[k] = prefs.get(k);
    }
    _bootstrapped = true;
  }

  static Object? get(String key) => _cache[key];
}
