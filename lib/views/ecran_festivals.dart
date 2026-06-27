import 'package:flutter/material.dart';

class EcranFestivals extends StatelessWidget {
  const EcranFestivals({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Festivals'),
      ),
      body: const Center(
        child: Text('Page Festivals'),
      ),
    );
  }
}
