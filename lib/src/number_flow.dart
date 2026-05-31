import 'package:flutter/widgets.dart';

import 'number_flow_defaults.dart';

/// A per-digit animated number ticker.
///
/// Renders [value] formatted as text, and on every value change animates the
/// individual characters that changed with a vertical roll: increasing values
/// roll up, decreasing values roll down. Non-digit characters (commas, decimal
/// separators, currency symbols) are placed by [format] and roll the same way
/// when they shift position.
///
/// ```dart
/// NumberFlow(
///   value: score,
///   format: NumberFlowDefaults.thousandsLong(),
/// )
/// ```
///
/// Slots are keyed from the right edge of the string, so a growing number
/// inserts a fresh leading character on the left instead of re-rolling the
/// existing leading digit.
class NumberFlow extends StatefulWidget {
  const NumberFlow({
    super.key,
    required this.value,
    this.format,
    this.textStyle,
    this.color,
    this.duration = NumberFlowDefaults.animationDuration,
    this.curve = Curves.easeInOut,
  });

  /// The current numeric value. Each change triggers the rolling animation.
  final num value;

  /// Turns [value] into the displayed string. Defaults to
  /// [NumberFlowDefaults.plainDouble]. Use [NumberFlowDefaults.thousands] or
  /// [NumberFlowDefaults.thousandsLong] for grouping, or supply your own for
  /// currency, units, percentages, etc.
  final String Function(num)? format;

  /// The text style applied to every character. Merged on top of the ambient
  /// [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Overrides the text color. Takes precedence over [textStyle].color.
  final Color? color;

  /// The duration of each per-character roll.
  final Duration duration;

  /// The curve of each per-character roll.
  final Curve curve;

  @override
  State<NumberFlow> createState() => _NumberFlowState();
}

class _NumberFlowState extends State<NumberFlow> {
  late num _last = widget.value;
  bool _increasing = true;

  @override
  void didUpdateWidget(covariant NumberFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _last) {
      _increasing = widget.value >= _last;
      _last = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final format = widget.format ?? NumberFlowDefaults.plainDouble;
    final text = format(widget.value);
    final style = DefaultTextStyle.of(context)
        .style
        .merge(widget.textStyle)
        .merge(widget.color != null ? TextStyle(color: widget.color) : null);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < text.length; i++)
          _DigitSlot(
            key: ValueKey<int>(text.length - 1 - i),
            char: text[i],
            increasing: _increasing,
            duration: widget.duration,
            curve: widget.curve,
            style: style,
          ),
      ],
    );
  }
}

class _DigitSlot extends StatefulWidget {
  const _DigitSlot({
    super.key,
    required this.char,
    required this.increasing,
    required this.duration,
    required this.curve,
    required this.style,
  });

  final String char;
  final bool increasing;
  final Duration duration;
  final Curve curve;
  final TextStyle style;

  @override
  State<_DigitSlot> createState() => _DigitSlotState();
}

class _DigitSlotState extends State<_DigitSlot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late Animation<double> _animation =
      CurvedAnimation(parent: _controller, curve: widget.curve);

  late String _current = widget.char;
  String _outgoing = '';

  @override
  void didUpdateWidget(covariant _DigitSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) {
      _controller.duration = widget.duration;
    }
    if (widget.curve != oldWidget.curve) {
      _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
    }
    if (widget.char != _current) {
      _outgoing = _current;
      _current = widget.char;
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _lineHeight() {
    final fontSize = widget.style.fontSize ?? 14.0;
    final height = widget.style.height;
    return height != null ? fontSize * height : fontSize * 1.2;
  }

  @override
  Widget build(BuildContext context) {
    final h = _lineHeight();
    return ClipRect(
      child: SizedBox(
        height: h,
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, _) {
            if (!_controller.isAnimating) {
              return Center(
                child: Text(_current, style: widget.style, softWrap: false),
              );
            }
            final t = _animation.value;
            final dir = widget.increasing ? 1.0 : -1.0;
            // Incoming char enters from the leading edge (+h, or -h when
            // decreasing) and settles at 0. Outgoing char leaves toward the
            // trailing edge.
            final newDy = dir * h * (1 - t);
            final oldDy = dir * -h * t;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Transform.translate(
                  offset: Offset(0, oldDy),
                  child: Center(
                    child:
                        Text(_outgoing, style: widget.style, softWrap: false),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, newDy),
                  child: Center(
                    child:
                        Text(_current, style: widget.style, softWrap: false),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
