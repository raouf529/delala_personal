import 'package:flutter/material.dart';
import 'package:project/screens/splashscreen.dart';

class DelallaMarketplaceApp extends StatelessWidget {
  const DelallaMarketplaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Delalla Marketplace',
      theme: ThemeData(
        primaryColor: const Color(0xFFFFC107),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      home:
          const OnboardingFirstScreen(), // from here you navigate to LoginPage
    );
  }
}
