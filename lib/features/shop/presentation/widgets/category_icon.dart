import 'package:flutter/material.dart';

/// Icon for a product category. 'All' is the "every category" option.
IconData categoryIcon(String category) {
  switch (category) {
    case 'All':
      return Icons.apps_rounded;
    case 'Audio':
      return Icons.headphones_rounded;
    case 'Wearables':
      return Icons.watch_rounded;
    case 'Accessories':
      return Icons.cable_rounded;
    case 'Power':
      return Icons.battery_charging_full_rounded;
    default:
      return Icons.category_outlined;
  }
}
