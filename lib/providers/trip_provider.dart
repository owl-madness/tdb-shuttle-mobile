import 'package:flutter/material.dart';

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

  Future<void> loadRoutes() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      routes = await api.getRoutes();

      if (routes.isNotEmpty) {
        selectedRouteId ??= routes.first.id;
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTrips() async {
    if (selectedRouteId == null) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      trips = await api.getTrips(selectedRouteId!, selectedDate);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectRoute(String routeId) async {
    selectedRouteId = routeId;
    await loadTrips();
  }

  Future<void> selectDate(DateTime date) async {
    selectedDate = date;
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
