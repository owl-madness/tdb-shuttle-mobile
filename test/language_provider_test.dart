import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tdb_shuttle_mobile/api/mock_api.dart';
import 'package:tdb_shuttle_mobile/providers/booking_provider.dart';
import 'package:tdb_shuttle_mobile/providers/language_provider.dart';
import 'package:tdb_shuttle_mobile/providers/trip_provider.dart';
import 'package:tdb_shuttle_mobile/screens/trip_list_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults to English and restores the saved language', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = LanguageProvider();

    await provider.loadLanguage();
    expect(provider.isMalayalam, isFalse);
    expect(provider.strings.appTitle, 'TDB Shuttle');

    await provider.toggleLanguage();
    expect(provider.isMalayalam, isTrue);
    expect(provider.strings.appTitle, 'ടിഡിബി ഷട്ടിൽ');

    final restoredProvider = LanguageProvider();
    await restoredProvider.loadLanguage();
    expect(restoredProvider.isMalayalam, isTrue);
  });

  testWidgets('switching language updates the trip list immediately', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final api = MockApi(failureRate: 0, simulateDelay: false);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => TripProvider(api)),
          ChangeNotifierProvider(create: (_) => BookingProvider(api)),
          ChangeNotifierProvider(
            create: (_) => LanguageProvider()..loadLanguage(),
          ),
        ],
        child: const MaterialApp(home: TripListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Travel with ease'), findsOneWidget);
    await tester.tap(find.text('മലയാളം'));
    await tester.pump();

    expect(find.text('സുഖകരമായി യാത്ര ചെയ്യൂ'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });
}
