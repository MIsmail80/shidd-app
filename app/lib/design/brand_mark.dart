import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// The logo: the shadda from the word "شدّ", which also reads as a wave of
/// reps. The Android icon in ic_mark.xml uses the same shape.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _BrandMarkPainter());
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    final path = Path()
      ..moveTo(7, 15)
      ..lineTo(7, 24)
      ..cubicTo(7, 37, 24, 37, 24, 24)
      ..lineTo(24, 19)
      ..lineTo(24, 24)
      ..cubicTo(24, 37, 41, 37, 41, 24)
      ..lineTo(41, 11);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.red
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_BrandMarkPainter oldDelegate) => false;
}
