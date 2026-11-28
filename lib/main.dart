import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'core/config/app_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? savedServerUrl;
  try {
    final prefs = await SharedPreferences.getInstance();
    savedServerUrl = prefs.getString(ServerUrlNotifier.serverPrefKey);
  } catch (_) {}

  runApp(
    ProviderScope(
      overrides: [
        initialServerUrlProvider.overrideWithValue(savedServerUrl),
      ],
      child: const SawtyApp(),
    ),
  );
}
