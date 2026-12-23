import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/mock_api.dart';
import 'package:tdb_shuttle_mobile/models/booking_model.dart';

void main() {
  test('Retry with same idempotency key creates only one booking', () async {
    final api = MockApi(failureRate: 0, simulateDelay: false);

    api.seedTrips(DateTime(2026, 12, 24));
    final trip = api.trips.firstWhere(
      (item) => item.id == 'NLK-PMB-2026-12-24-8',
    );

    final request = BookingRequest(
      tripId: 'NLK-PMB-2026-12-24-8',
      name: 'Test User',
      phone: '9876543210',
      seats: 1,
      seatNumbers: [1],
      idempotencyKey: 'test-key-001',
    );

    final first = await api.createBooking(request);
    final second = await api.createBooking(request);

    expect(first.id, second.id);
    expect(first.seatNumbers, [1]);
    expect(api.bookings.length, 1);
    expect(trip.availableSeats, 37);
  });
}
