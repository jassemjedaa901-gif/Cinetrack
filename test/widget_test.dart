
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:cinetrack/main.dart';
import 'package:cinetrack/providers/watchlist_provider.dart';

void main() {
  testWidgets('CineTrack app starts', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => WatchlistProvider(),
        child: const CineTrackApp(),
      ),
    );

    expect(find.text('CineTrack'), findsOneWidget);
  });
}
