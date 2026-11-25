import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_page.dart';
import 'features/settings/settings_model.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_model.dart';
import 'features/users/users_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final store = SecureStore();

  final darkMode = await prefs.getBool('darkMode') ?? false;
  final cityFilter = await prefs.getString('cityFilter') ?? '';
  final token = await store.readToken();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(prefs, darkMode, cityFilter),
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
      key: ValueKey(auth.isLoggedIn),
      debugShowCheckedModeBanner: false,
      title: 'Practice 12',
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
          create: (_) {
            final model = UsersModel(UserRepository.standard());
            unawaited(model.load());
            return model;
          },
          child: screen,
        );
      },
      home: auth.isLoggedIn ? const UsersPage() : const LoginPage(),
    );
  }
}
