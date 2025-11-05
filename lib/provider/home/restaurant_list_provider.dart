import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:restogo/data/api/api_services.dart';
import 'package:restogo/data/model/restaurant.dart';
import 'package:restogo/static/restaurant_list_result_state.dart';

class RestaurantListProvider extends ChangeNotifier {
  final ApiServices _apiServices;

  RestaurantListProvider(this._apiServices);

  RestaurantListResultState _resultState = RestaurantListNoneState();
  RestaurantListResultState get resultState => _resultState;

  String _searchQuery = "";
  String get searchQuery => _searchQuery;

  List<Restaurant> _allRestaurants = [];
  List<Restaurant> get filteredRestaurants {
    if (_searchQuery.isEmpty) {
      return _allRestaurants;
    }
    return _allRestaurants.where((resto) {
      final name = resto.name.toLowerCase();
      final city = resto.city.toLowerCase();
      return name.contains(_searchQuery) || city.contains(_searchQuery);
    }).toList();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  Future<void> fetchRestaurantList() async {
    try {
      _resultState = RestaurantListLoadingState();
      notifyListeners();

      final result = await _apiServices.getRestaurantList().timeout(
        const Duration(seconds: 15),
      );
      if (result.error) {
        _resultState = RestaurantListErrorState(result.message);
      } else {
        _allRestaurants = result.restaurants;
        _resultState = RestaurantListLoadedState(result.restaurants);
      }
    } on SocketException {
      _resultState = RestaurantListErrorState(
        "No internet connection. Check your network.",
      );
    } on TimeoutException {
      _resultState = RestaurantListErrorState(
        "Connect to server timeout. Try again.",
      );
    } catch (e) {
      _resultState = RestaurantListErrorState(
        "Failed to fetch restaurant list. Try again.",
      );
    }
    notifyListeners();
  }
}
