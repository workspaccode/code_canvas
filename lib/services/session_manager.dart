import 'dart:math';
import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:code_canvas/services/secure_hive.dart';

/// Local session manager.
/// Enforces single active session per username LOCALLY.
/// For cross-device enforcement, wire this to Supabase Realtime
/// with an `active_sessions` table and heartbeats.
class SessionManager {
  static const _deviceIdKey = 'device_id';

  Future<String> _getDeviceId() async {
    final app = await SecureHive.openAppBox();
    String? id = app.get(_deviceIdKey);
    if (id == null) {
      id = _randomId('dev');
      await app.put(_deviceIdKey, id);
    }
    return id;
  }

  Future<bool> claimSession(String username) async {
    final box = await SecureHive.openSessionsBox();
    final deviceId = await _getDeviceId();
    final key = 'user:$username';
    final existing = box.get(key);
    Map<String, dynamic>? existingMap;
    if (existing is Map) {
      existingMap = Map<String, dynamic>.from(existing);
    } else if (existing is String) {
      try {
        final decoded = jsonDecode(existing);
        if (decoded is Map<String, dynamic>) {
          existingMap = decoded;
        }
      } catch (_) {
        existingMap = null;
      }
    }
    if (existingMap != null) {
      final String existingDevice = (existingMap['deviceId'] ?? '') as String;
      final int ts = (existingMap['ts'] ?? 0) as int;
      // Consider session stale after 2 hours
      final isStale = DateTime.now().millisecondsSinceEpoch - ts > 2 * 60 * 60 * 1000;
      if (!isStale && existingDevice.isNotEmpty && existingDevice != deviceId) {
        return false; // another device holds the local lock
      }
    }
    await box.put(key, {
      'deviceId': deviceId,
      'ts': DateTime.now().millisecondsSinceEpoch,
      'token': _randomId('sess'),
    });
    return true;
  }

  Future<void> releaseSession(String username) async {
    final box = await SecureHive.openSessionsBox();
    await box.delete('user:$username');
  }

  String _randomId(String prefix) {
    final rnd = Random.secure();
    final bytes = List<int>.generate(12, (_) => rnd.nextInt(256));
    return '$prefix-${bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';
  }
}
