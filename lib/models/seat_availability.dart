class SeatAvailability {
  const SeatAvailability({
    required this.bookedSeatNumbers,
    required this.unavailableSeatNumbers,
  });

  final Set<int> bookedSeatNumbers;
  final Set<int> unavailableSeatNumbers;
}
