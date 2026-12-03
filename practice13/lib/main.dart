import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';
// import 'features/users/fake_user_repository.dart';
import 'features/users/http_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();
  var dark = false;
  var city = '';
  try {
    dark = await prefs.getBool('darkMode') ?? false;
    city = await prefs.getString('cityFilter') ?? '';
  } on Exception {
    debugPrint('Saved settings are unavailable. Using defaults.');
  } on TypeError {
    debugPrint('Saved settings have an invalid type. Using defaults.');
  }
  const store = SecureStore();
  String? token;
  try {
    token = await store.readToken();
  } on Exception {
    debugPrint('Saved sign-in is unavailable. Please sign in again.');
  }

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: prefs),
        Provider.value(value: store),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            city: city.isEmpty ? null : city,
          ),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token: token)),
      ],
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final signedIn = context.watch<AuthModel>().signedIn;
    // A new sign-in starts a new model and navigation stack.
    return ChangeNotifierProvider(
      key: ValueKey(signedIn),
      create: (context) {
        // final UserRepository repo = FakeUserRepository();
        final UserRepository repo = HttpUserRepository(
          ApiClient.network(context.read<SecureStore>()),
          const UsersCache(),
        );
        final model = UsersModel(repo);
        if (signedIn) model.load();
        return model;
      },
      child: MaterialApp(
        title: 'Users',
        debugShowCheckedModeBanner: false,
        themeMode: settings.dark ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: Brightness.dark,
          ),
        ),
        home: signedIn ? const UsersScreen() : const LoginScreen(),
      ),
    );
  }
}
