import 'package:flutter/widgets.dart';
import 'package:restogo/data/api/api_services.dart';
import 'package:restogo/static/restaurant_add_review_result_state.dart';
import 'package:restogo/data/model/restaurant_add_review.dart';

class RestaurantAddReviewProvider extends ChangeNotifier {
  final ApiServices _apiServices;
  RestaurantAddReviewProvider(this._apiServices);

  RestaurantAddReviewResultState _resultState = RestaurantAddReviewNoneState();
  RestaurantAddReviewResultState get resultState => _resultState;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<CustomerReview?> addRestaurantReview(
    String id,
    String name,
    String review,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _apiServices.postRestaurantReview(id, name, review);
      if (result.error) {
        _resultState = RestaurantAddReviewErrorState(result.message);
        return null;
      } else {
        final newReview = result.customerReviews.last;
        _resultState = RestaurantAddReviewLoadedState(newReview);
        return newReview;
      }
    } catch (e) {
      _resultState = RestaurantAddReviewErrorState(
        'Terjadi kesalahan: ${e.toString()}',
      );
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
