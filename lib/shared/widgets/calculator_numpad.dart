import 'package:flutter/material.dart';

/// A calculator-style numpad for entering currency amounts.
///
/// Layout: 4 columns
///   [op]  [7]  [8]  [9]
///   [op]  [4]  [5]  [6]
///   [op]  [1]  [2]  [3]
///   [op]  [.]  [0]  [⌫]
///   [AC]       [✓ confirm]
///
/// Math operations on the left, confirm on the bottom right.
class CalculatorNumpad extends StatefulWidget {
  /// Initial value to show (e.g. "0.00")
  final double initialValue;

  /// Number of fraction digits for the currency.
  final int decimalDigits;

  /// Currency symbol shown in the display.
  final String currencySymbol;

  /// Called when the user confirms the amount.
  final ValueChanged<double> onConfirm;

  const CalculatorNumpad({
    super.key,
    this.initialValue = 0,
    this.decimalDigits = 2,
    this.currencySymbol = '\$',
    required this.onConfirm,
  });

  @override
  State<CalculatorNumpad> createState() => _CalculatorNumpadState();
}

class _CalculatorNumpadState extends State<CalculatorNumpad> {
  String _expression = '';
  String _display = '0';
  bool _hasResult = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialValue != 0) {
      _expression = _formatValue(widget.initialValue);
      _display = _expression;
    }
  }

  String _formatValue(double v) {
    final s = v.toStringAsFixed(widget.decimalDigits);
    // Strip trailing zeros after decimal
    if (s.contains('.')) {
      var trimmed = s.replaceAll(RegExp(r'0+$'), '');
      if (trimmed.endsWith('.')) {
        trimmed = trimmed.substring(0, trimmed.length - 1);
      }
      return trimmed.isEmpty ? '0' : trimmed;
    }
    return s;
  }

  double _evaluate(String expr) {
    // Simple expression parser: supports +, -, ×, ÷
    // Tokenize
    final tokens = <String>[];
    var buf = StringBuffer();

    for (var i = 0; i < expr.length; i++) {
      final ch = expr[i];
      if ('+-×÷'.contains(ch)) {
        if (buf.isNotEmpty) tokens.add(buf.toString());
        tokens.add(ch);
        buf = StringBuffer();
      } else {
        buf.write(ch);
      }
    }
    if (buf.isNotEmpty) tokens.add(buf.toString());

    if (tokens.isEmpty) return 0;

    // Parse numbers and ops
    final numbers = <double>[];
    final ops = <String>[];

    for (final t in tokens) {
      if ('+-×÷'.contains(t)) {
        ops.add(t);
      } else {
        numbers.add(double.tryParse(t) ?? 0);
      }
    }

    if (numbers.isEmpty) return 0;

    // First pass: × and ÷
    var i = 0;
    while (i < ops.length) {
      if (ops[i] == '×' || ops[i] == '÷') {
        final result =
            ops[i] == '×'
                ? numbers[i] * numbers[i + 1]
                : (numbers[i + 1] != 0 ? numbers[i] / numbers[i + 1] : 0.0);
        numbers[i] = result;
        numbers.removeAt(i + 1);
        ops.removeAt(i);
      } else {
        i++;
      }
    }

    // Second pass: + and -
    var result = numbers[0];
    for (var j = 0; j < ops.length; j++) {
      if (ops[j] == '+') {
        result += numbers[j + 1];
      } else if (ops[j] == '-') {
        result -= numbers[j + 1];
      }
    }

    return result;
  }

  void _onDigit(String d) {
    setState(() {
      if (_hasResult) {
        _expression = d;
        _hasResult = false;
      } else {
        if (_expression == '0' && d != '.') {
          _expression = d;
        } else {
          _expression += d;
        }
      }
      _updateDisplay();
    });
  }

  void _onOperator(String op) {
    setState(() {
      if (_expression.isEmpty) return;
      // If last char is already an operator, replace it
      final last = _expression[_expression.length - 1];
      if ('+-×÷'.contains(last)) {
        _expression = _expression.substring(0, _expression.length - 1) + op;
      } else {
        _hasResult = false;
        _expression += op;
      }
      _updateDisplay();
    });
  }

  void _onBackspace() {
    setState(() {
      if (_expression.isNotEmpty) {
        _expression = _expression.substring(0, _expression.length - 1);
      }
      _updateDisplay();
    });
  }

  void _onClear() {
    setState(() {
      _expression = '';
      _display = '0';
      _hasResult = false;
    });
  }

  void _onDecimalPoint() {
    // Find the last number segment
    final parts = _expression.split(RegExp(r'[+\-×÷]'));
    final lastPart = parts.isNotEmpty ? parts.last : '';
    if (lastPart.contains('.')) return; // Already has decimal
    _onDigit('.');
  }

  void _onConfirm() {
    final value = _evaluate(_expression);
    widget.onConfirm(value);
  }

  void _updateDisplay() {
    if (_expression.isEmpty) {
      _display = '0';
    } else {
      _display = _expression;
    }
  }

  double get _currentValue => _evaluate(_expression);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final hasOp = _expression.contains(RegExp(r'[+\-×÷]'));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Display ─────────────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (hasOp)
                Text(
                  '${widget.currencySymbol} ${_currentValue.toStringAsFixed(widget.decimalDigits)}',
                  style: tt.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant.withValues(alpha: 0.6),
                  ),
                ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  '${widget.currencySymbol} $_display',
                  style: tt.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        // ── Keypad grid ─────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
          child: Column(
            children: [
              _Row(
                children: [
                  _OpKey('÷', onTap: () => _onOperator('÷'), cs: cs),
                  _NumKey('7', onTap: () => _onDigit('7'), cs: cs),
                  _NumKey('8', onTap: () => _onDigit('8'), cs: cs),
                  _NumKey('9', onTap: () => _onDigit('9'), cs: cs),
                ],
              ),
              _Row(
                children: [
                  _OpKey('×', onTap: () => _onOperator('×'), cs: cs),
                  _NumKey('4', onTap: () => _onDigit('4'), cs: cs),
                  _NumKey('5', onTap: () => _onDigit('5'), cs: cs),
                  _NumKey('6', onTap: () => _onDigit('6'), cs: cs),
                ],
              ),
              _Row(
                children: [
                  _OpKey('−', onTap: () => _onOperator('-'), cs: cs),
                  _NumKey('1', onTap: () => _onDigit('1'), cs: cs),
                  _NumKey('2', onTap: () => _onDigit('2'), cs: cs),
                  _NumKey('3', onTap: () => _onDigit('3'), cs: cs),
                ],
              ),
              _Row(
                children: [
                  _OpKey('+', onTap: () => _onOperator('+'), cs: cs),
                  _NumKey('.', onTap: _onDecimalPoint, cs: cs),
                  _NumKey('0', onTap: () => _onDigit('0'), cs: cs),
                  _BackspaceKey(onTap: _onBackspace, cs: cs),
                ],
              ),
            ],
          ),
        ),

        // ── Bottom row: AC + Confirm ────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: _ActionKey(
                  label: 'AC',
                  onTap: _onClear,
                  color: cs.errorContainer,
                  textColor: cs.onErrorContainer,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 3,
                child: _ActionKey(
                  label: _currentValue.toStringAsFixed(widget.decimalDigits),
                  icon: Icons.check,
                  onTap: _onConfirm,
                  color: cs.primary,
                  textColor: cs.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Layout helpers ──────────────────────────────────────────────────

class _Row extends StatelessWidget {
  final List<Widget> children;
  const _Row({required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(child: children[i]),
          ],
        ],
      ),
    );
  }
}

class _NumKey extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final ColorScheme cs;
  const _NumKey(this.label, {required this.onTap, required this.cs});

  @override
  Widget build(BuildContext context) {
    return _KeyButton(
      onTap: onTap,
      color: cs.surfaceContainerHigh,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w500,
          color: cs.onSurface,
        ),
      ),
    );
  }
}

class _OpKey extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final ColorScheme cs;
  const _OpKey(this.label, {required this.onTap, required this.cs});

  @override
  Widget build(BuildContext context) {
    return _KeyButton(
      onTap: onTap,
      color: cs.secondaryContainer,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: cs.onSecondaryContainer,
        ),
      ),
    );
  }
}

class _BackspaceKey extends StatelessWidget {
  final VoidCallback onTap;
  final ColorScheme cs;
  const _BackspaceKey({required this.onTap, required this.cs});

  @override
  Widget build(BuildContext context) {
    return _KeyButton(
      onTap: onTap,
      color: cs.surfaceContainerHigh,
      child: Icon(Icons.backspace_outlined, size: 20, color: cs.onSurface),
    );
  }
}

class _ActionKey extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final Color color;
  final Color textColor;
  const _ActionKey({
    required this.label,
    this.icon,
    required this.onTap,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return _KeyButton(
      onTap: onTap,
      color: color,
      height: 52,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: textColor),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color color;
  final double height;
  const _KeyButton({
    required this.child,
    required this.onTap,
    required this.color,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Center(child: child)),
      ),
    );
  }
}
