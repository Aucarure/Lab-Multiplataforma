import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/calculator_provider.dart';
import 'screens/calculator_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NexCalcApp());
}

class NexCalcApp extends StatelessWidget {
  const NexCalcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CalculatorProvider()),
      ],
      child: MaterialApp(
        title: 'NexCalc',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const CalculatorScreen(),
      ),
    );
  }
}
