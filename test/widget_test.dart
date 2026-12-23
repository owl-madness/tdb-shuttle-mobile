import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

import 'package:tdb_shuttle_mobile/api/mock_api.dart';
import 'package:tdb_shuttle_mobile/providers/trip_provider.dart';
import 'package:tdb_shuttle_mobile/screens/trip_list_screen.dart';

void main() {
  testWidgets('Trip list displays available trips', (tester) async {
    final api = MockApi(failureRate: 0);
    final provider = TripProvider(api);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: TripListScreen()),
      ),
    );

    // Allow initial route and trip requests to finish.
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.text('TDB Shuttle'), findsOneWidget);
    expect(find.text('Available shuttles'), findsOneWidget);
    expect(find.text('05:00'), findsOneWidget);

    // Verify that multiple trips were loaded.
    expect(provider.trips.length, 6);
  });
}
