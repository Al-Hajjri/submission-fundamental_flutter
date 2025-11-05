import 'package:restogo/data/model/restaurant_add_review.dart';

sealed class RestaurantAddReviewResultState {}

class RestaurantAddReviewNoneState extends RestaurantAddReviewResultState {}

class RestaurantAddReviewLoadingState extends RestaurantAddReviewResultState {}

class RestaurantAddReviewErrorState extends RestaurantAddReviewResultState {
  final String error;
  RestaurantAddReviewErrorState(this.error);
}

class RestaurantAddReviewLoadedState extends RestaurantAddReviewResultState {
  final CustomerReview customerReview;
  RestaurantAddReviewLoadedState(this.customerReview);
}
