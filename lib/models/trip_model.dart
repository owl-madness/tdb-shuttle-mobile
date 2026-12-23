class TripModel {
  final String id;
  final String routeId;
  final DateTime departureTime;
  final int totalSeats;
  int availableSeats;

  TripModel({
    required this.id,
    required this.routeId,
    required this.departureTime,
    required this.totalSeats,
    required this.availableSeats,
  });
}