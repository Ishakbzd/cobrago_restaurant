import 'package:cobrago_restaurant/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class CobragoRestaurantApp extends StatelessWidget {
  const CobragoRestaurantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'COBRAGO Restaurant',
      theme: AppTheme.light(),
      home: const _BootstrapHome(),
    );
  }
}

class _BootstrapHome extends StatelessWidget {
  const _BootstrapHome();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('COBRAGO Restaurant')),
    );
  }
}
