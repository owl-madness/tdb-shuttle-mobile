class BookingModel {
  final String id;
  final String tripId;
  final String name;
  final String phone;
  final int seats;
  final List<int> seatNumbers;
  final DateTime createdAt;
  bool isCancelled;

  BookingModel({
    required this.id,
    required this.tripId,
    required this.name,
    required this.phone,
    required this.seats,
    required this.seatNumbers,
    required this.createdAt,
    this.isCancelled = false,
  });
}

class BookingRequest {
  final String tripId;
  final String name;
  final String phone;
  final int seats;
  final List<int> seatNumbers;
  final String idempotencyKey;

  const BookingRequest({
    required this.tripId,
    required this.name,
    required this.phone,
    required this.seats,
    required this.seatNumbers,
    required this.idempotencyKey,
  });
}
