import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// One wave per rep: the done part is solid and ends in a red ball, the rest is
/// dotted. An exercise that is held still ([waves] is 0) gives a straight line.
class RepWave extends StatelessWidget {
  const RepWave({super.key, required this.waves, required this.progress});

  final double waves;

  /// From 0 to 1.
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 44),
    painter: _RepWavePainter(
      waves,
      progress,
      Directionality.of(context) == TextDirection.rtl,
    ),
  );
}

class _RepWavePainter extends CustomPainter {
  _RepWavePainter(this.waves, this._progress, this.rtl)
    : super(repaint: _progress);

  final double waves;
  final Animation<double> _progress;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final progress = _progress.value;
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    const ball = 6.0;
    final width = size.width - 2 * ball;
    final height = size.height / 2 - ball;
    Offset at(double t) => Offset(
      ball + width * t,
      size.height / 2 + height * cos(2 * pi * waves * t) * (waves == 0 ? 0 : 1),
    );

    final done = Path()..moveTo(at(0).dx, at(0).dy);
    for (var x = 1.0; x <= width * progress; x++) {
      final point = at(x / width);
      done.lineTo(point.dx, point.dy);
    }
    final dot = Paint()..color = AppColors.muted;
    // Closer dots on the steep parts would need the curve's length; this is
    // dense enough to read as a dotted wave.
    final step = waves == 0 ? 8.0 : 1.5;
    for (var x = width * progress + step; x <= width; x += step) {
      canvas.drawCircle(at(x / width), 0.9, dot);
    }
    canvas.drawPath(
      done,
      Paint()
        ..color = AppColors.text
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(at(progress), ball, Paint()..color = AppColors.red);
  }

  @override
  bool shouldRepaint(_RepWavePainter old) =>
      old.waves != waves || old._progress != _progress || old.rtl != rtl;
}
