
import 'package:flutter/material.dart';

import '../api/mock_api.dart';
import '../models/booking_model.dart';

class BookingProvider extends ChangeNotifier {
  final MockApi api;

  BookingProvider(this.api);

  bool isLoading = false;
  String? errorMessage;
  BookingModel? booking;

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
}
