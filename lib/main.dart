import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/providers/language_provider.dart';

import 'api/mock_api.dart';
import 'providers/trip_provider.dart';
import 'providers/booking_provider.dart';
import 'screens/trip_list_screen.dart';

void main() {
  final api = MockApi(failureRate: 0.2);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TripProvider(api)),
        ChangeNotifierProvider(create: (_) => BookingProvider(api)),
        ChangeNotifierProvider(
          create: (_) => LanguageProvider()..loadLanguage(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final GoRouter _router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) {
          print('Deep link URI: ${state.uri}');
          print('Route: ${state.uri.queryParameters['route']}');
          print('Date: ${state.uri.queryParameters['date']}');

          final routeId = state.uri.queryParameters['route'];
          final dateString = state.uri.queryParameters['date'];

          final date = dateString == null
              ? null
              : DateTime.tryParse(dateString);

          return TripListScreen(routeId: routeId, date: date);
        },
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF145C45);
    final strings = context.watch<LanguageProvider>().strings;

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: strings.appTitle,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7F4),
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          primary: primary,
          surface: const Color(0xFFF5F7F4),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF145C45),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE1E8E2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: primary, width: 1.5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
      routerConfig: _router,
    );
  }
}
