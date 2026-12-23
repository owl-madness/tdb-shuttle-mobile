import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/booking_provider.dart';
import '../providers/trip_provider.dart';
import '../models/booking_model.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BookingProvider>().clearSearchResults();
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _searchBookings() async {
    final phone = _phoneController.text.trim();

    if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid 10-digit phone number')),
      );
      return;
    }

    await context.read<BookingProvider>().searchBookings(phone);
  }

  Future<void> _cancelBooking(BookingModel booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel booking?'),
        content: const Text('Are you sure you want to cancel this booking?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep booking'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final bookingProvider = context.read<BookingProvider>();
    final tripProvider = context.read<TripProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final success = await bookingProvider.cancelBooking(booking.id);

    if (!mounted) return;

    if (success) {
      await tripProvider.loadTrips();

      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(content: Text('Booking cancelled successfully')),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            bookingProvider.cancellationError ?? 'Cancellation failed',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();
    final tripProvider = context.watch<TripProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: const InputDecoration(
                      labelText: 'Phone number',
                      hintText: 'Enter booking phone number',
                      prefixIcon: Icon(Icons.phone),
                      border: OutlineInputBorder(),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: bookingProvider.isLoading
                          ? null
                          : _searchBookings,
                      child: const Text('Search bookings'),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: bookingProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : bookingProvider.errorMessage != null
                  ? Center(child: Text(bookingProvider.errorMessage!))
                  : bookingProvider.bookings.isEmpty
                  ? const Center(child: Text('No bookings found'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: bookingProvider.bookings.length,
                      itemBuilder: (context, index) {
                        final booking = bookingProvider.bookings[index];

                        final trip = tripProvider.api.trips
                            .where((item) => item.id == booking.tripId)
                            .firstOrNull;

                        final route = trip == null
                            ? null
                            : tripProvider.api.routes
                                  .where((item) => item.id == trip.routeId)
                                  .firstOrNull;

                        final isCancelled = booking.isCancelled;
                        final hasDeparted =
                            trip == null ||
                            !trip.departureTime.isAfter(DateTime.now());

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      booking.id,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        isCancelled
                                            ? 'Cancelled'
                                            : hasDeparted
                                            ? 'Departed'
                                            : 'Confirmed',
                                      ),
                                      backgroundColor: isCancelled
                                          ? Colors.red.shade100
                                          : hasDeparted
                                          ? Colors.grey.shade200
                                          : Colors.green.shade100,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  route?.name ?? 'Trip unavailable',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (trip != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'Departure: ${trip.departureTime.toString().substring(0, 16)}',
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Text('Passenger: ${booking.name}'),
                                Text('Phone: ${booking.phone}'),
                                Text('Passengers: ${booking.seats}'),
                                if (!isCancelled && !hasDeparted) ...[
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton(
                                      onPressed: bookingProvider.isCancelling
                                          ? null
                                          : () => _cancelBooking(booking),
                                      child: const Text('Cancel booking'),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
