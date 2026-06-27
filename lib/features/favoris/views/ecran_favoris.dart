import 'package:flutter/material.dart';

class EcranFavoris extends StatelessWidget {
  const EcranFavoris({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoris'),
      ),
      body: const Center(
        child: Text('Page Favoris'),
      ),
    );
  }
}
