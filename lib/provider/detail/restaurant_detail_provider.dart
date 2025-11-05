import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:restogo/data/api/api_services.dart';
import 'package:restogo/static/restaurant_detail_result_state.dart';

class RestaurantDetailProvider extends ChangeNotifier {
  final ApiServices _apiServices;
  RestaurantDetailProvider(this._apiServices);

  RestaurantDetailResultState _resultState = RestaurantDetailNoneState();
  RestaurantDetailResultState get resultState => _resultState;

  bool _isExpanded = false;
  bool get isExpanded => _isExpanded;

  void toggleReadmore() {
    _isExpanded = !_isExpanded;
    notifyListeners();
  }

  Future<void> fetchRestaurantDetail(String id) async {
    _resultState = RestaurantDetailLoadingState();
    notifyListeners();
    try {
      final result = await _apiServices.getRestaurantDetail(id);
      if (result.error) {
        _resultState = RestaurantDetailErrorState(result.message);
      } else {
        _resultState = RestaurantDetailLoadedState(result.detail);
      }
    } catch (e) {
      String errorMessage = "An unexpected error occurred.";
      if (e is SocketException) {
        errorMessage = "No internet connection. Check your network.";
      } else if (e is TimeoutException) {
        errorMessage =
            "The request to the server took too long. Please try again later.";
      } else {
        errorMessage = "Failed to load data. Please try again.";
      }
      _resultState = RestaurantDetailErrorState(errorMessage);
    }
    notifyListeners();
  }
}
