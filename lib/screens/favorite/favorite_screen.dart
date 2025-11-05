import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restogo/provider/favorite/local_database_provider.dart';
import 'package:restogo/screens/home/restaurant_card_widget.dart';
import 'package:restogo/static/navigation_route.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  @override
  void initState() {
    Future.microtask(() {
      if (mounted) {
        context.read<LocalDatabaseProvider>().loadAllRestaurant();
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Favorite",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<LocalDatabaseProvider>(
        builder: (context, value, _) {
          final favoriteList = value.restaurantList ?? [];
          return switch (favoriteList.isNotEmpty) {
            true => ListView.builder(
              itemCount: favoriteList.length,
              itemBuilder: (context, index) {
                final resto = favoriteList[index];
                return RestoCard(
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
            _ => const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Text("Belum ada restoran favorite")],
              ),
            ),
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
