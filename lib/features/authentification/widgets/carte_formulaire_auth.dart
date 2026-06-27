import 'package:flutter/material.dart';

class CarteFormulaireAuth extends StatelessWidget {
  const CarteFormulaireAuth({
    super.key,
    required this.enfant,
  });

  final Widget enfant;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: enfant,
      ),
    );
  }
}
