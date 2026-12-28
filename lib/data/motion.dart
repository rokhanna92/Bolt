import 'dart:math' as math;

// The moving figure that shows how an exercise is done. A pose places the
// hips and says where hands and feet go; elbows and knees are worked out from
// that, so planted feet stay planted while the rest moves. Units are roughly
// centimeters, y points up and the floor is y = 0. Seen from the side, the
// figure faces right.

typedef Pt = ({double x, double y});

/// Points on the figure that equipment can be attached to. The ones ending in
/// 2 are the far side, or the left of the screen from the front.
enum J {
  hip,
  hip2,
  shoulder,
  shoulder2,
  head,
  elbow,
  elbow2,
  hand,
  hand2,
  grip,
  knee,
  knee2,
  foot,
  foot2,
  toe,
  toe2,
  belly,

  /// Halfway between the hands.
  mid,

  /// The pose's own free point, for equipment that moves by itself.
  aux,
}

const _thigh = 42.0, _shin = 40.0, _torso = 50.0, _upper = 28.0, _fore = 27.0, _foot = 14.0, _hand = 10.0;

double _rad(double d) => d * math.pi / 180;

/// 0 is down, 90 forward (or outward from the front), 180 up.
Pt _dir(double deg) => (x: math.sin(_rad(deg)), y: -math.cos(_rad(deg)));

Pt _go(Pt p, double deg, double len) => (x: p.x + _dir(deg).x * len, y: p.y + _dir(deg).y * len);

double _mix(double a, double b, double t) => a + (b - a) * t;

/// An arm or a leg: either two angles or the point its end reaches for.
class Limb {
  const Limb._(this.a, this.b, {this.k = 1, this.k2 = 1, this.rel = false, this.flip = false, this.target = false});

  /// Upper and lower angle, or x and y when [target] is set.
  final double a, b;

  /// How much of the upper and lower half shows, for limbs pointing at you.
  final double k, k2;

  /// Angles follow the torso's lean.
  final bool rel;

  /// Bends the other way.
  final bool flip;
  final bool target;
}

Limb ang(double a, [double? b, double k = 1, double? k2]) => Limb._(a, b ?? a, k: k, k2: k2 ?? k);
Limb rel(double a, [double? b]) => Limb._(a, b ?? a, rel: true);
Limb to(double x, double y, {bool flip = false}) => Limb._(x, y, flip: flip, target: true);

class Pose {
  const Pose(
    this.x,
    this.y,
    this.lean, {
    required this.arm,
    this.arm2,
    required this.leg,
    this.leg2,
    this.toe = 90,
    this.toe2,
    this.curve = 0,
    this.nod = 0,
    this.tall = 1,
    this.shrug = 0,
    this.belly = 0,
    this.wrist,
    this.aux = (x: 0, y: 0),
  });

  /// The hips.
  final double x, y;

  /// Torso angle: 0 upright, 90 face down, -90 on the back.
  final double lean;
  final Limb arm, leg;

  /// The other side; left out, it matches the near one.
  final Limb? arm2, leg2;

  /// Where the toes point.
  final double toe;
  final double? toe2;

  /// Rounding of the back, and the head tipped forward.
  final double curve, nod;

  /// How much of the torso shows, for a torso pointing at you.
  final double tall;
  final double shrug, belly;

  /// Angle of the hand, only where the wrist is what moves.
  final double? wrist;
  final Pt aux;
}

/// A pose placed by its shoulders instead of its hips.
Pose hang(
  double sx,
  double sy,
  double lean, {
  required Limb arm,
  Limb? arm2,
  required Limb leg,
  Limb? leg2,
  double toe = 90,
  double? toe2,
  double curve = 0,
  double nod = 0,
}) => Pose(
  sx - math.sin(_rad(lean)) * _torso,
  sy - math.cos(_rad(lean)) * _torso,
  lean,
  arm: arm,
  arm2: arm2,
  leg: leg,
  leg2: leg2,
  toe: toe,
  toe2: toe2,
  curve: curve,
  nod: nod,
);

/// Body in one straight line from the ankles to shoulders at height [sy];
/// [head] is 1 with the head to the right, -1 to the left.
Pose straight(double ax, double ay, double sy, {double head = 1, required Limb arm, Limb? arm2, double toe = 10}) {
  final dy = sy - ay;
  final sx = ax + head * math.sqrt(math.pow(_thigh + _shin + _torso - .2, 2) - dy * dy);
  return hang(sx, sy, math.atan2(sx - ax, dy) * 180 / math.pi, arm: arm, arm2: arm2, leg: to(ax, ay), toe: toe);
}

enum Seen {
  side('From the side'),
  front('From the front'),
  above('From above'),

  /// Lying down, seen from behind the head.
  lying('From behind the head');

  const Seen(this.label);

  final String label;

  bool get _wide => this != side;
  bool get flat => this == above || this == lying;
}

/// Color role of a piece of equipment.
enum Tone { gear, load, cord }

/// A fixed point, or one that follows the figure.
class At {
  const At(this.x, this.y, [this.j]);

  final double x, y;
  final J? j;

  Pt on(Map<J, Pt> p) => j == null ? (x: x, y: y) : (x: p[j]!.x + x, y: p[j]!.y + y);
}

At on(J j, [double dx = 0, double dy = 0]) => At(dx, dy, j);

sealed class Prop {
  const Prop(this.tone, this.front);

  final Tone tone;

  /// Drawn over the figure instead of behind it.
  final bool front;
}

class Line extends Prop {
  const Line(this.a, this.b, {this.w = 5, Tone tone = Tone.gear, bool front = false, this.bend}) : super(tone, front);

  final At a, b;
  final double w;

  /// Pulls the line into a curve, for ropes.
  final At? bend;
}

class Disc extends Prop {
  const Disc(this.c, this.r, {this.ring = false, Tone tone = Tone.load, bool front = true}) : super(tone, front);

  final At c;
  final double r;
  final bool ring;
}

/// A short bar across the hand, square to the forearm.
class Across extends Prop {
  const Across(this.hand, this.elbow, this.len) : super(Tone.load, true);

  final J hand, elbow;
  final double len;
}

class Motion {
  const Motion(
    this.poses, {
    this.view = Seen.side,
    this.props = const [],
    this.cycle = false,
    this.beat = 1100,
    bool? floor,
    Seen? caption,
  }) : floor = floor ?? view != Seen.above,
       caption = caption ?? view;

  /// One pose is a hold. More play back and forth, or round and round in a
  /// [cycle].
  final List<Pose> poses;
  final Seen view;

  /// What the label says, where the drawing is a side view of someone lying
  /// on their side.
  final Seen caption;
  final List<Prop> props;
  final bool cycle;

  /// Milliseconds from one pose to the next.
  final int beat;
  final bool floor;

  bool get still => poses.length == 1;

  /// Steps in one full loop.
  int get steps => still ? 0 : (cycle ? poses.length : (poses.length - 1) * 2);

  /// The figure at [step], from 0 to [steps].
  Map<J, Pt> at(double step) {
    if (still) return joints(poses.first, poses.first, 0);
    final i = step.floor() % steps;
    final t = step - step.floorToDouble();
    int index(int s) => cycle ? s % poses.length : (s < poses.length ? s : steps - s);
    return joints(poses[index(i)], poses[index((i + 1) % steps)], t);
  }

  Pt _root(Pose p, bool arm, bool far) {
    final s = (far ? -1 : 1) * (view._wide ? 1.0 : 0.0);
    if (!arm) return (x: p.x + s * 8, y: p.y);
    final len = view.flat ? 0.0 : _torso * p.tall;
    final up = _dir(180 - p.lean);
    return (x: p.x + up.x * len + s * 17, y: p.y + up.y * len + p.shrug);
  }

  Limb _limb(Pose p, bool arm, bool far) => arm ? (far ? p.arm2 ?? p.arm : p.arm) : (far ? p.leg2 ?? p.leg : p.leg);

  /// A far limb without its own numbers mirrors the near one in wide views.
  bool _mirror(Pose p, bool arm, bool far) => far && view._wide && (arm ? p.arm2 : p.leg2) == null;

  /// Upper and lower angle of a limb reaching from [root] to its target.
  (double, double) _reach(Pt root, double tx, double ty, bool arm, double bend) {
    final l1 = arm ? _upper : _thigh, l2 = arm ? _fore : _shin;
    final dx = tx - root.x, dy = ty - root.y;
    final d = math.sqrt(dx * dx + dy * dy).clamp((l1 - l2).abs() + .5, l1 + l2 - .01);
    final line = math.atan2(dx, -dy) * 180 / math.pi;
    final a = line + bend * math.acos(((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d)).clamp(-1, 1)) * 180 / math.pi;
    final e = _go(root, a, l1), end = _go(root, line, d);
    return (a, math.atan2(end.x - e.x, -(end.y - e.y)) * 180 / math.pi);
  }

  (double, double) _angles(Pose p, Limb l, bool arm, bool far, bool mirror) {
    if (!l.target) return l.rel ? (l.a - p.lean, l.b - p.lean) : (l.a, l.b);
    return _reach(_root(p, arm, far && !mirror), l.a, l.b, arm, (arm ? -1.0 : 1.0) * (l.flip ? -1 : 1));
  }

  (Pt, Pt) _solve(Pose p, Pose q, double t, bool arm, bool far) {
    final mirror = _mirror(p, arm, far);
    final a = _limb(p, arm, far), b = _limb(q, arm, far);
    final r1 = _root(p, arm, far), r2 = _root(q, arm, far);
    final root = (x: _mix(r1.x, r2.x, t), y: _mix(r1.y, r2.y, t));
    double u, v;
    if (a.target && b.target && a.flip == b.flip && !mirror) {
      (u, v) = _reach(root, _mix(a.a, b.a, t), _mix(a.b, b.b, t), arm, (arm ? -1.0 : 1.0) * (a.flip ? -1 : 1));
    } else if (a.target && b.target && a.flip == b.flip) {
      final n1 = _root(p, arm, false), n2 = _root(q, arm, false);
      final near = (x: _mix(n1.x, n2.x, t), y: _mix(n1.y, n2.y, t));
      (u, v) = _reach(near, _mix(a.a, b.a, t), _mix(a.b, b.b, t), arm, (arm ? -1.0 : 1.0) * (a.flip ? -1 : 1));
    } else {
      final (u1, v1) = _angles(p, a, arm, far, mirror);
      var (u2, v2) = _angles(q, b, arm, far, mirror);
      // Angles worked out from a target can be a full turn off.
      if (a.target != b.target) {
        u2 += ((u1 - u2) / 360).roundToDouble() * 360;
        v2 += ((v1 - v2) / 360).roundToDouble() * 360;
      }
      (u, v) = (_mix(u1, u2, t), _mix(v1, v2, t));
    }
    if (mirror) (u, v) = (-u, -v);
    final joint = _go(root, u, (arm ? _upper : _thigh) * _mix(a.k, b.k, t));
    return (joint, _go(joint, v, (arm ? _fore : _shin) * _mix(a.k2, b.k2, t)));
  }

  /// Every point of the figure [t] of the way from [p] to [q].
  Map<J, Pt> joints(Pose p, Pose q, double t) {
    Pt mix(Pt a, Pt b) => (x: _mix(a.x, b.x, t), y: _mix(a.y, b.y, t));
    Pt root(bool arm, bool far) => mix(_root(p, arm, far), _root(q, arm, far));
    final (elbow, hand) = _solve(p, q, t, true, false);
    final (elbow2, hand2) = _solve(p, q, t, true, true);
    final (knee, foot) = _solve(p, q, t, false, false);
    final (knee2, foot2) = _solve(p, q, t, false, true);
    final lean = _mix(p.lean, q.lean, t);
    final sh = root(true, false), sh2 = root(true, true), hp = root(false, false), hp2 = root(false, true);
    final neck = (x: (sh.x + sh2.x) / 2, y: (sh.y + sh2.y) / 2 - _mix(p.shrug, q.shrug, t));
    final base = (x: (hp.x + hp2.x) / 2, y: (hp.y + hp2.y) / 2);
    final toe = _mix(p.toe, q.toe, t), toe2 = _mix(p.toe2 ?? p.toe, q.toe2 ?? q.toe, t);
    final fwd = _dir(90 - lean);
    final bulge = _mix(p.belly, q.belly, t);
    final wrist = p.wrist == null ? null : _mix(p.wrist!, (q.wrist ?? p.wrist)!, t);
    final wide = view._wide;
    return {
      J.hip: hp,
      J.hip2: hp2,
      J.shoulder: sh,
      J.shoulder2: sh2,
      J.head: view.flat ? neck : _go(neck, 180 - lean - _mix(p.nod, q.nod, t), 21),
      J.elbow: elbow,
      J.elbow2: elbow2,
      J.hand: hand,
      J.hand2: hand2,
      J.grip: wrist == null ? hand : _go(hand, wrist, _hand),
      J.knee: knee,
      J.knee2: knee2,
      J.foot: foot,
      J.foot2: foot2,
      J.toe: wide ? (x: foot.x + 5, y: foot.y - 3) : _go(foot, toe, _foot),
      J.toe2: wide ? (x: foot2.x - 5, y: foot2.y - 3) : _go(foot2, toe2, _foot),
      // The middle of the back, moved by the rounding, and of the belly.
      J.belly: (
        x: (neck.x + base.x) / 2 - fwd.x * (_mix(p.curve, q.curve, t) - bulge),
        y: (neck.y + base.y) / 2 - fwd.y * (_mix(p.curve, q.curve, t) - bulge),
      ),
      J.mid: (x: (hand.x + hand2.x) / 2, y: (hand.y + hand2.y) / 2),
      J.aux: mix(p.aux, q.aux),
    };
  }
}
