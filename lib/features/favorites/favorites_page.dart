import 'package:flutter/material.dart';

/// Temporary screen. Saved cities come in a later step.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: const Center(child: Text('No favorites yet')),
    );
  }
}
