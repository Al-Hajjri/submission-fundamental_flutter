import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:restogo/data/api/api_services.dart';
import 'package:restogo/data/model/restaurant_detail.dart';
import 'package:restogo/data/model/restaurant_detail_response.dart';
import 'package:restogo/provider/detail/restaurant_detail_provider.dart';
import 'package:restogo/static/restaurant_detail_result_state.dart';

class MockApiServices extends Mock implements ApiServices {}

void main() {
  late MockApiServices mockApiServices;
  late RestaurantDetailProvider provider;
  late RestaurantDetail mockRestaurantDetail;

  setUp(() {
    mockApiServices = MockApiServices();
    provider = RestaurantDetailProvider(mockApiServices);

    mockRestaurantDetail = RestaurantDetail(
      id: '1',
      name: 'Restoran A',
      description: 'This is a test restaurant',
      city: 'City A',
      address: 'Jl. Testing No.1',
      pictureId: 'pic1',
      categories: [],
      menu: Menu(foods: [], drinks: []),
      rating: 4.5,
      customerReviews: [],
    );
  });

  test('Initial state of the provider must be RestaurantDetailNoneState', () {
    expect(provider.resultState, isA<RestaurantDetailNoneState>());
  });

  test(
    'Should return RestaurantDetailLoadedState when API call is successful',
    () async {
      final mockResponse = RestaurantDetailResponse(
        error: false,
        message: 'success',
        detail: mockRestaurantDetail,
      );

      when(
        () => mockApiServices.getRestaurantDetail(any()),
      ).thenAnswer((_) async => mockResponse);

      await provider.fetchRestaurantDetail('1');

      expect(provider.resultState, isA<RestaurantDetailLoadedState>());
      expect(
        (provider.resultState as RestaurantDetailLoadedState).detailRestaurant,
        equals(mockRestaurantDetail),
      );
    },
  );

  test(
    'Should return RestaurantDetailErrorState when API call fails',
    () async {
      final mockResponse = RestaurantDetailResponse(
        error: true,
        message: 'Data not found',
        detail: mockRestaurantDetail,
      );
      when(
        () => mockApiServices.getRestaurantDetail(any()),
      ).thenAnswer((_) async => mockResponse);

      await provider.fetchRestaurantDetail('1');

      expect(provider.resultState, isA<RestaurantDetailErrorState>());
      expect(
        (provider.resultState as RestaurantDetailErrorState).error,
        'Data not found',
      );
    },
  );

  test(
    'Should return RestaurantDetailErrorState when API call throws SocketException',
    () async {
      when(
        () => mockApiServices.getRestaurantDetail(any()),
      ).thenThrow(SocketException('No internet'));

      await provider.fetchRestaurantDetail('1');

      expect(provider.resultState, isA<RestaurantDetailErrorState>());
      expect(
        (provider.resultState as RestaurantDetailErrorState).error,
        'No internet connection. Check your network.',
      );
    },
  );
}
