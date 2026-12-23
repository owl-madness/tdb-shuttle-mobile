import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tdb_shuttle_mobile/models/trip_model.dart';
import 'package:tdb_shuttle_mobile/screens/my_bookings_screen.dart';

import '../providers/trip_provider.dart';
import '../screens/booking_form_screen.dart';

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
      if (!mounted) return;

      final provider = context.read<TripProvider>();

      if (provider.routes.isEmpty) {
        provider.loadRoutes().then((_) {
          if (mounted) provider.loadTrips();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TDB Shuttle',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              'Nilakkal • Pamba pilgrimage service',
              style: TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.info_outline),
            tooltip: 'Information',
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.confirmation_number_outlined),
            tooltip: 'My Bookings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<TripProvider>(
        builder: (context, provider, child) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
            children: [
              _buildWelcomeCard(),
              const SizedBox(height: 24),

              const Text(
                'Your journey',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF183D2F),
                ),
              ),
              const SizedBox(height: 14),

              _buildRouteSelector(provider),
              const SizedBox(height: 22),

              const Text(
                'Select travel date',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),

              _buildDateSelector(provider),
              const SizedBox(height: 26),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Available shuttles',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF183D2F),
                    ),
                  ),
                  Text(
                    '${provider.trips.length} trips',
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (provider.isLoading)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (provider.errorMessage != null)
                _buildError(provider)
              else if (provider.trips.isEmpty)
                _buildEmptyState()
              else
                ...provider.trips.map((trip) => _buildTripCard(context, trip)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF145C45), Color(0xFF237D5A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Travel with ease',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Book your shuttle and plan your pilgrimage.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(
            Icons.directions_bus_filled_rounded,
            color: Colors.white,
            size: 48,
          ),
        ],
      ),
    );
  }

  Widget _buildRouteSelector(TripProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select route',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: ValueKey(provider.selectedRouteId),
          initialValue: provider.selectedRouteId,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.route),
            hintText: 'Choose your route',
          ),
          items: provider.routes.map((route) {
            return DropdownMenuItem(value: route.id, child: Text(route.name));
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              provider.selectRoute(value);
            }
          },
        ),
      ],
    );
  }

  Widget _buildDateSelector(TripProvider provider) {
    final today = DateTime.now();

    return SizedBox(
      height: 78,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        itemBuilder: (context, index) {
          final date = DateTime(today.year, today.month, today.day + index);

          final selected =
              date.year == provider.selectedDate.year &&
              date.month == provider.selectedDate.month &&
              date.day == provider.selectedDate.day;

          return GestureDetector(
            onTap: () => provider.selectDate(date),
            child: Container(
              width: 58,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF145C45) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF145C45)
                      : const Color(0xFFE1E8E2),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    ['M', 'T', 'W', 'T', 'F', 'S', 'S'][date.weekday - 1],
                    style: TextStyle(
                      color: selected ? Colors.white70 : Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.black87,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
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

  Widget _buildTripCard(BuildContext context, TripModel trip) {
    final now = DateTime.now();
    final isDeparted = !trip.departureTime.isAfter(now);
    final isFull = trip.availableSeats <= 0;
    final canBook = !isDeparted && !isFull;

    final time =
        '${trip.departureTime.hour.toString().padLeft(2, '0')}:'
        '${trip.departureTime.minute.toString().padLeft(2, '0')}';

    final status = isDeparted
        ? 'Departed'
        : isFull
        ? 'Fully booked'
        : 'Available';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EDE9)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3ED),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.directions_bus_rounded,
                    color: Color(0xFF145C45),
                    size: 25,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        time,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF183D2F),
                        ),
                      ),
                      const Text(
                        'Departure time',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: canBook
                        ? const Color(0xFFE8F5EC)
                        : const Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: canBook
                          ? const Color(0xFF237D5A)
                          : Colors.red.shade700,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 26),
            Row(
              children: [
                const Icon(
                  Icons.event_seat_outlined,
                  size: 18,
                  color: Colors.black54,
                ),
                const SizedBox(width: 7),
                Text(
                  '${trip.availableSeats} seats remaining',
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 42,
                  child: FilledButton(
                    onPressed: canBook
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BookingFormScreen(trip: trip),
                              ),
                            );
                          }
                        : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF145C45),
                      disabledBackgroundColor: Colors.grey.shade300,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    child: Text(
                      isDeparted
                          ? 'Departed'
                          : isFull
                          ? 'Full'
                          : 'Book',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(TripProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 42,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 10),
            Text(provider.errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: provider.retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Padding(
      padding: EdgeInsets.all(30),
      child: Column(
        children: [
          Icon(Icons.directions_bus_outlined, size: 48, color: Colors.black38),
          SizedBox(height: 12),
          Text(
            'No trips available',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 5),
          Text(
            'Try selecting another date or route.',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
