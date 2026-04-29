import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/neon_colors.dart';
import '../providers/calculator_provider.dart';
import '../widgets/animated_background.dart';
import '../widgets/glass_container.dart';
import '../widgets/neon_button.dart';
import '../widgets/display_panel.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen>
    with TickerProviderStateMixin {
  late AnimationController _sciExpandController;
  late Animation<double> _sciExpandAnim;

  @override
  void initState() {
    super.initState();
    _sciExpandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _sciExpandAnim = CurvedAnimation(
      parent: _sciExpandController,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _sciExpandController.dispose();
    super.dispose();
  }

  void _toggleScientific(CalculatorProvider calc) {
    calc.toggleScientific();
    if (calc.isScientificExpanded) {
      _sciExpandController.forward();
    } else {
      _sciExpandController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Consumer<CalculatorProvider>(
            builder: (context, calc, _) {
              return Column(
                children: [
                  // Top bar
                  _buildTopBar(calc),
                  // Display
                  Expanded(
                    flex: 3,
                    child: DisplayPanel(
                      expression: calc.expression,
                      result: calc.result,
                      onBackspace: calc.backspace,
                    ),
                  ),
                  // Scientific panel (animated expand)
                  SizeTransition(
                    sizeFactor: _sciExpandAnim,
                    axisAlignment: -1,
                    child: _buildScientificPanel(calc),
                  ),
                  // Main keypad
                  Expanded(
                    flex: calc.isScientificExpanded ? 4 : 5,
                    child: _buildKeypad(calc),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(CalculatorProvider calc) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          // Scientific toggle
          _TopBarChip(
            label: 'SCI',
            isActive: calc.isScientificExpanded,
            color: NeonColors.purple,
            onTap: () => _toggleScientific(calc),
          ),
          const SizedBox(width: 8),
          // Angle mode
          _TopBarChip(
            label: calc.isRadianMode ? 'RAD' : 'DEG',
            isActive: true,
            color: NeonColors.cyan,
            onTap: calc.toggleAngleMode,
          ),
          const Spacer(),
          // History button
          _TopBarChip(
            label: '🕐',
            isActive: false,
            color: NeonColors.neonOrange,
            onTap: () => _showHistorySheet(context, calc),
          ),
        ],
      ),
    );
  }

  Widget _buildScientificPanel(CalculatorProvider calc) {
    const sciColor = NeonColors.purple;
    const constColor = NeonColors.magenta;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          // Row 1: trig + sqrt
          Row(
            children: [
              _sciBtn('sin', sciColor, () => calc.appendFunction('sin')),
              _sciBtn('cos', sciColor, () => calc.appendFunction('cos')),
              _sciBtn('tan', sciColor, () => calc.appendFunction('tan')),
              _sciBtn('log', sciColor, () => calc.appendFunction('log')),
              _sciBtn('ln', sciColor, () => calc.appendFunction('ln')),
              _sciBtn('√', sciColor, () => calc.appendFunction('√')),
            ],
          ),
          // Row 2: constants + power
          Row(
            children: [
              _sciBtn('π', constColor, () => calc.appendConstant('π')),
              _sciBtn('ℯ', constColor, () => calc.appendConstant('ℯ')),
              _sciBtn('x²', sciColor, () => calc.appendSquared()),
              _sciBtn('xⁿ', sciColor, () => calc.appendPower()),
              _sciBtn('n!', sciColor, () => calc.appendFactorial()),
              _sciBtn(
                calc.isRadianMode ? 'RAD' : 'DEG',
                NeonColors.cyan,
                calc.toggleAngleMode,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sciBtn(String label, Color color, VoidCallback onPressed) {
    return Expanded(
      child: AspectRatio(
        aspectRatio: 1.6,
        child: NeonButton(
          label: label,
          onPressed: onPressed,
          glowColor: color,
          backgroundColor: NeonColors.btnFunction,
          fontSize: 15,
        ),
      ),
    );
  }

  Widget _buildKeypad(CalculatorProvider calc) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
      child: Column(
        children: [
          _keypadRow([
            _keyBtn('AC', NeonColors.neonOrange, NeonColors.btnClear,
                calc.clear),
            _keyBtn('⌫', NeonColors.neonOrange, NeonColors.btnClear,
                calc.backspace,
                icon: Icons.backspace_outlined),
            _keyBtn('( )', NeonColors.purple, NeonColors.btnFunction,
                calc.appendParenthesis),
            _keyBtn('÷', NeonColors.cyan, NeonColors.btnOperator,
                () => calc.appendOperator('÷')),
          ]),
          _keypadRow([
            _numBtn('7', calc),
            _numBtn('8', calc),
            _numBtn('9', calc),
            _keyBtn('×', NeonColors.cyan, NeonColors.btnOperator,
                () => calc.appendOperator('×')),
          ]),
          _keypadRow([
            _numBtn('4', calc),
            _numBtn('5', calc),
            _numBtn('6', calc),
            _keyBtn('−', NeonColors.cyan, NeonColors.btnOperator,
                () => calc.appendOperator('-')),
          ]),
          _keypadRow([
            _numBtn('1', calc),
            _numBtn('2', calc),
            _numBtn('3', calc),
            _keyBtn('+', NeonColors.cyan, NeonColors.btnOperator,
                () => calc.appendOperator('+')),
          ]),
          _keypadRow([
            _keyBtn('±', NeonColors.textSecondary, NeonColors.btnNumber,
                calc.toggleSign),
            _numBtn('0', calc),
            _keyBtn('.', NeonColors.textPrimary, NeonColors.btnNumber,
                () => calc.appendDigit('.')),
            _keyBtn('=', NeonColors.neonGreen, NeonColors.btnEquals,
                calc.evaluate),
          ]),
        ],
      ),
    );
  }

  Widget _keypadRow(List<Widget> buttons) {
    return Expanded(
      child: Row(children: buttons),
    );
  }

  Widget _numBtn(String digit, CalculatorProvider calc) {
    return Expanded(
      child: NeonButton(
        label: digit,
        onPressed: () => calc.appendDigit(digit),
        glowColor: NeonColors.textPrimary,
        textColor: NeonColors.textPrimary,
        backgroundColor: NeonColors.btnNumber,
        fontSize: 24,
      ),
    );
  }

  Widget _keyBtn(String label, Color glowColor, Color bgColor,
      VoidCallback onPressed,
      {IconData? icon}) {
    return Expanded(
      child: NeonButton(
        label: label,
        onPressed: onPressed,
        glowColor: glowColor,
        backgroundColor: bgColor,
        fontSize: label == '=' ? 28 : 20,
        icon: icon,
      ),
    );
  }



  // ─── History Bottom Sheet ───
  void _showHistorySheet(BuildContext context, CalculatorProvider calc) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.5,
          decoration: BoxDecoration(
            color: NeonColors.bgMedium.withValues(alpha: 0.95),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(
              color: NeonColors.neonOrange.withValues(alpha: 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: NeonColors.neonOrange.withValues(alpha: 0.1),
                blurRadius: 30,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: NeonColors.neonOrange.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Title + Clear
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Text(
                      'HISTORY',
                      style: TextStyle(
                        color: NeonColors.neonOrange,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 3,
                        shadows: [
                          Shadow(
                            color:
                                NeonColors.neonOrange.withValues(alpha: 0.5),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (calc.history.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          calc.clearHistory();
                          Navigator.pop(ctx);
                        },
                        child: Text(
                          'CLEAR ALL',
                          style: TextStyle(
                            color:
                                NeonColors.neonOrange.withValues(alpha: 0.7),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // List
              Expanded(
                child: calc.history.isEmpty
                    ? Center(
                        child: Text(
                          'No calculations yet',
                          style: TextStyle(
                            color: NeonColors.textDim,
                            fontSize: 16,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: calc.history.length,
                        itemBuilder: (ctx, i) {
                          final item = calc.history[i];
                          return GestureDetector(
                            onTap: () {
                              calc.reuseResult(item.result);
                              Navigator.pop(ctx);
                            },
                            child: GlassContainer(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(14),
                              borderColor: NeonColors.neonOrange
                                  .withValues(alpha: 0.1),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    item.expression,
                                    style: const TextStyle(
                                      color: NeonColors.textSecondary,
                                      fontSize: 14,
                                    ),
                                    textAlign: TextAlign.right,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '= ${item.result}',
                                    style: TextStyle(
                                      color: NeonColors.neonGreen,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w500,
                                      shadows: [
                                        Shadow(
                                          color: NeonColors.neonGreen
                                              .withValues(alpha: 0.3),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.right,
                                  ),
                                  Text(
                                    _formatTime(item.timestamp),
                                    style: const TextStyle(
                                      color: NeonColors.textDim,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(DateTime t) {
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }
}

// ─── Top bar chip widget ───
class _TopBarChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color color;
  final VoidCallback onTap;

  const _TopBarChip({
    required this.label,
    required this.isActive,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? color.withValues(alpha: 0.5)
                : NeonColors.glassBorder,
            width: 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.2),
                    blurRadius: 8,
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? color : NeonColors.textDim,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
