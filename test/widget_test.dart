import 'package:flutter_test/flutter_test.dart';

import 'package:tdb_shuttle_mobile/api/mock_api.dart';
import 'package:tdb_shuttle_mobile/providers/trip_provider.dart';

void main() {
  test('Trip provider loads available trips', () async {
    final api = MockApi(failureRate: 0, simulateDelay: false);

    final provider = TripProvider(api);

    await provider.loadRoutes();
    await provider.loadTrips();

    expect(provider.routes.length, 3);
    expect(provider.trips.length, 6);
    expect(provider.selectedRouteId, 'NLK-PMB');
    expect(provider.isLoading, false);
  });
}
