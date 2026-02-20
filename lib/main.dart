import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  bool isDark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDark ? ThemeData.dark() : ThemeData.light(),
      home: CalculatorScreen(
        toggleTheme: () {
          setState(() {
            isDark = !isDark;
          });
        },
        isDark: isDark,
      ),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDark;

  const CalculatorScreen({
    super.key,
    required this.toggleTheme,
    required this.isDark,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String display = "0";
  String expression = "";
  List<String> history = [];

  void onButtonPressed(String value) {
    setState(() {
      if (value == "C") {
        display = "0";
        expression = "";
      } else if (value == "DEL") {
        if (expression.isNotEmpty) {
          expression = expression.substring(0, expression.length - 1);
          display = expression.isEmpty ? "0" : expression;
        }
      } else if (value == "=") {
        try {
          String result = _evaluate(expression);
          history.add("$expression = $result");
          display = result;
          expression = result;
        } catch (e) {
          display = "Error";
          expression = "";
        }
      } else if (value == "±") {
        if (expression.isNotEmpty) {
          if (expression.startsWith("-")) {
            expression = expression.substring(1);
          } else {
            expression = "-$expression";
          }
          display = expression;
        }
      } else if (value == "%") {
        if (expression.isNotEmpty) {
          double num = double.parse(expression);
          expression = (num / 100).toString();
          display = expression;
        }
      } else {
        expression += value;
        display = expression;
      }
    });
  }

  String _evaluate(String expr) {
    expr = expr.replaceAll("×", "*");
    expr = expr.replaceAll("÷", "/");

    if (expr.contains("/0")) {
      throw Exception("Division by zero");
    }

    final tokens = expr.split(RegExp(r'(?<=[-+*/])|(?=[-+*/])'));

    double result = double.parse(tokens[0]);

    for (int i = 1; i < tokens.length; i += 2) {
      String op = tokens[i];
      double num = double.parse(tokens[i + 1]);

      switch (op) {
        case "+":
          result += num;
          break;
        case "-":
          result -= num;
          break;
        case "*":
          result *= num;
          break;
        case "/":
          if (num == 0) throw Exception();
          result /= num;
          break;
      }
    }

    return result.toString();
  }

  Widget buildButton(String text, {Color? color, VoidCallback? onLongPress}) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: InkWell(
        onTap: () => onButtonPressed(text),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color:
                color ?? (widget.isDark ? Colors.grey[800] : Colors.blueGrey),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              text,
              style: const TextStyle(fontSize: 24, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<String> buttons = [
      "C",
      "±",
      "%",
      "÷",
      "7",
      "8",
      "9",
      "×",
      "4",
      "5",
      "6",
      "-",
      "1",
      "2",
      "3",
      "+",
      "0",
      ".",
      "DEL",
      "=",
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Graduate Calculator"),
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(20),
              child: Text(
                display,
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: GridView.builder(
              itemCount: buttons.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
              ),
              itemBuilder: (context, index) {
                return buildButton(
                  buttons[index],
                  onLongPress: buttons[index] == "DEL"
                      ? () {
                          setState(() {
                            display = "0";
                            expression = "";
                          });
                        }
                      : null,
                );
              },
            ),
          ),

          Expanded(
            child: Column(
              children: [
                const Text(
                  "History",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(history[index]),
                        onTap: () {
                          setState(() {
                            expression = history[index].split("=")[1].trim();
                            display = expression;
                          });
                        },
                      );
                    },
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      history.clear();
                    });
                  },
                  child: const Text("Clear History"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
