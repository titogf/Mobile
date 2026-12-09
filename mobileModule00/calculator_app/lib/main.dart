import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  static const Color appBarColor = Color.fromARGB(255, 102, 124, 138);
  static const Color displayColor = Color.fromARGB(255, 48, 68, 73);
  static const Color keyboardColor = Color.fromARGB(255, 102, 124, 138);

  static const List<String> buttons = [
    '7', '8', '9', 'C', 'AC',
    '4', '5', '6', '+', '-',
    '1', '2', '3', '*', '/',
    '0', '.', '00', '=',
  ];

  String expression = '0';
  String result = '0';

  Color getTextColor(String button) {
    if (button == 'AC' || button == 'C') {
      return Colors.red;
    }

    if ('+-*/='.contains(button)) {
      return Colors.white;
    }

    return const Color.fromARGB(255, 35, 55, 60);
  }

  void buttonPressed(String button) {
    setState(() {
      if (button == 'AC') {
        expression = '0';
        result = '0';
      } else if (button == 'C') {
        if (expression.length > 1) {
          expression = expression.substring(0, expression.length - 1);
        } else {
          expression = '0';
        }
      } else if (button == '=') {
        calculateResult();
      } else {
        if (expression == '0') {
          expression = button;
        } else {
          expression += button;
        }
      }
    });
  }

  void calculateResult() {
    try {
      ShuntingYardParser parser = ShuntingYardParser();
      Expression exp = parser.parse(expression);
      ContextModel contextModel = ContextModel();

      double eval = exp.evaluate(EvaluationType.REAL, contextModel);

      if (eval.isInfinite || eval.isNaN) {
        result = 'Error';
      } else {
        result = eval.toString();
      }
    } catch (e) {
      result = 'Error';
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextEditingController expressionController =
        TextEditingController(text: expression);

    final TextEditingController resultController =
        TextEditingController(text: result);

    return MaterialApp(
      home: Scaffold(
        backgroundColor: displayColor,
        appBar: AppBar(
          title: const Text('Calculator'),
          centerTitle: true,
          backgroundColor: appBarColor,
          titleTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                color: displayColor,
                padding: const EdgeInsets.only(right: 12, top: 8),
                child: Column(
                  children: [
                    TextField(
                      controller: expressionController,
                      readOnly: true,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: appBarColor,
                        fontSize: 24,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                    TextField(
                      controller: resultController,
                      readOnly: true,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: appBarColor,
                        fontSize: 24,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double buttonWidth = constraints.maxWidth / 5;
                  final double buttonHeight = constraints.maxHeight / 4;
                  final double fontSize =
                      constraints.maxHeight < 200 ? 14 : 22;

                  return Container(
                    color: keyboardColor,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: buttons.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        childAspectRatio: buttonWidth / buttonHeight,
                      ),
                      itemBuilder: (context, index) {
                        final String buttonText = buttons[index];

                        return TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: keyboardColor,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                            ),
                          ),
                          onPressed: () {
                            debugPrint('button pressed: $buttonText');
                            buttonPressed(buttonText);
                          },
                          child: Text(
                            buttonText,
                            style: TextStyle(
                              fontSize: fontSize,
                              color: getTextColor(buttonText),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}