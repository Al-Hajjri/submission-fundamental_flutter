import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:restogo/data/model/restaurant.dart';
import 'package:restogo/screens/home/restaurant_card_widget.dart';

void main() {
  const key = Key("RestoCardKey");
  late Widget widget;
  late Restaurant dummyRestaurant;

  setUp(() {
    dummyRestaurant = Restaurant(
      id: '2',
      name: 'Test Resto',
      description: 'This is another test restaurant',
      pictureId: 'pic2',
      city: 'City B',
      rating: 4.0,
    );

    widget = MaterialApp(
      home: Scaffold(
        body: RestoCard(key: key, resto: dummyRestaurant, onTap: () {}),
      ),
    );
  });

  group('RestoCard widget', () {
    testWidgets('should contain GestureDetector and display correct texts', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(widget);

        expect(find.byType(GestureDetector), findsOneWidget);
        expect(find.text('Test Resto'), findsOneWidget);
        expect(find.byType(Image), findsOneWidget);
        expect(find.text('City B'), findsOneWidget);
        expect(find.text('4.0'), findsOneWidget);
      });
    });

    testWidgets('onTap callback should be called when tapped', (tester) async {
      bool tapped = false;

      final tappableWidget = MaterialApp(
        home: Scaffold(
          body: RestoCard(
            key: key,
            resto: dummyRestaurant,
            onTap: () {
              tapped = true;
            },
          ),
        ),
      );

      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(tappableWidget);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Test Resto'));
        await tester.pumpAndSettle();

        expect(tapped, isTrue);
      });
    });
  });
}
