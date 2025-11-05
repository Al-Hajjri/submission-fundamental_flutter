import 'package:restogo/data/model/restaurant_detail.dart';

class RestaurantDetailResponse {
  bool error;
  String message;
  RestaurantDetail detail;

  RestaurantDetailResponse({
    required this.error,
    required this.message,
    required this.detail,
  });

  factory RestaurantDetailResponse.fromJson(Map<String, dynamic> json) {
    return RestaurantDetailResponse(
      error: json["error"],
      message: json["message"],
      detail: RestaurantDetail.fromJson(json["restaurant"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {"error": error, "message": message, "restaurant": detail.toJson()};
  }
}
