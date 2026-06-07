import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  static const String initial = "A simple text";
  static const String pressed = "Hello World!";
  String texto = initial;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              Text(
                texto,
                style: const TextStyle(fontSize: 24),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () {
                  setState(() {
                    if (texto == initial){
                      texto = pressed;
                    }
                    else {
                      texto = initial;
                    }
                  });
                },
                child: const Text("Click me"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}