import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/mock_api.dart';
import '../models/route_model.dart';
import '../models/trip_model.dart';

class TripProvider extends ChangeNotifier {
  final MockApi api;

  TripProvider(this.api);

  List<RouteModel> routes = [];
  List<TripModel> trips = [];

  String? selectedRouteId;
  DateTime selectedDate = DateTime.now();

  bool isLoading = false;
  String? errorMessage;

  // Identifies the latest trip request.
  int _requestId = 0;

  // Restore saved route and date.
  Future<void> restoreSelection() async {
    final prefs = await SharedPreferences.getInstance();

    selectedRouteId = prefs.getString('selectedRouteId');

    final savedDate = prefs.getString('selectedDate');

    if (savedDate != null) {
      selectedDate = DateTime.tryParse(savedDate) ?? DateTime.now();
    }
  }

  // Save route and date.
  Future<void> _saveSelection() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('selectedRouteId', selectedRouteId ?? '');

    await prefs.setString('selectedDate', selectedDate.toIso8601String());
  }

  Future<void> initialize({String? routeId, DateTime? date}) async {
    await restoreSelection();

    // Deep-link values take priority over saved preferences.
    if (routeId != null && routeId.isNotEmpty) {
      selectedRouteId = routeId;
    }

    if (date != null) {
      selectedDate = date;
    }

    await loadRoutes();
    await loadTrips();
  }

  Future<void> loadRoutes() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      routes = await api.getRoutes();

      // Use the first route if the saved route is invalid.
      if (!routes.any((route) => route.id == selectedRouteId)) {
        selectedRouteId = routes.isNotEmpty ? routes.first.id : null;
      }

      await _saveSelection();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTrips() async {
    final routeId = selectedRouteId;

    if (routeId == null) return;

    // Capture the current selection.
    final requestId = ++_requestId;
    final requestedDate = selectedDate;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await api.getTrips(routeId, requestedDate);

      // Ignore outdated responses.
      if (requestId != _requestId) return;

      trips = result;
    } catch (e) {
      if (requestId != _requestId) return;

      errorMessage = e.toString();
    } finally {
      if (requestId == _requestId) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> selectRoute(String routeId) async {
    if (routeId == selectedRouteId) return;

    selectedRouteId = routeId;

    await _saveSelection();
    await loadTrips();
  }

  Future<void> selectDate(DateTime date) async {
    selectedDate = DateTime(date.year, date.month, date.day);

    await _saveSelection();
    await loadTrips();
  }

  Future<void> retry() async {
    if (routes.isEmpty) {
      await loadRoutes();

      if (routes.isEmpty) return;
    }

    await loadTrips();
  }
}
