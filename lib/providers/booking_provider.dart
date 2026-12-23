import 'package:flutter/material.dart';

import '../api/mock_api.dart';
import '../models/booking_model.dart';

class BookingProvider extends ChangeNotifier {
  final MockApi api;

  BookingProvider(this.api);

  bool isLoading = false;
  bool isCancelling = false;

  String? errorMessage;
  String? cancellationError;

  BookingModel? booking;
  List<BookingModel> bookings = [];

  Future<bool> createBooking(BookingRequest request) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      booking = await api.createBooking(request);
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Search bookings using phone number.
  Future<void> searchBookings(String phone) async {
    isLoading = true;
    errorMessage = null;
    bookings = [];
    notifyListeners();

    try {
      bookings = await api.getBookings(phone);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Cancel a booking.
  Future<bool> cancelBooking(String bookingId) async {
    isCancelling = true;
    cancellationError = null;
    notifyListeners();

    try {
      await api.cancelBooking(bookingId);

      final index = bookings.indexWhere((item) => item.id == bookingId);

      if (index != -1) {
        bookings[index].isCancelled = true;
      }

      if (booking?.id == bookingId) {
        booking!.isCancelled = true;
      }

      return true;
    } catch (e) {
      cancellationError = e.toString();
      return false;
    } finally {
      isCancelling = false;
      notifyListeners();
    }
  }

  void clearSearchResults() {
    bookings = [];
    errorMessage = null;
    notifyListeners();
  }
}
