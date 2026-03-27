// main.dart – App entry-point.
//
// Sets up ChangeNotifierProvider with HealthProvider and launches HomeScreen.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'health_provider.dart';
import 'home_screen.dart';

void main() {
  runApp(const HealthMonitorApp());
}

class HealthMonitorApp extends StatelessWidget {
  const HealthMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HealthProvider()..init(),
      child: MaterialApp(
        title: 'IoT Health Monitor',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          colorScheme: ColorScheme.dark(
            primary: Colors.greenAccent,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
