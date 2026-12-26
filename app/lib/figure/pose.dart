import 'dart:math';
import 'dart:ui';

import '../workout/exercise.dart';

// Lengths are in metres, for a body about 1.8 m tall. x points the way the
// figure faces, y points up, and the ground is y = 0.
const _shin = 0.44, _thigh = 0.44, _torso = 0.52;
const _upperArm = 0.29, _forearm = 0.28, _neck = 0.21;
const _leg = _thigh + _shin, _arm = _upperArm + _forearm;

/// An arm or a leg: the joint in the middle is worked out from its two ends, so
/// the parts never stretch.
class Limb {
  factory Limb.arm(Offset shoulder, Offset hand, {double bend = -1}) =>
      Limb._between(shoulder, hand, _upperArm, _forearm, bend, Offset.zero);

  factory Limb.leg(
    Offset hip,
    Offset ankle, {
    double bend = 1,
    required Offset toe,
  }) => Limb._between(hip, ankle, _thigh, _shin, bend, toe);

  factory Limb._between(
    Offset root,
    Offset target,
    double upper,
    double lower,
    double bend,
    Offset toe,
  ) {
    final reach = target - root;
    final distance = reach.distance.clamp(0.01, upper + lower);
    final along = reach / reach.distance;
    final a =
        (upper * upper - lower * lower + distance * distance) / (2 * distance);
    final out = sqrt(max(0, upper * upper - a * a)) * bend;
    final end = root + along * distance;
    return Limb._(
      root,
      root + along * a + Offset(-along.dy, along.dx) * out,
      end,
      end + toe,
    );
  }

  const Limb._(this.root, this.joint, this.end, this.tip);

  final Offset root, joint, end, tip;
}

class Pose {
  const Pose({
    required this.shoulder,
    required this.hip,
    required this.head,
    required this.farArm,
    required this.nearArm,
    required this.farLeg,
    required this.nearLeg,
    this.facingViewer = false,
  });

  final Offset shoulder, hip, head;
  final Limb farArm, nearArm, farLeg, nearLeg;
  final bool facingViewer;
}

/// How one exercise moves.
class Movement {
  const Movement(this.period, this.frame, this.pose);

  /// The time of one full repetition.
  final Duration period;

  /// The area, in metres, that the whole movement fits in.
  final Rect frame;

  /// The pose at a point of the repetition, from 0 to 1.
  final Pose Function(double phase) pose;
}

const _floorFrame = Rect.fromLTRB(-0.15, 0, 1.75, 0.95);

Movement movementOf(ExerciseKind kind) => switch (kind) {
  ExerciseKind.pushUps => const Movement(
    Duration(milliseconds: 2200),
    _floorFrame,
    _pushUp,
  ),
  ExerciseKind.squats => const Movement(
    Duration(milliseconds: 2400),
    Rect.fromLTRB(-0.75, 0, 0.85, 1.9),
    _squat,
  ),
  ExerciseKind.jumpingJacks => const Movement(
    Duration(milliseconds: 1200),
    Rect.fromLTRB(-0.8, 0, 0.8, 2.15),
    _jumpingJack,
  ),
  ExerciseKind.mountainClimbers => const Movement(
    Duration(milliseconds: 1000),
    _floorFrame,
    _mountainClimber,
  ),
  ExerciseKind.crunches => const Movement(
    Duration(milliseconds: 2200),
    Rect.fromLTRB(-0.95, 0, 0.8, 0.95),
    _crunch,
  ),
  ExerciseKind.legRaises => const Movement(
    Duration(milliseconds: 2800),
    Rect.fromLTRB(-0.95, 0, 1.0, 1.1),
    _legRaise,
  ),
  ExerciseKind.plank => const Movement(
    Duration(milliseconds: 3600),
    _floorFrame,
    _plank,
  ),
};

/// Goes smoothly from 0 to 1 and back during one repetition.
double _swing(double phase) => (1 - cos(2 * pi * phase)) / 2;

double _mix(double a, double b, double t) => a + (b - a) * t;

double _degrees(double value) => value * pi / 180;

Offset _polar(double degrees, double length) =>
    Offset.fromDirection(_degrees(degrees), length);

const _far = Offset(0.06, 0.02);
const _ankleOnToes = Offset(0, 0.14);
const _toesDown = Offset(0.05, -0.1);

/// A straight body leaning on the toes, with the shoulders at [height].
({Offset shoulder, Offset hip, Offset head}) _straightBody(double height) {
  const length = _leg + _torso;
  final angle = asin((height - _ankleOnToes.dy) / length) * 180 / pi;
  final shoulder = _ankleOnToes + _polar(angle, length);
  return (
    shoulder: shoulder,
    hip: _ankleOnToes + _polar(angle, _leg),
    head: shoulder + _polar(angle + 8, _neck),
  );
}

Pose _pushUp(double phase) {
  final body = _straightBody(_mix(0.615, 0.24, _swing(phase)));
  const hand = Offset(1.32, 0.05);
  return Pose(
    shoulder: body.shoulder,
    hip: body.hip,
    head: body.head,
    farArm: Limb.arm(body.shoulder + _far, hand + _far),
    nearArm: Limb.arm(body.shoulder, hand),
    farLeg: Limb.leg(body.hip + _far, _ankleOnToes + _far, toe: _toesDown),
    nearLeg: Limb.leg(body.hip, _ankleOnToes, toe: _toesDown),
  );
}

Pose _squat(double phase) {
  final down = _swing(phase);
  final hip = Offset(_mix(-0.02, -0.4, down), _mix(0.965, 0.5, down));
  final shoulder = hip + _polar(90 - _mix(3, 38, down), _torso);
  final hand = shoulder + _polar(_mix(-78, 2, down), _arm * 0.995);
  const ankle = Offset(0, 0.09), toe = Offset(0.15, -0.04);
  return Pose(
    shoulder: shoulder,
    hip: hip,
    head: shoulder + _polar(90 - _mix(2, 18, down), _neck),
    farArm: Limb.arm(shoulder + _far, hand + _far),
    nearArm: Limb.arm(shoulder, hand),
    farLeg: Limb.leg(hip + _far, ankle + _far, toe: toe),
    nearLeg: Limb.leg(hip, ankle, toe: toe),
  );
}

Pose _jumpingJack(double phase) {
  final open = _swing(phase);
  final hop = 0.07 * pow(sin(2 * pi * phase), 2);
  final spread = _mix(0.1, 0.5, open);
  const hipSide = 0.08, shoulderSide = 0.17;
  final ankleY = 0.09 + hop;
  final hipY =
      ankleY + sqrt(pow(_leg * 0.995, 2) - pow(spread - hipSide, 2)).toDouble();
  final hip = Offset(0, hipY), shoulder = Offset(0, hipY + _torso);

  Limb arm(double side) {
    final hand = _polar(_mix(-74, 72, open), _arm * 0.995);
    final root = shoulder + Offset(side * shoulderSide, -0.03);
    return Limb.arm(root, root + Offset(side * hand.dx, hand.dy), bend: -side);
  }

  Limb leg(double side) => Limb.leg(
    hip + Offset(side * hipSide, 0),
    Offset(side * spread, ankleY),
    bend: side,
    toe: Offset(side * 0.08, -0.05),
  );

  return Pose(
    shoulder: shoulder,
    hip: hip,
    head: shoulder + const Offset(0, _neck),
    farArm: arm(-1),
    nearArm: arm(1),
    farLeg: leg(-1),
    nearLeg: leg(1),
    facingViewer: true,
  );
}

Pose _mountainClimber(double phase) {
  final body = _straightBody(0.6);
  final hip = body.hip + Offset(0, 0.03 + 0.09 * pow(sin(2 * pi * phase), 2));
  const hand = Offset(1.36, 0.05);

  Limb leg(double phase, Offset shift) {
    final drive = _swing(phase);
    final ankle = Offset(
      _mix(0, 0.78, drive),
      _mix(0.14, 0.2, drive) + 0.14 * sin(pi * drive),
    );
    return Limb.leg(
      hip + shift * 0.5,
      ankle + shift,
      toe: Offset.lerp(_toesDown, const Offset(0.08, -0.09), drive)!,
    );
  }

  return Pose(
    shoulder: body.shoulder,
    hip: hip,
    head: body.head,
    farArm: Limb.arm(body.shoulder + _far, hand + _far),
    nearArm: Limb.arm(body.shoulder, hand),
    farLeg: leg(phase + 0.5, _far),
    nearLeg: leg(phase, Offset.zero),
  );
}

const _lyingHip = Offset(0, 0.14);

Pose _crunch(double phase) {
  final up = _swing(phase);
  final shoulder = _lyingHip + _polar(180 - _mix(2, 29, up), _torso);
  final neck = _polar(180 - _mix(6, 46, up), _neck);
  final head = shoulder + neck;
  // Behind the head, on the side away from the face.
  final hand = head + Offset(-neck.dy, neck.dx) * 0.35;
  const ankle = Offset(0.55, 0.09), toe = Offset(0.14, -0.04);
  return Pose(
    shoulder: shoulder,
    hip: _lyingHip,
    head: head,
    farArm: Limb.arm(shoulder + _far, hand + _far),
    nearArm: Limb.arm(shoulder, hand),
    farLeg: Limb.leg(_lyingHip, ankle + _far, toe: toe),
    nearLeg: Limb.leg(_lyingHip, ankle, toe: toe),
  );
}

Pose _legRaise(double phase) {
  final angle = _mix(6, 84, _swing(phase));
  const shoulder = Offset(-_torso, 0.14);
  Limb leg(double angle) => Limb.leg(
    _lyingHip,
    _lyingHip + _polar(angle, _leg * 0.995),
    toe: _polar(angle + 65, 0.13),
  );
  return Pose(
    shoulder: shoulder,
    hip: _lyingHip,
    head: shoulder + _polar(176, _neck),
    farArm: Limb.arm(shoulder + _far, const Offset(0.08, 0.07)),
    nearArm: Limb.arm(shoulder, const Offset(0.02, 0.05)),
    farLeg: leg(angle - 3),
    nearLeg: leg(angle),
  );
}

Pose _plank(double phase) {
  final body = _straightBody(0.35 + 0.012 * _swing(phase));
  final elbow = Offset(body.shoulder.dx, 0.06);
  final hand = elbow + const Offset(_forearm, 0);
  return Pose(
    shoulder: body.shoulder,
    hip: body.hip,
    head: body.head,
    farArm: Limb.arm(body.shoulder + _far, hand + _far),
    nearArm: Limb.arm(body.shoulder, hand),
    farLeg: Limb.leg(body.hip + _far, _ankleOnToes + _far, toe: _toesDown),
    nearLeg: Limb.leg(body.hip, _ankleOnToes, toe: _toesDown),
  );
}
