import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:restogo/data/model/restaurant_add_review.dart';
import 'package:restogo/data/model/restaurant_add_review_response.dart';
import 'package:restogo/data/api/api_services.dart';
import 'package:restogo/provider/review/restaurant_add_review_provider.dart';
import 'package:restogo/static/restaurant_add_review_result_state.dart';

class MockApiServices extends Mock implements ApiServices {}

void main() {
  late MockApiServices mockApi;
  late RestaurantAddReviewProvider provider;

  setUp(() {
    mockApi = MockApiServices();
    provider = RestaurantAddReviewProvider(mockApi);
  });

  test('The initial state must be RestaurantAddReviewNoneState', () {
    expect(provider.resultState, isA<RestaurantAddReviewNoneState>());
  });

  test('Success adding review', () async {
    final fakeReview = CustomerReview(
      name: 'Test',
      review: 'Bagus',
      date: '2025-08-10',
    );
    final fakeResult = RestaurantAddReviewResponse(
      error: false,
      message: 'Success',
      customerReviews: [fakeReview],
    );
    when(
      () => mockApi.postRestaurantReview('1', 'Test', 'Bagus'),
    ).thenAnswer((_) async => fakeResult);

    final result = await provider.addRestaurantReview('1', 'Test', 'Bagus');

    expect(result, equals(fakeReview));
    expect(provider.resultState, isA<RestaurantAddReviewLoadedState>());
    expect(provider.isLoading, false);
  });

  test('Failed adding review', () async {
    final fakeResult = RestaurantAddReviewResponse(
      error: true,
      message: 'Error',
      customerReviews: [],
    );
    when(
      () => mockApi.postRestaurantReview('1', 'Test', 'Bagus'),
    ).thenAnswer((_) async => fakeResult);

    final result = await provider.addRestaurantReview('1', 'Test', 'Bagus');

    expect(result, isNull);
    expect(provider.resultState, isA<RestaurantAddReviewErrorState>());
    expect(provider.isLoading, false);
  });
}
