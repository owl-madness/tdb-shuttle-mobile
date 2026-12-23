import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tdb_shuttle_mobile/api/mock_api.dart';
import 'package:tdb_shuttle_mobile/models/booking_model.dart';
import 'package:tdb_shuttle_mobile/models/trip_model.dart';
import 'package:tdb_shuttle_mobile/providers/booking_provider.dart';
import 'package:tdb_shuttle_mobile/providers/language_provider.dart';
import 'package:tdb_shuttle_mobile/screens/seat_selection_screen.dart';

void main() {
  testWidgets('available seats can be selected and deselected', (tester) async {
    final api = _createApi();
    final trip = _trip(api);

    await tester.pumpWidget(_seatScreen(api, trip));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('seat-2')));
    await tester.pump();
    expect(find.text('Seat numbers: 2'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('seat-2')));
    await tester.pump();
    expect(find.text('No seats selected'), findsOneWidget);
  });

  testWidgets('selection cannot exceed the passenger count', (tester) async {
    final api = _createApi();
    final trip = _trip(api);

    await tester.pumpWidget(_seatScreen(api, trip));
    await tester.pumpAndSettle();

    final continueButton = find.widgetWithText(FilledButton, 'Continue');
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('seat-2')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('seat-3')));
    await tester.pump();

    expect(find.text('1 of 1 seats selected'), findsOneWidget);
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNotNull);
  });

  testWidgets('booked seats cannot be selected', (tester) async {
    final api = _createApi();
    final trip = _trip(api);
    await api.createBooking(_request(trip.id, [1], 'existing-booking'));

    await tester.pumpWidget(_seatScreen(api, trip));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('seat-1')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('seat-5')));
    await tester.pump();

    expect(find.text('No seats selected'), findsOneWidget);
  });

  test('a seat cannot be allocated to two bookings', () async {
    final api = _createApi();
    final trip = _trip(api);
    final requests = [
      _request(trip.id, [2], 'first-booking'),
      _request(trip.id, [2], 'second-booking'),
    ];

    final outcomes = await Future.wait(
      requests.map((request) => _tryCreateBooking(api, request)),
    );

    expect(outcomes.where((created) => created), hasLength(1));
    expect(api.bookings, hasLength(1));
  });

  test('selected seat count must match passenger count', () async {
    final api = _createApi();
    final trip = _trip(api);
    final request = BookingRequest(
      tripId: trip.id,
      name: 'Test User',
      phone: '9876543210',
      seats: 2,
      seatNumbers: [1],
      idempotencyKey: 'mismatched-count',
    );

    await expectLater(api.createBooking(request), throwsA(isA<Exception>()));
    expect(api.bookings, isEmpty);
  });

  test('cancelling a booking restores its seats', () async {
    final api = _createApi();
    final trip = _trip(api);
    final booking = await api.createBooking(
      _request(trip.id, [3, 4], 'cancel-seat-booking'),
    );

    expect(trip.availableSeats, 36);
    expect(
      (await api.getSeatAvailability(trip.id)).bookedSeatNumbers,
      containsAll([3, 4]),
    );

    await api.cancelBooking(booking.id);

    expect(trip.availableSeats, 38);
    final availability = await api.getSeatAvailability(trip.id);
    expect(availability.bookedSeatNumbers, isNot(contains(3)));
    expect(availability.bookedSeatNumbers, isNot(contains(4)));
  });
}

MockApi _createApi() {
  final api = MockApi(failureRate: 0, simulateDelay: false);
  final tomorrow = DateTime.now().add(const Duration(days: 1));
  api.seedTrips(DateTime(tomorrow.year, tomorrow.month, tomorrow.day));
  return api;
}

TripModel _trip(MockApi api) => api.trips.firstWhere(
  (trip) => trip.routeId == 'NLK-PMB' && trip.departureTime.hour == 8,
);

BookingRequest _request(String tripId, List<int> seatNumbers, String key) {
  return BookingRequest(
    tripId: tripId,
    name: 'Test User',
    phone: '9876543210',
    seats: seatNumbers.length,
    seatNumbers: seatNumbers,
    idempotencyKey: key,
  );
}

Widget _seatScreen(MockApi api, TripModel trip) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => BookingProvider(api)),
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
    ],
    child: MaterialApp(
      home: SeatSelectionScreen(trip: trip, passengerCount: 1),
    ),
  );
}

Future<bool> _tryCreateBooking(MockApi api, BookingRequest request) async {
  try {
    await api.createBooking(request);
    return true;
  } on Exception {
    return false;
  }
}
