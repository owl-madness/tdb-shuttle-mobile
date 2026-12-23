import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/booking_model.dart';
import '../models/trip_model.dart';
import '../providers/booking_provider.dart';
import '../providers/language_provider.dart';
import '../providers/trip_provider.dart';
import 'seat_selection_screen.dart';

class BookingFormScreen extends StatefulWidget {
  final TripModel trip;

  const BookingFormScreen({super.key, required this.trip});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  int seats = 1;
  List<int> selectedSeatNumbers = [];

  late final String _idempotencyKey;

  @override
  void initState() {
    super.initState();

    _idempotencyKey =
        '${widget.trip.id}-${DateTime.now().microsecondsSinceEpoch}';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _book() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedSeatNumbers.length != seats) return;

    final strings = context.read<LanguageProvider>().strings;
    final provider = context.read<BookingProvider>();
    final tripProvider = context.read<TripProvider>();
    final request = BookingRequest(
      tripId: widget.trip.id,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      seats: seats,
      seatNumbers: List.unmodifiable(selectedSeatNumbers),
      idempotencyKey: _idempotencyKey,
    );

    final success = await provider.createBooking(request);

    if (!mounted) return;

    if (success) {
      await tripProvider.loadTrips();
      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          icon: const Icon(
            Icons.check_circle,
            color: Color(0xFF237D5A),
            size: 52,
          ),
          title: Text(strings.bookingConfirmed),
          content: Text(
            strings.bookingSuccess(provider.booking!.id, selectedSeatNumbers),
            textAlign: TextAlign.center,
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context, true);
              },
              child: Text(strings.done),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _selectSeats() async {
    if (!_formKey.currentState!.validate()) return;

    final selected = await Navigator.push<List<int>>(
      context,
      MaterialPageRoute(
        builder: (_) => SeatSelectionScreen(
          trip: widget.trip,
          passengerCount: seats,
          initialSelectedSeatNumbers: selectedSeatNumbers,
        ),
      ),
    );

    if (!mounted || selected == null) return;

    setState(() => selectedSeatNumbers = selected);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageProvider>().strings;
    final time =
        '${widget.trip.departureTime.hour.toString().padLeft(2, '0')}:'
        '${widget.trip.departureTime.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(title: Text(strings.bookingTitle)),
      body: Consumer<BookingProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF145C45),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.journeyLabel,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(Icons.location_on, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              strings.selectedTrip,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              color: Colors.white70,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              strings.departureAt(time),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          strings.seatsAvailable(widget.trip.availableSeats),
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),

                  Text(
                    strings.passengerDetails,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF183D2F),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    strings.enterDetails,
                    style: TextStyle(color: Colors.black54),
                  ),

                  const SizedBox(height: 20),

                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: strings.fullName,
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return strings.enterPassengerName;
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: strings.phoneNumber,
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (value) {
                      if (value == null ||
                          !RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
                        return strings.validPhone;
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 26),

                  Text(
                    strings.numberOfPassengers,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE1E8E2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.people_outline,
                          color: Color(0xFF145C45),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(strings.passengers)),
                        IconButton(
                          onPressed: seats > 1
                              ? () => setState(() {
                                  seats--;
                                  selectedSeatNumbers = [];
                                })
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '$seats',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: seats < widget.trip.availableSeats
                              ? () => setState(() {
                                  seats++;
                                  selectedSeatNumbers = [];
                                })
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _selectSeats,
                      icon: const Icon(Icons.event_seat_outlined),
                      label: Text(
                        selectedSeatNumbers.isEmpty
                            ? strings.chooseSeats
                            : strings.changeSeats,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    selectedSeatNumbers.isEmpty
                        ? strings.seatSelectionRequired
                        : strings.seatNumbers(selectedSeatNumbers),
                    style: TextStyle(
                      color: selectedSeatNumbers.isEmpty
                          ? Colors.black54
                          : const Color(0xFF145C45),
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  if (provider.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      strings.translateError(
                        provider.errorMessage,
                        fallback: strings.bookingFailed,
                      ),
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],

                  const SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed:
                          provider.isLoading ||
                              selectedSeatNumbers.length != seats
                          ? null
                          : _book,
                      child: provider.isLoading
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(strings.loading),
                              ],
                            )
                          : Text(
                              strings.confirmBooking,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
