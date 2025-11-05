import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:restogo/data/api/api_services.dart';
import 'package:restogo/data/model/restaurant.dart';
import 'package:restogo/data/model/restaurant_list_response.dart';
import 'package:restogo/provider/home/restaurant_list_provider.dart';
import 'package:restogo/static/restaurant_list_result_state.dart';

class MockApiServices extends Mock implements ApiServices {}

void main() {
  late MockApiServices mockApiServices;
  late RestaurantListProvider provider;

  setUp(() {
    mockApiServices = MockApiServices();
    provider = RestaurantListProvider(mockApiServices);
  });
  test('Initial state should be RestaurantListNoneState', () {
    expect(provider.resultState, isA<RestaurantListNoneState>());
  });

  test(
    'Should return RestaurantListLoadedState when API call is successful',
    () async {
      final mockRestaurants = [
        Restaurant(
          id: '1',
          name: 'Restoran A',
          description: 'This is a test restaurant',
          pictureId: 'pic1',
          city: 'City A',
          rating: 4.5,
        ),
      ];

      final mockResponse = RestaurantListResponse(
        error: false,
        message: 'success',
        count: 2,
        restaurants: mockRestaurants,
      );
      when(
        () => mockApiServices.getRestaurantList(),
      ).thenAnswer((_) async => mockResponse);

      await provider.fetchRestaurantList();

      expect(provider.resultState, isA<RestaurantListLoadedState>());
      expect(
        (provider.resultState as RestaurantListLoadedState).data,
        equals(mockRestaurants),
      );
    },
  );
  test('Should return RestaurantListErrorState when API call fails', () async {
    final mockResponse = RestaurantListResponse(
      error: true,
      message: 'Data not found',
      count: 0,
      restaurants: [],
    );
    when(
      () => mockApiServices.getRestaurantList(),
    ).thenAnswer((_) async => mockResponse);

    await provider.fetchRestaurantList();

    expect(provider.resultState, isA<RestaurantListErrorState>());
    expect(
      (provider.resultState as RestaurantListErrorState).error,
      'Data not found',
    );
  });

  test(
    'Should return RestaurantListErrorState when no internet connection',
    () async {
      when(
        () => mockApiServices.getRestaurantList(),
      ).thenThrow(SocketException('No internet'));

      await provider.fetchRestaurantList();

      expect(provider.resultState, isA<RestaurantListErrorState>());
      expect(
        (provider.resultState as RestaurantListErrorState).error,
        'No internet connection. Check your network.',
      );
    },
  );
}
