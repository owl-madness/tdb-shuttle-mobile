import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/seat_availability.dart';
import '../models/trip_model.dart';
import '../providers/booking_provider.dart';
import '../providers/language_provider.dart';

class SeatSelectionScreen extends StatefulWidget {
  const SeatSelectionScreen({
    super.key,
    required this.trip,
    required this.passengerCount,
    this.initialSelectedSeatNumbers = const [],
  });

  final TripModel trip;
  final int passengerCount;
  final List<int> initialSelectedSeatNumbers;

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  SeatAvailability? _availability;
  String? _errorMessage;
  bool _isLoading = true;
  final Set<int> _selectedSeatNumbers = {};

  @override
  void initState() {
    super.initState();
    _loadAvailability();
  }

  Future<void> _loadAvailability() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final availability = await context
          .read<BookingProvider>()
          .api
          .getSeatAvailability(widget.trip.id);
      if (!mounted) return;

      final validInitialSeats = widget.initialSelectedSeatNumbers.where(
        (seatNumber) =>
            seatNumber >= 1 &&
            seatNumber <= widget.trip.totalSeats &&
            !availability.bookedSeatNumbers.contains(seatNumber) &&
            !availability.unavailableSeatNumbers.contains(seatNumber),
      );

      setState(() {
        _availability = availability;
        _selectedSeatNumbers
          ..clear()
          ..addAll(validInitialSeats.take(widget.passengerCount));
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  void _toggleSeat(int seatNumber) {
    final availability = _availability;
    if (availability == null) return;

    if (_selectedSeatNumbers.contains(seatNumber)) {
      setState(() => _selectedSeatNumbers.remove(seatNumber));
      return;
    }

    if (availability.bookedSeatNumbers.contains(seatNumber) ||
        availability.unavailableSeatNumbers.contains(seatNumber) ||
        _selectedSeatNumbers.length >= widget.passengerCount) {
      return;
    }

    setState(() => _selectedSeatNumbers.add(seatNumber));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageProvider>().strings;
    final availability = _availability;

    return Scaffold(
      appBar: AppBar(title: Text(strings.seatSelectionTitle)),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(strings.loading),
                ],
              ),
            )
          : _errorMessage != null
          ? _buildError(strings)
          : availability == null
          ? const SizedBox.shrink()
          : _buildSeatPicker(strings, availability),
    );
  }

  Widget _buildError(AppStrings strings) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              strings.translateError(
                _errorMessage,
                fallback: strings.seatSelectionFailed,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _loadAvailability,
              icon: const Icon(Icons.refresh),
              label: Text(strings.tryAgain),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeatPicker(AppStrings strings, SeatAvailability availability) {
    final availableSeatCount =
        widget.trip.totalSeats -
        availability.bookedSeatNumbers.length -
        availability.unavailableSeatNumbers.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _LegendItem(
                color: Colors.green.shade600,
                label: strings.available,
              ),
              _LegendItem(color: Colors.blue.shade600, label: strings.selected),
              _LegendItem(color: Colors.grey.shade500, label: strings.booked),
              _LegendItem(
                color: Colors.red.shade600,
                label: strings.unavailable,
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                if (availableSeatCount == 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(strings.noSeatsAvailable),
                  )
                else if (availableSeatCount < widget.passengerCount)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(strings.notEnoughSeats),
                  ),
                _buildBusLayout(strings, availability),
                const SizedBox(height: 16),
                Text(
                  strings.seatSelectionSummary(
                    _selectedSeatNumbers.length,
                    widget.passengerCount,
                  ),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  _selectedSeatNumbers.isEmpty
                      ? strings.noSeatsSelected
                      : strings.seatNumbers(
                          _selectedSeatNumbers.toList()..sort(),
                        ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _selectedSeatNumbers.length == widget.passengerCount
                    ? () {
                        final seats = _selectedSeatNumbers.toList()..sort();
                        Navigator.pop(context, seats);
                      }
                    : null,
                child: Text(strings.continueBooking),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBusLayout(AppStrings strings, SeatAvailability availability) {
    final rows = (widget.trip.totalSeats + 3) ~/ 4;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFD8E2DA)),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 76,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3ED),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.drive_eta, color: Color(0xFF145C45)),
                  Text(strings.driver, style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
          ),
          const Divider(height: 24),
          for (var row = 0; row < rows; row++) ...[
            if (row > 0) const SizedBox(height: 8),
            Row(
              children: [
                for (var position = 0; position < 4; position++) ...[
                  if (position == 2) const SizedBox(width: 20),
                  if (position == 1 || position == 3) const SizedBox(width: 6),
                  _buildSeatButton(row * 4 + position + 1, availability),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSeatButton(int seatNumber, SeatAvailability availability) {
    final isSelected = _selectedSeatNumbers.contains(seatNumber);
    final isBooked = availability.bookedSeatNumbers.contains(seatNumber);
    final isUnavailable = availability.unavailableSeatNumbers.contains(
      seatNumber,
    );
    final isSelectable =
        seatNumber <= widget.trip.totalSeats &&
        (isSelected || (!isBooked && !isUnavailable));

    return Expanded(
      child: _SeatButton(
        seatNumber: seatNumber,
        isSelected: isSelected,
        isBooked: isBooked,
        isUnavailable: isUnavailable,
        onTap: isSelectable ? () => _toggleSeat(seatNumber) : null,
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _SeatButton extends StatelessWidget {
  const _SeatButton({
    required this.seatNumber,
    required this.isSelected,
    required this.isBooked,
    required this.isUnavailable,
    required this.onTap,
  });

  final int seatNumber;
  final bool isSelected;
  final bool isBooked;
  final bool isUnavailable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? Colors.blue.shade600
        : isBooked
        ? Colors.grey.shade500
        : isUnavailable
        ? Colors.red.shade600
        : Colors.green.shade600;

    return SizedBox(
      height: 52,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: ValueKey('seat-$seatNumber'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Center(
              child: Text(
                '$seatNumber',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
