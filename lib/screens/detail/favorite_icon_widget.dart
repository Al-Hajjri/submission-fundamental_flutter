import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restogo/data/model/restaurant.dart';
import 'package:restogo/provider/detail/favorite_icon_provider.dart';
import 'package:restogo/provider/favorite/local_database_provider.dart';

class FavoriteIconWidget extends StatefulWidget {
  final Restaurant resto;
  const FavoriteIconWidget({super.key, required this.resto});

  @override
  State<FavoriteIconWidget> createState() => _FavoriteIconWidgetState();
}

class _FavoriteIconWidgetState extends State<FavoriteIconWidget> {
  @override
  void initState() {
    final localDatabaseProvider = context.read<LocalDatabaseProvider>();
    final favoriteIconProvider = context.read<FavoriteIconProvider>();

    Future.microtask(() async {
      await localDatabaseProvider.loadRestaurantById((widget.resto.id));
      final value = localDatabaseProvider.checkItemFavorite((widget.resto.id));
      favoriteIconProvider.isFavorite = value;
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () async {
        final localDatabaseProvider = context.read<LocalDatabaseProvider>();
        final favoriteIconProvider = context.read<FavoriteIconProvider>();
        final isFavoriteed = favoriteIconProvider.isFavorite;

        if (!isFavoriteed) {
          await localDatabaseProvider.saveRestaurant(widget.resto);
        } else {
          await localDatabaseProvider.removeRestaurantById((widget.resto.id));
        }
        if (!mounted) return;
        favoriteIconProvider.isFavorite = !isFavoriteed;
        localDatabaseProvider.loadAllRestaurant();
      },
      icon: Icon(
        context.watch<FavoriteIconProvider>().isFavorite
            ? Icons.favorite
            : Icons.favorite_outline,
        color: context.watch<FavoriteIconProvider>().isFavorite
            ? Colors.red
            : Colors.grey,
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
