import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import '../../providers/auth_provider.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/user/user_home_screen.dart';
import '../../screens/admin/admin_home_screen.dart';
import '../../screens/user/add_cargo_screen.dart';
import '../../models/cargo_model.dart';
import '../../screens/user/cargo_detail_screen.dart';

class AppRouter {
  static GoRouter create(AuthProvider auth) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: auth,

      redirect: (context, state) {
        final path = state.matchedLocation;

        if (auth.isLoading) {
          return path == '/loading' ? null : '/loading';
        }

        final loggedIn = auth.isLoggedIn;
        final isPublic = path == '/login' || path == '/register';

        if (!loggedIn) {
          return isPublic ? null : '/login';
        }

        final home = auth.isAdmin ? '/admin' : '/user';

        if (isPublic || path == '/' || path == '/loading') {
          return home;
        }

        if (auth.isAdmin && path.startsWith('/user')) {
          return '/admin';
        }

        if (!auth.isAdmin && path.startsWith('/admin')) {
          return '/user';
        }

        return null;
      },

      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
          const RouteLoadingScreen(),
        ),
        GoRoute(
          path: '/loading',
          builder: (context, state) =>
          const RouteLoadingScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) =>
          const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) =>
          const RegisterScreen(),
        ),
        GoRoute(
          path: '/user',
          builder: (context, state) =>
          const UserHomeScreen(),
        ),
        GoRoute(
          path: '/user/cargo-detail',
          builder: (context, state) {
            final cargo = state.extra as CargoModel;

            return CargoDetailScreen(cargo: cargo);
          },
        ),
        GoRoute(
          path: '/user/add-cargo',
          builder: (context, state) => const AddCargoScreen(),
        ),
        GoRoute(
          path: '/admin',
          builder: (context, state) =>
          const AdminHomeScreen(),
        ),
      ],
    );
  }
}

class RouteLoadingScreen extends StatelessWidget {
  const RouteLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}