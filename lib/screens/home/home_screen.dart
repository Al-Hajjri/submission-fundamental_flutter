import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restogo/screens/error/error_message_widget.dart';
import 'package:restogo/static/navigation_route.dart';
import 'package:restogo/static/restaurant_list_result_state.dart';
import 'restaurant_card_widget.dart';
import 'package:restogo/provider/home/restaurant_list_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<RestaurantListProvider>().fetchRestaurantList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "RestoGo",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<RestaurantListProvider>(
        builder: (context, value, _) {
          final state = value.resultState;

          if (state is RestaurantListLoadingState) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is RestaurantListLoadedState) {
            final restaurantList = state.data;

            final searchQuery = _searchController.text.trim().toLowerCase();
            final filteredRestaurants = searchQuery.isEmpty
                ? restaurantList
                : restaurantList.where((resto) {
                    final name = resto.name.toLowerCase();
                    final city = resto.city.toLowerCase();
                    return name.contains(searchQuery) ||
                        city.contains(searchQuery);
                  }).toList();

            return Column(
              children: [
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Material(
                    elevation: 2,
                    borderRadius: BorderRadius.circular(12),
                    child: TextField(
                      key: const ValueKey('searchTextFieldKey'),
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: "Search restaurant or city...",
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor:
                            Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF1E1E2E)
                            : const Color(0xFFF5F5F5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (query) {
                        context
                            .read<RestaurantListProvider>()
                            .updateSearchQuery(query);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (filteredRestaurants.isEmpty)
                  const Expanded(
                    child: Center(child: Text("Restaurants not   found")),
                  )
                else
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.90,
                          ),
                      itemCount: filteredRestaurants.length,
                      itemBuilder: (context, index) {
                        final resto = filteredRestaurants[index];
                        return RestoCard(
                          key: const ValueKey('searchResultItem'),
                          resto: resto,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              NavigationRoute.detailRoute.name,
                              arguments: resto.id,
                            );
                          },
                        );
                      },
                    ),
                  ),
              ],
            );
          } else if (state is RestaurantListErrorState) {
            return ErrorMessageWidget(
              message: state.error,
              onRetry: () =>
                  context.read<RestaurantListProvider>().fetchRestaurantList(),
            );
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
