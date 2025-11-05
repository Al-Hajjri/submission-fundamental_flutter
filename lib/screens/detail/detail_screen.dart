import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restogo/provider/detail/favorite_icon_provider.dart';
import 'package:restogo/provider/detail/restaurant_detail_provider.dart';
import 'package:restogo/provider/home/restaurant_list_provider.dart';
import 'package:restogo/static/restaurant_detail_result_state.dart';
import 'package:restogo/screens/error/error_message_widget.dart';
import 'package:restogo/screens/detail/body_of_detail_screen_widget.dart';
import 'package:restogo/screens/detail/favorite_icon_widget.dart';
import 'package:restogo/static/restaurant_list_result_state.dart';

class DetailScreen extends StatefulWidget {
  final String id;
  const DetailScreen({super.key, required this.id});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<RestaurantDetailProvider>().fetchRestaurantDetail(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Restaurant Detail"),
        actions: [
          ChangeNotifierProvider(
            create: (context) => FavoriteIconProvider(),
            child: Consumer<RestaurantListProvider>(
              builder: (context, value, _) {
                return switch (value.resultState) {
                  RestaurantListLoadedState(data: var restaurantList) =>
                    FavoriteIconWidget(
                      resto: restaurantList.firstWhere(
                        (restaurant) => restaurant.id == widget.id,
                        orElse: () => restaurantList.first,
                      ),
                    ),
                  _ => const SizedBox(),
                };
              },
            ),
          ),
        ],
      ),
      body: Consumer<RestaurantDetailProvider>(
        builder: (context, value, _) {
          return switch (value.resultState) {
            RestaurantDetailLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            RestaurantDetailLoadedState(detailRestaurant: var resto) =>
              BodyOfDetailScreenWidget(resto: resto),

            RestaurantDetailErrorState(error: var message) =>
              ErrorMessageWidget(
                message: message,
                onRetry: () {
                  context
                      .read<RestaurantDetailProvider>()
                      .fetchRestaurantDetail(widget.id);
                },
              ),
            _ => const SizedBox(),
          };
        },
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
