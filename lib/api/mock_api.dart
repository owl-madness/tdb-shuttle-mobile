
import 'dart:math';

import 'package:tdb_shuttle_mobile/models/booking_model.dart';
import 'package:tdb_shuttle_mobile/models/route_model.dart';
import 'package:tdb_shuttle_mobile/models/trip_model.dart';

class MockApi {
  final Random _random = Random();
  final double failureRate;

  MockApi({this.failureRate = 0.2})
      : assert(failureRate >= 0 && failureRate <= 1);

  final List<RouteModel> routes = [
    const RouteModel(
      id: 'NLK-PMB',
      name: 'Nilakkal - Pamba',
      from: 'Nilakkal',
      to: 'Pamba',
    ),
    const RouteModel(
      id: 'PMB-NLK',
      name: 'Pamba - Nilakkal',
      from: 'Pamba',
      to: 'Nilakkal',
    ),
    const RouteModel(
      id: 'NLK-ERU',
      name: 'Nilakkal - Erumely',
      from: 'Nilakkal',
      to: 'Erumely',
    ),
  ];

  final List<TripModel> trips = [];
  final List<BookingModel> bookings = [];

  void seedTrips(DateTime tripDate) {
    int hour = 5;

    for (final route in routes) {
      final tripId =
          '${route.id}-${tripDate.year}-${tripDate.month}-${tripDate.day}-$hour';

      if (!trips.any((trip) => trip.id == tripId)) {
        trips.add(
          TripModel(
            id: tripId,
            routeId: route.id,
            departureTime: DateTime(
              tripDate.year,
              tripDate.month,
              tripDate.day,
              hour,
            ),
            totalSeats: 40,
            availableSeats: _getAvailableSeats(tripId),
          ),
        );
      }

      hour += 24 ~/ routes.length;
    }
  }

  int _getAvailableSeats(String tripId, [int totalSeats = 40]) {
    final bookedSeats = bookings
        .where(
          (booking) =>
              booking.tripId == tripId && !booking.isCancelled,
        )
        .fold<int>(
          0,
          (total, booking) => total + booking.seats,
        );

    return totalSeats - bookedSeats;
  }

  Future<void> _delay() async {
    await Future.delayed(
      Duration(milliseconds: 200 + _random.nextInt(1301)),
    );

    if (_random.nextDouble() < failureRate) {
      throw Exception('Something went wrong. Please try again.');
    }
  }

  Future<List<RouteModel>> getRoutes() async {
    await _delay();
    return routes;
  }

  Future<List<TripModel>> getTrips(
    String routeId,
    DateTime date,
  ) async {
    await _delay();

    seedTrips(date);

    final result = trips.where((trip) {
      return trip.routeId == routeId &&
          trip.departureTime.year == date.year &&
          trip.departureTime.month == date.month &&
          trip.departureTime.day == date.day;
    }).toList();

    // Keep displayed seat availability synchronised.
    for (final trip in result) {
      trip.availableSeats = _getAvailableSeats(
        trip.id,
        trip.totalSeats,
      );
    }

    return result;
  }

  Future<BookingModel> createBooking(
    BookingRequest request,
  ) async {
    await _delay();

    final tripIndex = trips.indexWhere(
      (trip) => trip.id == request.tripId,
    );

    if (tripIndex == -1) {
      throw Exception('Trip not found.');
    }

    final trip = trips[tripIndex];

    if (request.name.trim().isEmpty ||
        request.phone.trim().isEmpty ||
        request.seats <= 0) {
      throw Exception('Invalid booking details.');
    }

    if (!trip.departureTime.isAfter(DateTime.now())) {
      throw Exception('Trip already departed.');
    }

    final availableSeats = _getAvailableSeats(
      trip.id,
      trip.totalSeats,
    );

    if (request.seats > availableSeats) {
      throw Exception('Not enough seats available.');
    }

    final booking = BookingModel(
      id: 'BK${bookings.length + 1}',
      tripId: request.tripId,
      name: request.name.trim(),
      phone: request.phone.trim(),
      seats: request.seats,
      createdAt: DateTime.now(),
    );

    bookings.add(booking);

    trip.availableSeats = availableSeats - request.seats;

    return booking;
  }

  Future<List<BookingModel>> getBookings(String phone) async {
    await _delay();

    return bookings
        .where((booking) => booking.phone == phone.trim())
        .toList();
  }

  Future<void> cancelBooking(String bookingId) async {
    await _delay();

    final bookingIndex = bookings.indexWhere(
      (booking) => booking.id == bookingId,
    );

    if (bookingIndex == -1) {
      throw Exception('Booking not found.');
    }

    final booking = bookings[bookingIndex];

    if (booking.isCancelled) {
      throw Exception('Booking already cancelled.');
    }

    final tripIndex = trips.indexWhere(
      (trip) => trip.id == booking.tripId,
    );

    if (tripIndex == -1) {
      throw Exception('Trip not found.');
    }

    final trip = trips[tripIndex];

    if (!trip.departureTime.isAfter(DateTime.now())) {
      throw Exception('Cannot cancel a departed trip.');
    }

    booking.isCancelled = true;

    trip.availableSeats = _getAvailableSeats(
      trip.id,
      trip.totalSeats,
    );
  }
}
