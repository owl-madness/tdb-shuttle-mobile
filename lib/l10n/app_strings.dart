class AppStrings {
  const AppStrings({required this.isMalayalam});

  final bool isMalayalam;

  String get appTitle => _text('TDB Shuttle', 'ടിഡിബി ഷട്ടിൽ');
  String get appSubtitle => _text(
    'Nilakkal • Pamba pilgrimage service',
    'നിലയ്ക്കൽ • പമ്പ തീർത്ഥാടന സർവീസ്',
  );
  String get information => _text('Information', 'വിവരങ്ങൾ');
  String get myBookings => _text('My Bookings', 'എന്റെ ബുക്കിങ്ങുകൾ');
  String get switchLanguage => _text('മലയാളം', 'English');
  String get welcomeTitle =>
      _text('Travel with ease', 'സുഖകരമായി യാത്ര ചെയ്യൂ');
  String get welcomeSubtitle => _text(
    'Book your shuttle and plan your pilgrimage.',
    'ഷട്ടിൽ ബുക്ക് ചെയ്ത് തീർത്ഥാടനം ആസൂത്രണം ചെയ്യൂ.',
  );
  String get yourJourney => _text('Your journey', 'നിങ്ങളുടെ യാത്ര');
  String get selectRoute => _text('Select route', 'റൂട്ട് തിരഞ്ഞെടുക്കുക');
  String get chooseRoute => _text('Choose your route', 'റൂട്ട് തിരഞ്ഞെടുക്കുക');
  String get selectTravelDate =>
      _text('Select travel date', 'യാത്രാ തീയതി തിരഞ്ഞെടുക്കുക');
  String get availableShuttles =>
      _text('Available shuttles', 'ലഭ്യമായ ഷട്ടിലുകൾ');
  String trips(int count) => _text('$count trips', '$count യാത്രകൾ');
  String get loading => _text('Loading...', 'ലോഡ് ചെയ്യുന്നു...');
  String get tryAgain => _text('Try again', 'വീണ്ടും ശ്രമിക്കുക');
  String get noTrips => _text('No trips available', 'യാത്രകൾ ലഭ്യമല്ല');
  String get tryAnotherDate => _text(
    'Try selecting another date or route.',
    'മറ്റൊരു തീയതിയോ റൂട്ടോ തിരഞ്ഞെടുക്കുക.',
  );
  String get departureTime => _text('Departure time', 'പുറപ്പെടുന്ന സമയം');
  String get available => _text('Available', 'ലഭ്യമാണ്');
  String get departed => _text('Departed', 'പുറപ്പെട്ടു');
  String get selected => _text('Selected', 'തിരഞ്ഞെടുത്തു');
  String get booked => _text('Booked', 'ബുക്ക് ചെയ്തു');
  String get unavailable => _text('Unavailable', 'ലഭ്യമല്ല');
  String get fullyBooked =>
      _text('Fully booked', 'സീറ്റുകൾ മുഴുവൻ ബുക്ക് ചെയ്തു');
  String get full => _text('Full', 'നിറഞ്ഞു');
  String get book => _text('Book', 'ബുക്ക് ചെയ്യുക');
  String seatsRemaining(int count) =>
      _text('$count seats remaining', '$count സീറ്റുകൾ ലഭ്യമാണ്');

  String get bookingTitle =>
      _text('Book your shuttle', 'ഷട്ടിൽ ബുക്ക് ചെയ്യുക');
  String get journeyLabel => _text('YOUR JOURNEY', 'നിങ്ങളുടെ യാത്ര');
  String get selectedTrip =>
      _text('Selected shuttle trip', 'തിരഞ്ഞെടുത്ത ഷട്ടിൽ യാത്ര');
  String departureAt(String time) =>
      _text('Departure at $time', '$time-ന് പുറപ്പെടും');
  String seatsAvailable(int count) =>
      _text('$count seats available', '$count സീറ്റുകൾ ലഭ്യമാണ്');
  String get passengerDetails =>
      _text('Passenger details', 'യാത്രക്കാരുടെ വിവരങ്ങൾ');
  String get enterDetails => _text(
    'Enter your details to confirm the booking.',
    'ബുക്കിംഗ് ഉറപ്പാക്കാൻ നിങ്ങളുടെ വിവരങ്ങൾ നൽകുക.',
  );
  String get fullName => _text('Full name', 'പൂർണ്ണമായ പേര്');
  String get phoneNumber => _text('Phone number', 'ഫോൺ നമ്പർ');
  String get enterPassengerName =>
      _text('Enter passenger name', 'യാത്രക്കാരന്റെ പേര് നൽകുക');
  String get validPhone => _text(
    'Enter a valid 10-digit phone number',
    'സാധുവായ 10 അക്ക ഫോൺ നമ്പർ നൽകുക',
  );
  String get numberOfPassengers =>
      _text('Number of passengers', 'യാത്രക്കാരുടെ എണ്ണം');
  String get passengers => _text('Passengers', 'യാത്രക്കാർ');
  String get confirmBooking =>
      _text('Confirm booking', 'ബുക്കിംഗ് ഉറപ്പാക്കുക');
  String get bookingConfirmed =>
      _text('Booking confirmed!', 'ബുക്കിംഗ് ഉറപ്പിച്ചു!');
  String get seatSelectionTitle =>
      _text('Choose your seats', 'സീറ്റുകൾ തിരഞ്ഞെടുക്കുക');
  String get driver => _text('Driver', 'ഡ്രൈവർ');
  String get selectedSeats => _text('Selected seats', 'തിരഞ്ഞെടുത്ത സീറ്റുകൾ');
  String get noSeatsSelected =>
      _text('No seats selected', 'സീറ്റുകളൊന്നും തിരഞ്ഞെടുത്തിട്ടില്ല');
  String get noSeatsAvailable => _text(
    'No seats are available for this trip.',
    'ഈ യാത്രയ്ക്ക് സീറ്റുകൾ ലഭ്യമല്ല.',
  );
  String get notEnoughSeats => _text(
    'Not enough seats are available for this passenger count.',
    'തിരഞ്ഞെടുത്ത യാത്രക്കാരുടെ എണ്ണത്തിന് മതിയായ സീറ്റുകൾ ലഭ്യമല്ല.',
  );
  String seatSelectionSummary(int selectedCount, int passengerCount) => _text(
    '$selectedCount of $passengerCount seats selected',
    '$passengerCount-ൽ $selectedCount സീറ്റുകൾ തിരഞ്ഞെടുത്തു',
  );
  String seatNumbers(List<int> seatNumbers) => _text(
    'Seat numbers: ${seatNumbers.join(', ')}',
    'സീറ്റ് നമ്പറുകൾ: ${seatNumbers.join(', ')}',
  );
  String bookingSuccess(String id, List<int> seatNumbers) => _text(
    'Your shuttle booking is successful.\n\n'
        'Booking ID: $id\n${this.seatNumbers(seatNumbers)}',
    'നിങ്ങളുടെ ഷട്ടിൽ ബുക്കിംഗ് വിജയിച്ചു.\n\n'
        'ബുക്കിംഗ് ഐഡി: $id\n${this.seatNumbers(seatNumbers)}',
  );
  String get done => _text('Done', 'ശരി');
  String get chooseSeats => _text('Choose seats', 'സീറ്റുകൾ തിരഞ്ഞെടുക്കുക');
  String get changeSeats => _text('Change seats', 'സീറ്റുകൾ മാറ്റുക');
  String get continueBooking => _text('Continue', 'തുടരുക');
  String get seatSelectionRequired => _text(
    'Select seats before confirming your booking.',
    'ബുക്കിംഗ് ഉറപ്പിക്കുന്നതിന് മുമ്പ് സീറ്റുകൾ തിരഞ്ഞെടുക്കുക.',
  );
  String seatCountMismatch(int count) => _text(
    'Select exactly $count seats to continue.',
    'തുടരാൻ കൃത്യമായി $count സീറ്റുകൾ തിരഞ്ഞെടുക്കുക.',
  );
  String get seatSelectionFailed => _text(
    'Could not load seats. Please try again.',
    'സീറ്റുകൾ ലോഡ് ചെയ്യാനായില്ല. വീണ്ടും ശ്രമിക്കുക.',
  );
  String get bookingFailed => _text(
    'Booking failed. Please try again.',
    'ബുക്കിംഗ് പരാജയപ്പെട്ടു. വീണ്ടും ശ്രമിക്കുക.',
  );

  String get phoneSearchHint =>
      _text('Enter booking phone number', 'ബുക്കിംഗിനുള്ള ഫോൺ നമ്പർ നൽകുക');
  String get searchBookings => _text('Search bookings', 'ബുക്കിങ്ങുകൾ തിരയുക');
  String get noBookings =>
      _text('No bookings found', 'ബുക്കിങ്ങുകൾ കണ്ടെത്തിയില്ല');
  String get cancelled => _text('Cancelled', 'റദ്ദാക്കി');
  String get confirmed => _text('Confirmed', 'ഉറപ്പിച്ചു');
  String get tripUnavailable => _text('Trip unavailable', 'യാത്ര ലഭ്യമല്ല');
  String departure(String time) =>
      _text('Departure: $time', 'പുറപ്പെടൽ: $time');
  String passenger(String name) =>
      _text('Passenger: $name', 'യാത്രക്കാരൻ: $name');
  String phone(String number) => _text('Phone: $number', 'ഫോൺ: $number');
  String passengerCount(int count) =>
      _text('Passengers: $count', 'യാത്രക്കാർ: $count');
  String get cancelBooking => _text('Cancel booking', 'ബുക്കിംഗ് റദ്ദാക്കുക');
  String get cancelBookingQuestion =>
      _text('Cancel booking?', 'ബുക്കിംഗ് റദ്ദാക്കണോ?');
  String get confirmCancel => _text(
    'Are you sure you want to cancel this booking?',
    'ഈ ബുക്കിംഗ് റദ്ദാക്കണമെന്ന് ഉറപ്പാണോ?',
  );
  String get keepBooking => _text('Keep booking', 'ബുക്കിംഗ് നിലനിർത്തുക');
  String get bookingCancelled =>
      _text('Booking cancelled successfully', 'ബുക്കിംഗ് വിജയകരമായി റദ്ദാക്കി');
  String get cancellationFailed =>
      _text('Cancellation failed', 'റദ്ദാക്കൽ പരാജയപ്പെട്ടു');
  String get searchFailed => _text(
    'Could not search bookings. Please try again.',
    'ബുക്കിങ്ങുകൾ തിരയാനായില്ല. വീണ്ടും ശ്രമിക്കുക.',
  );
  String get tripLoadFailed => _text(
    'Could not load trips. Please try again.',
    'യാത്രകൾ ലോഡ് ചെയ്യാനായില്ല. വീണ്ടും ശ്രമിക്കുക.',
  );

  String dayShort(int weekday) {
    const english = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const malayalam = ['തി', 'ചൊ', 'ബു', 'വ്യാ', 'വെ', 'ശ', 'ഞാ'];
    return (isMalayalam ? malayalam : english)[weekday - 1];
  }

  String translateError(String? error, {required String fallback}) {
    if (error == null || error.isEmpty) return fallback;
    if (!isMalayalam) return error;

    final message = error.replaceFirst('Exception: ', '');
    return switch (message) {
      'Something went wrong. Please try again.' => fallback,
      'Trip not found.' => 'യാത്ര കണ്ടെത്തിയില്ല.',
      'Invalid booking details.' => 'ബുക്കിംഗ് വിവരങ്ങൾ ശരിയല്ല.',
      'Trip already departed.' => 'യാത്ര ഇതിനകം പുറപ്പെട്ടു.',
      'Not enough seats available.' => 'ആവശ്യത്തിന് സീറ്റുകൾ ലഭ്യമല്ല.',
      'Booking not found.' => 'ബുക്കിംഗ് കണ്ടെത്തിയില്ല.',
      'Booking already cancelled.' => 'ബുക്കിംഗ് ഇതിനകം റദ്ദാക്കിയിട്ടുണ്ട്.',
      'Cannot cancel a departed trip.' => 'പുറപ്പെട്ട യാത്ര റദ്ദാക്കാനാവില്ല.',
      'Invalid seat selection.' => 'സീറ്റ് തിരഞ്ഞെടുപ്പ് ശരിയല്ല.',
      'Seat unavailable.' => 'ഈ സീറ്റ് ലഭ്യമല്ല.',
      'Seat already booked.' => 'ഈ സീറ്റ് ഇതിനകം ബുക്ക് ചെയ്തിട്ടുണ്ട്.',
      _ => fallback,
    };
  }

  String _text(String english, String malayalam) =>
      isMalayalam ? malayalam : english;
}
