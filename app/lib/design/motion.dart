import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Whether the phone asks apps to reduce motion.
bool reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// Fades and slides its child in, a little later for each [order].
class Entrance extends StatelessWidget {
  const Entrance({super.key, this.order = 0, required this.child});

  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    final delay = 70 * order;
    final total = delay + 450;
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 28 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// A number that counts up from zero when it appears.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key, required this.size});

  final int value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = bigNumber.copyWith(fontSize: size);
    if (reduceMotion(context)) return Text('$value', style: style);
    return Semantics(
      label: '$value',
      excludeSemantics: true,
      child: TweenAnimationBuilder(
        tween: Tween(begin: 0.0, end: value.toDouble()),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => Text('${value.round()}', style: style),
      ),
    );
  }
}
