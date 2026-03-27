import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'health_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => HealthProvider()..init(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Text('Heart Monitor App'),
        ),
      ),
    );
  }
}
