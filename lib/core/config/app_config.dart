import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final initialServerUrlProvider = Provider<String?>((ref) => null);

final serverUrlProvider = StateNotifierProvider<ServerUrlNotifier, String>((ref) {
  final preloaded = ref.watch(initialServerUrlProvider);
  return ServerUrlNotifier(initialUrl: preloaded);
});

class ServerUrlNotifier extends StateNotifier<String> {
  ServerUrlNotifier({String? initialUrl}) : super(_defaultBaseUrl);

  static const String serverPrefKey = 'sawty_server_url';

  static String get _defaultBaseUrl {
    const defined = String.fromEnvironment('API_HOST');
    if (defined.isNotEmpty) return defined;

    if (kIsWeb) return 'http://localhost:3000';
    return 'http://192.168.1.112:3000';
  }

  Future<void> setServerUrl(String newUrl) async {
    final clean = newUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (clean == state) return;
    state = clean;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(serverPrefKey, clean);
    } catch (_) {}
  }
}

class AppConfig {
  AppConfig._();

  static const Duration connectTimeout = Duration(seconds: 5);
  static const Duration receiveTimeout = Duration(seconds: 7);
  static const Duration sendTimeout = Duration(seconds: 7);

  static const String appName = 'SAWTY';
  static const String appSloganFr = 'Votre voix est entendue';
  static const String appSloganAr = 'صوتي مسموع';
  static const String appSloganEn = 'My voice is heard';
}
