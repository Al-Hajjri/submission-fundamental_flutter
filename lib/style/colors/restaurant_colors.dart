import 'package:flutter/material.dart';

enum RestaurantColors {
  blue("Blue", Colors.blueAccent);

  const RestaurantColors(this.name, this.color);

  final String name;
  final Color color;
}
