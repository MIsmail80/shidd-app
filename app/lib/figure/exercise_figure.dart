import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../design/motion.dart';
import '../design/theme.dart';
import '../workout/exercise.dart';
import 'pose.dart';

/// The app's own character, doing an exercise. It is drawn by code, so there
/// are no image files, and it faces the reading direction.
class ExerciseFigure extends StatefulWidget {
  const ExerciseFigure(
    this.kind, {
    super.key,
    this.accent = AppColors.red,
    this.phase,
  });

  final ExerciseKind kind;

  /// The colour of the shorts and headband.
  final Color accent;

  /// Where the figure is inside a rep; without it, the figure repeats by itself.
  final Animation<double>? phase;

  @override
  State<ExerciseFigure> createState() => _ExerciseFigureState();
}

class _ExerciseFigureState extends State<ExerciseFigure>
    with SingleTickerProviderStateMixin {
  late final _phase = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void didUpdateWidget(ExerciseFigure old) {
    super.didUpdateWidget(old);
    if (old.kind != widget.kind) _start();
  }

  void _start() {
    if (reduceMotion(context)) {
      // A still picture from the middle of the movement.
      _phase.value = 0.35;
      return;
    }
    final period = movementOf(widget.kind).period;
    // The shared clock keeps the movement continuous between two screens.
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    _phase
      ..value =
          now.inMicroseconds % period.inMicroseconds / period.inMicroseconds
      ..repeat(period: period);
  }

  @override
  void dispose() {
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: FigurePainter(
        movement: movementOf(widget.kind),
        phase: reduceMotion(context) ? _phase : widget.phase ?? _phase,
        accent: widget.accent,
        mirrored: Directionality.of(context) == TextDirection.rtl,
      ),
    ),
  );
}

class FigurePainter extends CustomPainter {
  FigurePainter({
    required this.movement,
    required this.phase,
    required this.accent,
    required this.mirrored,
  }) : super(repaint: phase);

  final Movement movement;
  final Animation<double> phase;
  final Color accent;
  final bool mirrored;

  static const _near = AppColors.text;
  static const _body = Color(0xFFD9D5CF);
  static const _far = Color(0xFF96928D);

  @override
  void paint(Canvas canvas, Size size) {
    final frame = movement.frame;
    final scale = min(size.width / frame.width, size.height / frame.height);
    // From here on, the canvas uses the pose's own coordinates.
    canvas.translate(size.width / 2, (size.height + frame.height * scale) / 2);
    canvas.scale(mirrored ? -scale : scale, -scale);
    canvas.translate(-frame.center.dx, 0);

    final pose = movement.pose(phase.value);
    final farShorts = Color.lerp(accent, Colors.black, 0.35)!;
    final front = pose.facingViewer;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(frame.center.dx, 0.02),
        width: frame.width * 0.86,
        height: 0.07,
      ),
      Paint()..color = const Color(0x40000000),
    );

    _drawArm(canvas, pose.farArm, front ? _near : _far);
    _drawLeg(
      canvas,
      pose.farLeg,
      front ? _near : _far,
      front ? accent : farShorts,
    );
    if (front) _drawLeg(canvas, pose.nearLeg, _near, accent);
    _drawTorso(canvas, pose);
    if (!front) _drawLeg(canvas, pose.nearLeg, _near, accent);
    _drawArm(canvas, pose.nearArm, _near);
    _drawHead(canvas, pose);
  }

  void _drawTorso(Canvas canvas, Pose pose) {
    final spine = pose.shoulder - pose.hip;
    final along = spine / spine.distance;
    final side = Offset(-along.dy, along.dx);
    final chest = pose.facingViewer ? 0.14 : 0.07;
    final waist = pose.facingViewer ? 0.07 : 0.05;
    // The neck, then a body that is wider at the chest than at the waist.
    _line(canvas, [pose.shoulder, pose.head], 0.1, _body);
    final shape = Path()
      ..addPolygon([
        pose.shoulder + side * chest - along * 0.05,
        pose.hip + side * waist,
        pose.hip - side * waist,
        pose.shoulder - side * chest - along * 0.05,
      ], true);
    canvas.drawPath(shape, Paint()..color = _body);
    canvas.drawPath(
      shape,
      Paint()
        ..color = _body
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.14
        ..strokeJoin = StrokeJoin.round,
    );
    _line(
      canvas,
      [pose.hip - side * waist, pose.hip + side * waist],
      0.19,
      accent,
    );
  }

  void _drawArm(Canvas canvas, Limb arm, Color color) {
    _line(canvas, [arm.root, arm.joint], 0.12, color);
    _line(canvas, [arm.joint, arm.end], 0.095, color);
    canvas.drawCircle(arm.end, 0.06, Paint()..color = color);
  }

  void _drawLeg(Canvas canvas, Limb leg, Color color, Color shorts) {
    _line(canvas, [leg.end, leg.tip], 0.085, color);
    _line(canvas, [leg.joint, leg.end], 0.12, color);
    _line(canvas, [leg.root, leg.joint], 0.155, color);
    _line(
      canvas,
      [leg.root, Offset.lerp(leg.root, leg.joint, 0.55)!],
      0.19,
      shorts,
    );
  }

  void _drawHead(Canvas canvas, Pose pose) {
    const radius = 0.125;
    final neck = pose.head - pose.shoulder;
    final up = neck / neck.distance;
    final face = Offset(up.dy, -up.dx);
    canvas.drawCircle(pose.head, radius, Paint()..color = _near);

    final band = pose.head + up * 0.035;
    final half = sqrt(radius * radius - 0.035 * 0.035);
    _line(
      canvas,
      [band - face * half, band + face * half],
      0.05,
      accent,
      cap: StrokeCap.butt,
    );
    if (pose.facingViewer) return;
    // The loose ends of the headband wave behind the head.
    final knot = band - face * half;
    final wave = 0.03 * sin(2 * pi * phase.value);
    for (final drop in [0.05, 0.11]) {
      final end = knot - face * 0.13 - up * (drop + wave);
      _line(
        canvas,
        // They rest on the ground when the figure lies down.
        [knot, Offset(end.dx, max(end.dy, 0.03))],
        0.035,
        accent,
      );
    }
  }

  void _line(
    Canvas canvas,
    List<Offset> points,
    double width,
    Color color, {
    StrokeCap cap = StrokeCap.round,
  }) => canvas.drawLine(
    points.first,
    points.last,
    Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = cap,
  );

  @override
  bool shouldRepaint(FigurePainter old) =>
      old.movement.pose != movement.pose ||
      old.phase != phase ||
      old.accent != accent ||
      old.mirrored != mirrored;
}
