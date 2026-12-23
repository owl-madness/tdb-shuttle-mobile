import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

import 'package:tdb_shuttle_mobile/api/mock_api.dart';
import 'package:tdb_shuttle_mobile/providers/trip_provider.dart';
import 'package:tdb_shuttle_mobile/screens/trip_list_screen.dart';

void main() {
  testWidgets('Trip list displays available trips', (tester) async {
    final api = MockApi(failureRate: 0);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TripProvider(api),
        child: const MaterialApp(home: TripListScreen()),
      ),
    );

    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('Nilakkal - Pamba Shuttle'), findsOneWidget);
    expect(find.text('Available Trips'), findsOneWidget);
    expect(find.text('Departure: 05:00'), findsOneWidget);
    expect(find.text('Departure: 08:00'), findsOneWidget);
  });
}
