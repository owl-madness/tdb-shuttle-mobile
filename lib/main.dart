import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tdb_shuttle_mobile/providers/booking_provider.dart';
import 'package:tdb_shuttle_mobile/providers/trip_provider.dart';

import 'api/mock_api.dart';
import 'screens/trip_list_screen.dart';

void main() {
  final api = MockApi();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TripProvider(api)),
        ChangeNotifierProvider(create: (_) => BookingProvider(api)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TDB Shuttle',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const TripListScreen(),
    );
  }
}
