import 'package:flutter/material.dart';
import '../core/engine/calculator_engine.dart';
import '../models/calculation.dart';

class CalculatorProvider extends ChangeNotifier {
  String _expression = '';
  String _result = '0';
  bool _isScientificExpanded = false;
  bool _isRadianMode = true;
  bool _hasEvaluated = false;
  final List<Calculation> _history = [];

  // Getters
  String get expression => _expression;
  String get result => _result;
  bool get isScientificExpanded => _isScientificExpanded;
  bool get isRadianMode => _isRadianMode;
  bool get hasEvaluated => _hasEvaluated;
  List<Calculation> get history => List.unmodifiable(_history);

  /// Append a digit or decimal point
  void appendDigit(String digit) {
    if (_hasEvaluated && !_isOperator(digit)) {
      _expression = '';
      _hasEvaluated = false;
    }
    _expression += digit;
    _evaluateRealTime();
    notifyListeners();
  }

  /// Append an operator (+, -, ×, ÷)
  void appendOperator(String op) {
    if (_hasEvaluated) {
      _hasEvaluated = false;
    }
    // Prevent double operators
    if (_expression.isNotEmpty) {
      String last = _expression[_expression.length - 1];
      if (_isOperator(last)) {
        _expression = _expression.substring(0, _expression.length - 1);
      }
    }
    _expression += op;
    notifyListeners();
  }

  /// Append a scientific function (sin, cos, etc.)
  void appendFunction(String func) {
    if (_hasEvaluated) {
      _expression = '';
      _hasEvaluated = false;
    }
    _expression += '$func(';
    notifyListeners();
  }

  /// Append a constant (π, e)
  void appendConstant(String constant) {
    if (_hasEvaluated) {
      _expression = '';
      _hasEvaluated = false;
    }
    _expression += constant;
    _evaluateRealTime();
    notifyListeners();
  }

  /// Smart parenthesis - adds ( or ) based on context
  void appendParenthesis() {
    if (_hasEvaluated) {
      _expression = '';
      _hasEvaluated = false;
    }

    int openCount = '('.allMatches(_expression).length;
    int closeCount = ')'.allMatches(_expression).length;

    if (openCount > closeCount &&
        _expression.isNotEmpty &&
        !_isOperator(_expression[_expression.length - 1]) &&
        _expression[_expression.length - 1] != '(') {
      _expression += ')';
    } else {
      _expression += '(';
    }
    _evaluateRealTime();
    notifyListeners();
  }

  /// Append percentage
  void appendPercent() {
    if (_expression.isNotEmpty) {
      // Convert the current expression to a percentage by dividing by 100
      _expression = '($_expression)/100';
      _evaluateRealTime();
      notifyListeners();
    }
  }

  /// Append squared
  void appendSquared() {
    if (_expression.isNotEmpty) {
      _expression += '²';
      _evaluateRealTime();
      notifyListeners();
    }
  }

  /// Append power
  void appendPower() {
    if (_expression.isNotEmpty) {
      _expression += '^';
      notifyListeners();
    }
  }

  /// Append factorial
  void appendFactorial() {
    if (_expression.isNotEmpty) {
      _expression += '!';
      _evaluateRealTime();
      notifyListeners();
    }
  }

  /// Toggle sign of current expression
  void toggleSign() {
    if (_expression.isEmpty) return;
    if (_expression.startsWith('-(') && _expression.endsWith(')')) {
      _expression = _expression.substring(2, _expression.length - 1);
    } else if (_expression.startsWith('-')) {
      _expression = _expression.substring(1);
    } else {
      _expression = '-($_expression)';
    }
    _evaluateRealTime();
    notifyListeners();
  }

  /// Clear everything
  void clear() {
    _expression = '';
    _result = '0';
    _hasEvaluated = false;
    notifyListeners();
  }

  /// Delete last character (backspace)
  void backspace() {
    if (_expression.isEmpty) return;
    _hasEvaluated = false;

    // Check if we need to remove a whole function name
    for (String func in ['sin', 'cos', 'tan', 'log', 'ln', 'sqrt', 'asin', 'acos', 'atan', '√']) {
      if (_expression.endsWith('$func(')) {
        _expression = _expression.substring(0, _expression.length - func.length - 1);
        _evaluateRealTime();
        notifyListeners();
        return;
      }
    }

    _expression = _expression.substring(0, _expression.length - 1);
    _evaluateRealTime();
    notifyListeners();
  }

  /// Evaluate the expression and commit to history
  void evaluate() {
    if (_expression.isEmpty) return;

    String evalResult = CalculatorEngine.evaluate(
      _expression,
      radians: _isRadianMode,
    );

    if (evalResult != 'Error') {
      _history.insert(
        0,
        Calculation(
          expression: _expression,
          result: evalResult,
          timestamp: DateTime.now(),
        ),
      );
      // Keep max 50 history items
      if (_history.length > 50) _history.removeLast();

      _result = evalResult;
      _expression = evalResult;
      _hasEvaluated = true;
    } else {
      _result = 'Error';
    }
    notifyListeners();
  }

  /// Reuse a result from history
  void reuseResult(String value) {
    if (_hasEvaluated || _expression.isEmpty) {
      _expression = value;
      _hasEvaluated = false;
    } else {
      _expression += value;
    }
    _evaluateRealTime();
    notifyListeners();
  }

  /// Clear history
  void clearHistory() {
    _history.clear();
    notifyListeners();
  }

  /// Toggle scientific mode expansion
  void toggleScientific() {
    _isScientificExpanded = !_isScientificExpanded;
    notifyListeners();
  }

  /// Toggle radian/degree mode
  void toggleAngleMode() {
    _isRadianMode = !_isRadianMode;
    _evaluateRealTime();
    notifyListeners();
  }

  // Internal real-time evaluation
  void _evaluateRealTime() {
    if (_expression.isEmpty) {
      _result = '0';
      return;
    }
    String evalResult = CalculatorEngine.evaluate(
      _expression,
      radians: _isRadianMode,
    );
    if (evalResult != 'Error') {
      _result = evalResult;
    }
  }

  bool _isOperator(String s) {
    return s == '+' || s == '-' || s == '×' || s == '÷' || s == '−';
  }
}
