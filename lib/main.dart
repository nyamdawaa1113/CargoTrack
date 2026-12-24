import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'firebase_options.dart';
import 'data/repositories/auth_repository.dart';
import 'providers/auth_provider.dart';
import 'core/router/app_router.dart';
import 'data/repositories/cargo_repository.dart';
import 'providers/cargo_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final authProvider = AuthProvider(AuthRepository());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(
          value: authProvider,
        ),
        ChangeNotifierProvider(
          create: (_) => CargoProvider(
            CargoRepository(),
          ),
        ),
      ],
      child: CargoTrackApp(
        authProvider: authProvider,
      ),
    ),
  );
}

class CargoTrackApp extends StatefulWidget {
  final AuthProvider authProvider;

  const CargoTrackApp({
    super.key,
    required this.authProvider,
  });

  @override
  State<CargoTrackApp> createState() => _CargoTrackAppState();
}

class _CargoTrackAppState extends State<CargoTrackApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.create(widget.authProvider);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'CargoTrack',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2364AA),
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      routerConfig: _router,
    );
  }
}