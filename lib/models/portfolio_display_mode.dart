import 'package:flutter/material.dart';

enum PortfolioDisplayMode {
  grid,
  wheel;

  String get firestoreValue => name;

  static PortfolioDisplayMode fromFirestore(dynamic value) {
    if (value == PortfolioDisplayMode.wheel.name) return PortfolioDisplayMode.wheel;
    return PortfolioDisplayMode.grid;
  }

  String get label => switch (this) {
        PortfolioDisplayMode.grid => 'Grid',
        PortfolioDisplayMode.wheel => 'Wheel',
      };

  IconData get icon => switch (this) {
        PortfolioDisplayMode.grid => Icons.grid_view_rounded,
        PortfolioDisplayMode.wheel => Icons.view_carousel_rounded,
      };
}
