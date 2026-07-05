import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:worldverse/app.dart';
import 'package:worldverse/core/storage/hive_boxes.dart';
import 'package:worldverse/features/favorites/data/models/favorite_place_model.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Hive.init('./test/.hive_test');
    Hive.registerAdapter(FavoritePlaceModelAdapter());
    await Hive.openBox<FavoritePlaceModel>(HiveBoxes.favorites);
    await Hive.openBox(HiveBoxes.settings);
    await Hive.openBox(HiveBoxes.searchHistory);
  });

  testWidgets('WorldVerse boots and shows the home screen title', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: WorldVerseApp()));
    await tester.pump();

    expect(find.text('WorldVerse'), findsWidgets);
    expect(find.text('The Entire World In Your Hands'), findsOneWidget);
  });
}
