import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: Center(
        child: Text(
          'NUMBERS GAME',
          style: text.headlineLarge?.copyWith(
            color: colors.onSurface,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}
