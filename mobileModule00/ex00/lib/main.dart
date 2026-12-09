import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(

      // Scaffold es la estructura básica de una pantalla.
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,

            children: [
              const Text(
                'A simple text',
                style: TextStyle(fontSize: 24),
              ),

              // Espacio entre el texto y el botón.
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () {
                  debugPrint('button pressed');
                },
                child: const Text('Click me'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}