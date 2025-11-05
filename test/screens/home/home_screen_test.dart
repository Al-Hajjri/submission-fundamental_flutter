import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:provider/provider.dart';
import 'package:restogo/data/model/restaurant.dart';
import 'package:restogo/provider/home/restaurant_list_provider.dart';
import 'package:restogo/screens/home/home_screen.dart';
import 'package:restogo/screens/home/restaurant_card_widget.dart';
import 'package:restogo/static/restaurant_list_result_state.dart';
import 'package:restogo/static/navigation_route.dart';

class MockRestaurantListProvider extends Mock
    implements RestaurantListProvider {}

void main() {
  late MockRestaurantListProvider mockProvider;
  late Widget widget;

  setUp(() {
    mockProvider = MockRestaurantListProvider();

    widget = MaterialApp(
      home: ChangeNotifierProvider<RestaurantListProvider>.value(
        value: mockProvider,
        child: const HomeScreen(),
      ),
      routes: {
        NavigationRoute.detailRoute.name: (context) =>
            const Scaffold(body: Text('Detail Page')),
      },
    );
  });

  group('HomeScreen widget', () {
    testWidgets('should display AppBar with title', (tester) async {
      when(() => mockProvider.fetchRestaurantList()).thenAnswer((_) async {});
      when(
        () => mockProvider.resultState,
      ).thenReturn(RestaurantListNoneState());

      await tester.pumpWidget(widget);

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('RestoGo'), findsOneWidget);
    });

    testWidgets('should call fetchRestaurantList on initState', (tester) async {
      when(() => mockProvider.fetchRestaurantList()).thenAnswer((_) async {});
      when(
        () => mockProvider.resultState,
      ).thenReturn(RestaurantListNoneState());

      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      verify(() => mockProvider.fetchRestaurantList()).called(1);
    });

    testWidgets('should display loading indicator when loading state', (
      tester,
    ) async {
      when(
        () => mockProvider.resultState,
      ).thenReturn(RestaurantListLoadingState());
      when(() => mockProvider.fetchRestaurantList()).thenAnswer((_) async {});

      await tester.pumpWidget(widget);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should display list of restaurants when loaded', (
      tester,
    ) async {
      final dummyRestaurants = [
        Restaurant(
          id: '1',
          name: 'Restoran A',
          description: 'This is a test restaurant',
          pictureId: 'pic1',
          city: 'City A',
          rating: 4.5,
        ),
      ];

      when(
        () => mockProvider.resultState,
      ).thenReturn(RestaurantListLoadedState(dummyRestaurants));
      when(() => mockProvider.fetchRestaurantList()).thenAnswer((_) async {});

      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(widget);
        await tester.pumpAndSettle();

        await tester.tap(find.byType(RestoCard));
        await tester.pumpAndSettle();

        expect(find.text('Detail Page'), findsOneWidget);
      });
    });

    testWidgets('should display error message and retry button', (
      tester,
    ) async {
      when(
        () => mockProvider.resultState,
      ).thenReturn(RestaurantListErrorState("Error occurred"));
      when(() => mockProvider.fetchRestaurantList()).thenAnswer((_) async {});

      await tester.pumpWidget(widget);

      expect(find.text('Error occurred'), findsOneWidget);

      final retryButton = find.byType(ElevatedButton);
      expect(retryButton, findsOneWidget);

      clearInteractions(mockProvider);

      await tester.tap(retryButton);
      await tester.pump();

      verify(() => mockProvider.fetchRestaurantList()).called(1);
    });
  });
}
