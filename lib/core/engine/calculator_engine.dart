import 'dart:math' as math;
import 'package:math_expressions/math_expressions.dart';

class CalculatorEngine {
  CalculatorEngine._();

  /// Evaluate a mathematical expression string and return the result as a formatted string.
  static String evaluate(String expression, {bool radians = true}) {
    if (expression.isEmpty) return '0';

    try {
      String prepared = _prepareExpression(expression, radians: radians);
      GrammarParser p = GrammarParser();
      Expression exp = p.parse(prepared);
      ContextModel cm = ContextModel();

      // Bind constants
      cm.bindVariable(Variable('pi'), Number(math.pi));
      cm.bindVariable(Variable('e'), Number(math.e));

      double result = exp.evaluate(EvaluationType.REAL, cm);

      if (result.isNaN) return 'Error';
      if (result.isInfinite) return result.isNegative ? '-∞' : '∞';

      return _formatResult(result);
    } catch (e) {
      return 'Error';
    }
  }



  /// Prepare the expression string for parsing.
  static String _prepareExpression(String expr, {bool radians = true}) {
    String s = expr;

    // Replace display symbols
    s = s.replaceAll('×', '*');
    s = s.replaceAll('÷', '/');
    s = s.replaceAll('π', 'pi');
    s = s.replaceAll('−', '-');

    // Handle special Euler display: replace standalone ℯ with e
    s = s.replaceAll('ℯ', 'e');

    // Replace √( with sqrt(
    s = s.replaceAll('√(', 'sqrt(');

    // Handle x² → (x)^2 pattern (single digit or paren group followed by ²)
    s = s.replaceAll('²', '^2');

    // Handle factorial: n! → _fact(n) - simplified, only single number
    s = _handleFactorials(s);

    // Auto-close unclosed parentheses
    int openCount = '('.allMatches(s).length;
    int closeCount = ')'.allMatches(s).length;
    for (int i = 0; i < openCount - closeCount; i++) {
      s += ')';
    }

    // Handle implicit multiplication: 2pi → 2*pi, 3( → 3*(, )2 → )*2
    s = _addImplicitMultiplication(s);

    // Handle degree mode for trig functions
    if (!radians) {
      s = _convertToDegrees(s);
    }

    return s;
  }

  static String _handleFactorials(String s) {
    // Simple factorial replacement: number! → factorial value
    // We'll compute factorials inline since math_expressions doesn't support them
    final regex = RegExp(r'(\d+)!');
    return s.replaceAllMapped(regex, (match) {
      int n = int.parse(match.group(1)!);
      if (n > 20) return 'NaN';
      return _factorial(n).toString();
    });
  }

  static int _factorial(int n) {
    if (n <= 1) return 1;
    return n * _factorial(n - 1);
  }

  static String _addImplicitMultiplication(String s) {
    String result = '';
    for (int i = 0; i < s.length; i++) {
      result += s[i];
      if (i < s.length - 1) {
        String curr = s[i];
        String next = s[i + 1];

        bool nextIsLetterOrOpen = RegExp(r'[a-zA-Z\(π]').hasMatch(next);

        // digit/)/pi followed by letter/( → insert *
        if ((RegExp(r'[\d\)]').hasMatch(curr) && nextIsLetterOrOpen) ||
            (curr == ')' && RegExp(r'[\d\(]').hasMatch(next))) {
          result += '*';
        }
      }
    }
    return result;
  }

  static String _convertToDegrees(String s) {
    // Wrap trig function arguments with degree-to-radian conversion
    for (String func in ['sin', 'cos', 'tan']) {
      s = s.replaceAll('$func(', '$func((pi/180)*');
    }
    return s;
  }

  static String _formatResult(double result) {
    // Check if it's effectively an integer
    if (result == result.truncateToDouble() && result.abs() < 1e15) {
      return result.toInt().toString();
    }

    // For very large or small numbers, use scientific notation
    if (result.abs() >= 1e12 || (result.abs() < 1e-6 && result != 0)) {
      return result.toStringAsExponential(6);
    }

    // Normal decimal formatting - remove trailing zeros
    String s = result.toStringAsFixed(10);
    s = s.replaceAll(RegExp(r'0+$'), '');
    s = s.replaceAll(RegExp(r'\.$'), '');
    return s;
  }
}
