import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Konfigurasi base URL API Laravel.
///
/// - Android emulator tidak bisa akses `127.0.0.1` milik komputer,
///   jadi harus pakai alias `10.0.2.2`.
/// - iOS simulator & web bisa langsung pakai `127.0.0.1`.
/// - Kalau testing di HP fisik, ganti `_lanIp` dengan IP komputer kamu
///   di jaringan WiFi yang sama (contoh: '192.168.1.5'), lalu set
///   [useLanIp] = true.
class ApiConfig {
  ApiConfig._();

  /// Set true & isi [_lanIp] kalau menjalankan app di HP fisik.
  static const bool useLanIp = true;
  static const String _lanIp = '10.210.39.138';

  static const String _port = '8000';

  /// Base URL untuk endpoint API (prefix /api sudah termasuk).
  static String get baseUrl {
    if (useLanIp) {
      return 'http://$_lanIp:$_port/api';
    }
    if (kIsWeb) {
      return 'http://127.0.0.1:$_port/api';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:$_port/api';
    }
    return 'http://127.0.0.1:$_port/api';
  }

  /// Base URL tanpa /api, dipakai untuk akses file storage (foto).
  static String get storageBaseUrl {
    final base = baseUrl;
    return base.substring(0, base.length - '/api'.length);
  }
}
