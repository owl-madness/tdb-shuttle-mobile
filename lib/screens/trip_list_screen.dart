import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tdb_shuttle_mobile/screens/booking_form_screen.dart';

import '../providers/trip_provider.dart';

class TripListScreen extends StatefulWidget {
  const TripListScreen({super.key});

  @override
  State<TripListScreen> createState() => _TripListScreenState();
}

class _TripListScreenState extends State<TripListScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadData();
      }
    });
  }

  Future<void> _loadData() async {
    final provider = context.read<TripProvider>();

    await provider.loadRoutes();

    if (mounted) {
      await provider.loadTrips();
    }
  }

  Future<void> _selectDate(TripProvider provider) async {
    final date = await showDatePicker(
      context: context,
      initialDate: provider.selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 7)),
    );

    if (date != null) {
      await provider.selectDate(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nilakkal - Pamba Shuttle'),
        centerTitle: true,
      ),
      body: Consumer<TripProvider>(
        builder: (context, provider, child) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Route',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  initialValue: provider.selectedRouteId,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  hint: const Text('Select route'),
                  items: provider.routes.map((route) {
                    return DropdownMenuItem(
                      value: route.id,
                      child: Text(route.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      provider.selectRoute(value);
                    }
                  },
                ),

                const SizedBox(height: 16),

                OutlinedButton.icon(
                  onPressed: () => _selectDate(provider),
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    '${provider.selectedDate.day}/'
                    '${provider.selectedDate.month}/'
                    '${provider.selectedDate.year}',
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Available Trips',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                Expanded(child: _buildTripList(provider)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTripList(TripProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(provider.errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: provider.retry,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (provider.trips.isEmpty) {
      return const Center(child: Text('No trips available for this date.'));
    }

    return ListView.builder(
      itemCount: provider.trips.length,
      itemBuilder: (context, index) {
        final trip = provider.trips[index];

        final time =
            '${trip.departureTime.hour.toString().padLeft(2, '0')}:'
            '${trip.departureTime.minute.toString().padLeft(2, '0')}';

        final isDeparted = !trip.departureTime.isAfter(DateTime.now());

        final canBook = trip.availableSeats > 0 && !isDeparted;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.directions_bus),
            title: Text('Departure: $time'),
            subtitle: Text('${trip.availableSeats} seats available'),
            trailing: Text(
              isDeparted
                  ? 'Departed'
                  : trip.availableSeats == 0
                  ? 'Full'
                  : 'Book',
              style: TextStyle(color: canBook ? Colors.green : Colors.red),
            ),
            onTap: canBook
                ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookingFormScreen(trip: trip),
                      ),
                    );
                  }
                : null,
          ),
        );
      },
    );
  }
}
