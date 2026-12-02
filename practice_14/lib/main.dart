import 'dart:async';

import 'package:flutter/foundation.dart';

import 'core/env.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/storage/secure_store.dart';
import 'core/api/api_client.dart';
import 'features/users/users_cache.dart';
import 'features/users/fake_user_repository.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final store = SecureStore();

  final darkMode = await prefs.getBool('darkMode') ?? false;
  final cityFilter = await prefs.getString('cityFilter') ?? '';
  final token = await store.readToken();
  final host = kDebugMode
      ? await prefs.getString('apiHost:${Env.name}:${Env.host}') ?? Env.host
      : Env.host;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              SettingsModel(prefs, darkMode, cityFilter, apiHost: host),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final auth = context.watch<AuthModel>();

    return MaterialApp(
      key: ValueKey((auth.isLoggedIn, settings.apiHost)),
      debugShowCheckedModeBanner: false,
      title: 'Users',
      themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8EF),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF800020)),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF800020),
          brightness: Brightness.dark,
        ),
      ),
      builder: (context, child) {
        final screen = child ?? const SizedBox.shrink();

        if (!auth.isLoggedIn) return screen;

        return ChangeNotifierProvider(
          create: (context) {
            final UserRepository repo = Env.useFakes
                ? FakeUserRepository()
                : HttpUserRepository(
                    ApiClient.standard(
                      context.read<AuthModel>().store.readToken,
                      host: settings.apiHost,
                    ),
                    cache: settings.apiHost == 'jsonplaceholder.typicode.com'
                        ? UsersCache()
                        : null,
                  );
            // final UserRepository repo = FakeUserRepository();
            final model = UsersModel(repo);
            unawaited(model.load());
            return model;
          },
          child: screen,
        );
      },
      home: auth.isLoggedIn ? const UsersScreen() : const LoginScreen(),
    );
  }
}
