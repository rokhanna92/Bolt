import 'dart:math' as math;

import '../motion.dart';

// How every exercise moves, by exercise name. Close variants share a movement
// and differ in their equipment. The figure is about 167 tall: hips at 88 and
// shoulders at 138 when standing.

const _load = Tone.load, _cord = Tone.cord;

// ---- Equipment ----

List<Prop> _bar([double r = 19]) => [Disc(on(J.hand), r, ring: true)];
final _bells = [Disc(on(J.hand), 7), Disc(on(J.hand2), 7)];
const _bell = [Across(J.hand, J.elbow, 9)];

/// A dumbbell seen side-on, from the front.
final _wideBells = [
  for (final h in [J.hand2, J.hand]) ...[
    Line(on(h, -9), on(h, 9), w: 4, tone: _load, front: true),
    for (final s in [-1.0, 1.0]) Line(on(h, 9 * s, -4), on(h, 9 * s, 4), w: 6, tone: _load, front: true),
  ],
];

/// A barbell from the front, held in both hands or lying on the shoulders.
List<Prop> _longBar({J l = J.hand2, J r = J.hand, double out = 34, double plate = 15}) => [
  Line(on(l, -out - 6), on(r, out + 6), w: 4, tone: _load, front: true),
  if (plate > 0) ...[
    Line(on(l, -out, -plate), on(l, -out, plate), w: 7, tone: _load, front: true),
    Line(on(r, out, -plate), on(r, out, plate), w: 7, tone: _load, front: true),
  ],
];

Line _gear(double x1, double y1, double x2, double y2, [double w = 5]) => Line(At(x1, y1), At(x2, y2), w: w);
Line _pad(double x1, double y1, double x2, double y2) => Line(At(x1, y1), At(x2, y2), w: 9);

/// A cable from a tower at [x] with its pulley at height [y].
List<Prop> _cable(double x, double y, {J j = J.hand, double top = 190, bool tower = true}) => [
  if (tower) _gear(x, 0, x, top, 6),
  Line(At(x, y), on(j), w: 2.5, tone: _cord),
  Disc(At(x, y), 5, tone: Tone.gear, front: false),
];

/// A flat bench with its top at [y].
List<Prop> _bench(double x1, double x2, [double y = 45]) => [
  _pad(x1, y - 5, x2, y - 5),
  _gear(x1 + 10, 0, x1 + 10, y - 8),
  _gear(x2 - 10, 0, x2 - 10, y - 8),
];

/// Seat and back pad for hips at [x], [y] and a torso at [lean].
List<Prop> _seat(double x, double y, double lean, {bool back = true}) {
  final r = lean * math.pi / 180, up = (x: math.sin(r), y: math.cos(r));
  final bx = x - math.cos(r) * 12, by = y + math.sin(r) * 12;
  return [
    _pad(x - 10, y - 13, x + 18, y - 13),
    _gear(x + 2, 0, x + 2, y - 15),
    if (back) _pad(bx + up.x * 4, by + up.y * 4, bx + up.x * 62, by + up.y * 62),
  ];
}

/// A lever arm from a fixed pivot to the figure.
Line _lever(double x, double y, J j, [double dx = 0, double dy = 0]) =>
    Line(At(x, y), on(j, dx, dy), w: 5, tone: _load);

/// A roller pad resting on a leg or an arm.
Disc _roll(J j, double dx, double dy) => Disc(on(j, dx, dy), 6);

List<Prop> _box(double x1, double x2, double y) => [
  _gear(x1, 0, x1, y - 2),
  _gear(x2, 0, x2, y - 2),
  _gear(x1, y - 3, x2, y - 3, 6),
];

/// An overhead bar on two posts, from the front.
final _pullBar = [_gear(-62, 0, -62, 206), _gear(62, 0, 62, 206), _gear(-62, 206, 62, 206)];

// ---- Limbs used again and again ----

final _stand = to(0, 6);
final _atHead = rel(120, 215);
final _crossed = rel(15, 176);
final _behindHead = rel(135, 262);
final _hips = rel(-38, 48);

/// Lower legs of someone sitting and facing you.
final _sitFront = ang(40, 2, .35, 1);

Pose _up(Limb arm, {double lean = 0, Limb? arm2, double shrug = 0}) =>
    Pose(0, 88, lean, arm: arm, arm2: arm2, leg: _stand, shrug: shrug);

/// Standing and facing you.
Pose _facing(Limb arm, {Limb? arm2, double y = 87.5, double lean = 0, double shrug = 0, double feet = 11}) =>
    Pose(0, y, lean, arm: arm, arm2: arm2, leg: to(feet, 6), shrug: shrug);

Pose _facingSeat(Limb arm) => Pose(0, 56, 0, arm: arm, leg: _sitFront);
final _stool = [_gear(0, 0, 0, 42, 8), _pad(-15, 44, 15, 44)];
final _stoolBack = [..._stool, Line(const At(0, 54), const At(0, 104), w: 32)];

/// Sitting and facing right.
Pose _sit(
  Limb arm, {
  double lean = -6,
  double x = 0,
  double y = 52,
  double curve = 0,
  Limb? leg,
  Limb? arm2,
  double? wrist,
}) => Pose(x, y, lean, arm: arm, arm2: arm2, leg: leg ?? to(x + 40, 6), curve: curve, wrist: wrist);

/// Lying on the back on a bench, head to the left.
Pose _lie(Limb arm) => Pose(25, 52, -90, arm: arm, leg: to(60, 6));

/// On the back on the floor, knees bent.
Pose _floor(Limb arm, {double lean = -90, double curve = 0, double y = 8, Limb? leg}) =>
    Pose(25, y, lean, arm: arm, leg: leg ?? to(68, 6), curve: curve);

Motion _press(List<Prop> props, {double grip = 0}) =>
    Motion([_lie(to(-25, 107)), _lie(to(-14 + grip, 66))], props: [..._bench(-52, 38), ...props]);

Motion _incline(List<Prop> props) => Motion(
  [
    for (final h in [to(-24, 136), to(-14, 94)]) Pose(10, 52, -50, arm: h, leg: to(50, 6)),
  ],
  props: [..._seat(10, 52, -50), ...props],
);

/// A seated push machine: handles go from one point to the other.
Motion _pushMachine(double x1, double y1, double x2, double y2, {double px = 24, double py = 158}) => Motion(
  [_sit(to(x1, y1)), _sit(to(x2, y2))],
  props: [..._seat(0, 52, -6), _gear(-18, py, px, py), _gear(-18, 0, -18, py), _lever(px, py, J.hand)],
);

// ---- From above ----

/// Seen from above, facing the top of the screen.
Pose _top(Limb arm, {Limb? arm2, Limb? leg}) =>
    Pose(0, leg == null ? 0 : -4, 0, arm: arm, arm2: arm2, leg: leg ?? ang(180, 180, .01));

Motion _topFly(Limb a, Limb b, List<Prop> props) => Motion([_top(a), _top(b)], view: Seen.above, props: props);

List<Prop> _topLevers(double y) => [
  Line(At(-24, y), on(J.hand2), w: 4, tone: _load),
  Line(At(24, y), on(J.hand), w: 4, tone: _load),
];

/// Knees moving apart or together on a machine, seen from above.
Motion _thighs({required bool out}) {
  final shut = _top(ang(60, 175, .5), leg: ang(178, 178, 1, .3)),
      wide = _top(ang(60, 175, .5), leg: ang(138, 140, 1, .3));
  final d = out ? 9.0 : -9.0;
  return Motion(
    out ? [shut, wide] : [wide, shut],
    view: Seen.above,
    props: [
      const Line(At(-20, -17), At(20, -17), w: 9),
      for (final (k, s) in [(J.knee, 1.0), (J.knee2, -1.0)])
        Line(on(k, d * s, -8), on(k, d * s, 5), w: 7, tone: _load, front: true),
    ],
  );
}

// ---- Standing lifts ----

Motion _squat(Limb arm, List<Prop> props, {double lean = 40, Limb? bottomArm, double hx = -31, double hy = 43}) =>
    Motion([_up(arm, lean: 2), Pose(hx, hy, lean, arm: bottomArm ?? arm, leg: _stand)], props: props);

final _onBack = rel(-28, 165);
final _backBar = [Disc(on(J.shoulder, -5, 3), 19, ring: true)];

Motion _curl(List<Prop> props) => Motion([_up(ang(0, 8)), _up(ang(8, 142))], props: props);

Motion _pushdown(List<Prop> props) =>
    Motion([_up(ang(4, 118), lean: 8), _up(ang(0, 4), lean: 8)], props: [..._cable(48, 184), ...props]);

Motion _frontMove(Limb a, Limb b, List<Prop> props) => Motion([_facing(a), _facing(b)], view: Seen.front, props: props);

/// Bent over with the weight pulled to the belly.
Motion _row(List<Prop> props, {double lean = 55, double y = 80, double low = 56, Limb? other}) {
  final sx = -24 + 50 * math.sin(lean * math.pi / 180), sy = y + 50 * math.cos(lean * math.pi / 180);
  return Motion([
    Pose(-24, y, lean, arm: to(sx - 2, math.max(low, sy - 54.5)), arm2: other, leg: _stand),
    Pose(-24, y, lean, arm: to(sx - 20, sy - 22), arm2: other, leg: _stand),
  ], props: props);
}

Motion _hinge(
  List<Prop> props, {
  double lean = 78,
  double hx = -24,
  double hy = 82,
  double low = 36,
  Limb? arm,
  Limb? bottomArm,
}) => Motion([_up(arm ?? to(5, 84)), Pose(hx, hy, lean, arm: bottomArm ?? to(9, low), leg: _stand)], props: props);

// ---- Pulldowns and hangs ----

Motion _pulldown(List<Prop> bar) => Motion(
  [_facingSeat(to(38, 156)), _facingSeat(to(36, 116))],
  view: Seen.front,
  props: [
    ..._stool,
    _gear(-60, 0, -60, 205),
    _gear(60, 0, 60, 205),
    _gear(-60, 205, 60, 205),
    const Line(At(0, 205), At(0, 0, J.mid), w: 2.5, tone: _cord),
    ...bar,
  ],
);

final _dipBars = [_gear(2, 0, 2, 88), _gear(-14, 90, 26, 90, 6)];

// ---- Leg machines ----

Motion _legPress(List<Pose> poses, {bool air = false}) => Motion(
  poses,
  props: [
    const Line(At(-6, 14), At(-46, 54), w: 9),
    _gear(-12, 14, 12, 14, 8),
    _gear(-28, 0, -28, 30),
    if (!air) _gear(40, 24, 96, 80),
    Line(on(J.foot, -7, 15), on(J.foot, 17, -9), w: 7, tone: _load, front: true),
  ],
);

Pose _legPressAt(double d, {double toe = 225, double slip = 0}) =>
    Pose(0, 26, -45, arm: rel(8, 20), leg: to(d * .707 + slip, 26 + d * .707 + slip), toe: toe);

Motion _legExt() => Motion(
  [_sit(rel(-14, 4), lean: -12, y: 58, leg: ang(90, -8)), _sit(rel(-14, 4), lean: -12, y: 58, leg: ang(90, 84))],
  props: [
    ..._seat(0, 58, -12),
    Line(const At(42, 58), on(J.foot), w: 4, tone: _load),
    _roll(J.foot, 6, 5),
  ],
);

Motion _seatedLegCurl() => Motion(
  [_sit(rel(-14, 4), lean: -12, y: 58, leg: ang(90, 82)), _sit(rel(-14, 4), lean: -12, y: 58, leg: ang(90, -28))],
  props: [
    ..._seat(0, 58, -12),
    Line(const At(42, 58), on(J.foot), w: 4, tone: _load),
    _roll(J.foot, -5, -8),
    const Disc(At(28, 69), 6, tone: Tone.gear),
  ],
);

Motion _lyingLegCurl() => Motion(
  [
    for (final s in [-90.0, -192.0]) Pose(0, 56, 90, arm: ang(20, 60), leg: ang(-90, s), toe: s == -90 ? 0 : -100),
  ],
  props: [
    ..._bench(-36, 62, 49),
    Line(const At(-42, 56), on(J.foot), w: 4, tone: _load),
    _roll(J.foot, -2, 8),
  ],
);

Motion _calf(List<Prop> props) => Motion(
  [
    for (final (h, t) in [(10.0, 105.0), (24.0, 40.0)]) Pose(0, h + 82, 0, arm: rel(20, 150), leg: to(0, h), toe: t),
  ],
  props: [_gear(6, 7, 26, 7, 13), ...props],
);

final _shoulderPads = [
  Line(on(J.shoulder, -10, 9), on(J.shoulder, 10, 9), w: 8, tone: _load, front: true),
  Line(on(J.shoulder, -10, 9), on(J.shoulder, -34, 9), w: 5, tone: _load),
];

// ---- Cardio ----

/// Four moments of a stride; [reach] is the step length and [lift] how high
/// the swinging foot comes.
Motion _stride(
  double lean,
  double reach,
  double lift, {
  Limb? fixed,
  List<Prop> props = const [],
  int beat = 260,
  double rise = 0,
  double bounce = 0,
}) {
  Limb foot(int i) => switch (i % 4) {
    0 => to(reach, 6 + rise * reach),
    1 => to(0, 6),
    2 => to(-reach, 8 - rise * reach + lift * .3),
    _ => to(-2, 6 + lift),
  };
  Limb swing(int i) => switch (i % 4) {
    0 => ang(-32, lift > 25 ? 50 : -10),
    1 => ang(0, lift > 25 ? 75 : 10),
    2 => ang(32, lift > 25 ? 110 : 40),
    _ => ang(0, lift > 25 ? 75 : 10),
  };
  return Motion(
    [
      for (var i = 0; i < 4; i++)
        Pose(
          0,
          (i.isEven ? 82.0 : 86.0) + (i.isEven ? bounce : 0),
          lean,
          arm: fixed ?? swing(i),
          arm2: fixed ?? swing(i + 2),
          leg: foot(i),
          leg2: foot(i + 2),
          toe2: 80,
        ),
    ],
    cycle: true,
    beat: beat,
    props: props,
  );
}

Motion _bike({bool arms = false, double lean = 32, int beat = 240}) {
  const cx = 26.0, cy = 34.0, r = 15.0;
  Limb pedal(int i) => to(cx + r * math.sin(i * math.pi / 4), cy + r * math.cos(i * math.pi / 4));
  Limb grip(int i) => arms ? to(48 + 11 * math.sin(i * math.pi / 4), 112) : to(52, 112);
  return Motion(
    [
      for (var i = 0; i < 8; i++)
        Pose(-8, 92, lean, arm: grip(i), arm2: grip(i + 4), leg: pedal(i), leg2: pedal(i + 4)),
    ],
    cycle: true,
    beat: beat,
    props: [
      const Disc(At(76, 28), 27, ring: true, front: false, tone: Tone.gear),
      _pad(-20, 80, 4, 80),
      _gear(-8, 78, 4, 4),
      _gear(-24, 3, 90, 3),
      _gear(4, 20, 76, 28),
      if (arms) ...[
        Line(const At(50, 30), on(J.hand2), w: 5),
        Line(const At(50, 30), on(J.hand), w: 5, tone: _load),
      ] else
        _gear(60, 28, 52, 112),
      Line(const At(cx, cy), on(J.foot2), w: 4),
      Line(const At(cx, cy), on(J.foot), w: 4, tone: _load),
    ],
  );
}

// ---- Shared by the regular and the Keiser version ----

final _chestPress = _pushMachine(12, 90, 46, 92);
final _shoulderPress = Motion(
  [_facingSeat(to(31, 112)), _facingSeat(to(25, 159))],
  view: Seen.front,
  props: [
    ..._stoolBack,
    for (final (h, s) in [(J.hand, 1.0), (J.hand2, -1.0)]) ...[
      _gear(58 * s, 0, 58 * s, 100),
      Line(At(58 * s, 100), on(h), w: 5, tone: _load),
    ],
  ],
);
final _machineRow = Motion(
  [_sit(to(50, 88), lean: 6), _sit(to(12, 82), lean: 4)],
  props: [
    ..._seat(0, 52, 0, back: false),
    _pad(20, 76, 22, 104),
    _gear(21, 74, 42, 30),
    _gear(42, 0, 42, 30),
    _lever(66, 20, J.hand),
  ],
);
final _latPulldown = _pulldown(_longBar(plate: 0, out: 10));
final _preacherMachine = Motion(
  [_sit(ang(52, 56), lean: 14), _sit(ang(52, 172), lean: 14)],
  props: [
    ..._seat(0, 52, 0, back: false),
    _pad(16, 88, 42, 68),
    _gear(34, 0, 34, 72),
    _lever(35, 84, J.hand),
    ..._bell,
  ],
);
final _hipOut = _thighs(out: true), _hipIn = _thighs(out: false);
final _legExtension = _legExt(), _seatedCurl = _seatedLegCurl(), _lyingCurl = _lyingLegCurl();
final _calfRaise = _calf([..._shoulderPads, _gear(-34, 0, -34, 180)]);
final _abMachine = Motion(
  [_sit(rel(75, 150), lean: -4, y: 54), _sit(rel(75, 150), lean: 46, y: 54, curve: 9)],
  props: [..._seat(0, 54, -4), _lever(-24, 60, J.hand), _gear(-24, 0, -24, 60), ..._bell],
);
final _slantSquat = Motion(
  [
    for (final (x, y) in [(-6.0, 85.0), (10.0, 46.0)]) Pose(x, y, -22, arm: rel(20, 155), leg: to(28, 12), toe: 105),
  ],
  props: [
    Line(on(J.hip, -13, -8), on(J.shoulder, -11, 12), w: 9, tone: _load),
    Line(on(J.shoulder, -8, 10), on(J.shoulder, 8, 13), w: 8, tone: _load, front: true),
    _gear(20, 4, 48, 0, 7),
    _gear(12, 4, -62, 172),
  ],
);

Motion _woodchop(List<Prop> props) => Motion(
  [
    Pose(4, 84, 6, arm: to(52, 158), arm2: to(47, 160), leg: to(30, 6)),
    Pose(-4, 78, -10, arm: to(-34, 72), arm2: to(-39, 74), leg: to(30, 6)),
  ],
  view: Seen.front,
  props: props,
);

/// Carrying: a walk with the arms hanging.
Motion _carry(List<Prop> props) => _stride(0, 20, 12, fixed: ang(0), props: props, beat: 380);

final Map<String, Motion> kMotions = {
  // Chest
  'Bench Press': _press([_gear(-46, 0, -46, 82), ..._bar()]),
  'Incline Bench Press': _incline(_bar()),
  'Incline DB Press': _incline(_bells),
  'DB Bench Press': _press(_bells),
  'Decline Bench Press': Motion(
    [
      for (final h in [to(-24, 108), to(-10, 74)]) Pose(20, 72, -110, arm: h, leg: to(62, 38), toe: 60),
    ],
    props: [
      _pad(28, 63, -48, 36),
      _gear(20, 0, 20, 56),
      _gear(-34, 0, -34, 38),
      const Disc(At(52, 48), 6, tone: Tone.gear),
      _gear(20, 40, 52, 48),
      ..._bar(),
    ],
  ),
  'Chest Dip': Motion([
    hang(8, 144, 24, arm: to(2, 92), leg: ang(-8, -75)),
    hang(16, 112, 36, arm: to(2, 92), leg: ang(-8, -75)),
  ], props: _dipBars),
  'Machine Chest Press': _chestPress,
  'Incline Machine Chest Press': _pushMachine(12, 100, 38, 130, py: 172),
  'Decline Machine Chest Press': _pushMachine(12, 86, 44, 66),
  'Smith Machine Bench Press': Motion(
    [_lie(to(-20, 106)), _lie(to(-20, 66))],
    props: [_gear(-20, 0, -20, 150), ..._bench(-52, 38), ..._bar()],
  ),
  'Smith Machine Incline Press': Motion(
    [
      for (final y in [135.0, 96.0]) Pose(10, 52, -50, arm: to(-18, y), leg: to(50, 6)),
    ],
    props: [_gear(-18, 0, -18, 170), ..._seat(10, 52, -50), ..._bar()],
  ),
  'Floor Press': Motion([_floor(to(-25, 62)), _floor(ang(92, 176))], props: _bar(17)),
  'Push-up': Motion([straight(-84, 12, 58, arm: to(40, 5)), straight(-84, 12, 21, arm: to(40, 5))]),
  'DB Flye': _headOn(45, 97),
  'Cable Crossover': _crossover(168, ang(98, 104), ang(-14, -24, .8)),
  'Pec Deck': _topFly(ang(92, 150), ang(166, 200), [const Line(At(-18, -14), At(18, -14), w: 9), ..._topLevers(-14)]),
  'DB Pullover': Motion(
    [
      for (final a in [ang(178, 184), ang(262, 268)]) Pose(8, 44, -96, arm: a, leg: to(52, 6)),
    ],
    props: [..._bench(-52, -30, 40), Disc(on(J.hand), 9)],
  ),
  'Incline DB Flye': _headOn(62, 100),
  'Low-to-high Cable Flye': _crossover(12, ang(42, 48), ang(196, 200, .55)),
  'High-to-low Cable Flye': _crossover(180, ang(112, 118), ang(-12, -16, .95)),

  // Back
  'Deadlift': Motion([Pose(-29, 57, 56, arm: to(5, 28), leg: _stand), _up(to(5, 84))], props: _bar(23)),
  'Pull-up': Motion(
    [
      for (final (y, s) in [(153.0, -1.0), (190.0, -1.0)])
        Pose(
          0,
          y - 50,
          0,
          arm: to(40, 206, flip: s > 0),
          leg: ang(3, -2, 1, .8),
        ),
    ],
    view: Seen.front,
    props: _pullBar,
  ),
  'Chin-up': Motion(
    [
      hang(-4, 152, 0, arm: to(0, 206), leg: ang(4, -30), toe: 30),
      hang(-12, 189, -8, arm: to(0, 206), leg: ang(4, -30), toe: 30),
    ],
    props: [
      _gear(-30, 0, -30, 206),
      _gear(-30, 206, 0, 206),
      Disc(on(J.hand), 5, tone: Tone.gear),
    ],
  ),
  'Muscle-up': Motion(
    [
      hang(-6, 125, 0, arm: to(0, 178), leg: ang(6, -40), toe: 20),
      hang(-20, 164, -14, arm: to(0, 178), leg: ang(22, -20), toe: 20),
      hang(10, 190, 34, arm: to(0, 178), leg: ang(14, -10), toe: 20),
      hang(3, 231, 6, arm: to(0, 178), leg: ang(4, -10), toe: 20),
    ],
    props: [
      _gear(-46, 0, -46, 178),
      _gear(-46, 178, 0, 178),
      const Disc(At(0, 178), 5, tone: Tone.gear),
    ],
    beat: 800,
  ),
  'Barbell Row': _row(_bar()),
  'T-bar Row': _row([
    Line(const At(-80, 6), on(J.hand, 16, -4), w: 5, tone: _load),
    Disc(on(J.hand, 14, -4), 15, ring: true),
  ], lean: 50),
  'One-arm DB Row': Motion(
    [
      for (final h in [to(27, 52), to(6, 88)])
        Pose(-20, 92, 76, arm: h, arm2: to(40, 47), leg: to(-26, 10), leg2: ang(-2, -92), toe2: -90),
    ],
    props: [..._bench(-68, 56), ..._bell],
  ),
  'Lat Pulldown': _latPulldown,
  'Seated Cable Row': _cableRow(both: true),
  'Chest-supported Row': Motion(
    [
      for (final h in [to(14, 46), to(-8, 80)]) Pose(-22, 64, 46, arm: h, leg: to(-50, 6)),
    ],
    props: [_pad(-6, 58, 32, 94), _gear(14, 74, 14, 0), _gear(-6, 0, 34, 0), ..._bells],
  ),
  'Inverted Row': Motion(
    [
      straight(84, 9, 44, head: -1, arm: to(-24, 96), toe: 170),
      straight(84, 9, 74, head: -1, arm: to(-24, 96), toe: 170),
    ],
    props: [
      _gear(-24, 0, -24, 96),
      const Disc(At(-24, 96), 5, tone: Tone.gear),
    ],
  ),
  'Rack Pull': Motion(
    [Pose(-24, 74, 48, arm: to(7, 54), leg: _stand), _up(to(5, 84))],
    props: [_gear(8, 0, 8, 30, 8), _gear(-2, 32, 18, 32), ..._bar(20)],
  ),
  'Trap Bar Deadlift': Motion([Pose(-26, 54, 44, arm: to(4, 36), leg: _stand), _up(to(1, 83))], props: _trapBar),
  'Straight-arm Pulldown': Motion(
    [Pose(-12, 86, 28, arm: ang(128, 132), leg: _stand), Pose(-12, 86, 22, arm: ang(14, 20), leg: _stand)],
    props: [..._cable(76, 184), ..._bell],
  ),
  'Back Extension': Motion(
    [
      Pose(3, 84, 122, arm: _crossed, leg: to(-55, 26), toe: 60),
      Pose(3, 84, 45, arm: _crossed, leg: to(-55, 26), toe: 60),
    ],
    props: [
      _pad(-6, 60, 12, 78),
      _gear(4, 0, 4, 66),
      _gear(-60, 0, 20, 0),
      const Disc(At(-55, 38), 6, tone: Tone.gear),
      _gear(-46, 14, -62, 26, 7),
      _gear(-54, 0, -54, 18),
    ],
  ),
  'Assisted Pull-up': Motion(
    [
      hang(-4, 152, 0, arm: to(0, 206), leg: ang(6, -88), toe: -90),
      hang(-10, 189, -4, arm: to(0, 206), leg: ang(6, -88), toe: -90),
    ],
    props: [
      _gear(-58, 0, -58, 206),
      _gear(-58, 206, 0, 206),
      const Disc(At(0, 206), 5, tone: Tone.gear),
      Line(on(J.knee, -34, -10), on(J.knee, 6, -10), w: 9, tone: _load),
      Line(on(J.knee, -34, -10), on(J.knee, -58, -10), w: 5, tone: _load),
    ],
  ),
  'Close-grip Pulldown': Motion(
    [_sit(to(16, 152), lean: -4), _sit(to(18, 108), lean: -16)],
    props: [
      ..._seat(0, 52, 0, back: false),
      const Disc(At(26, 66), 6, tone: Tone.gear),
      ..._cable(18, 204, tower: false),
      _gear(70, 0, 70, 204),
      _gear(18, 204, 70, 204),
      ..._bell,
    ],
  ),
  'Machine Row': _machineRow,
  'Single-arm Cable Row': _cableRow(both: false),
  'Pendlay Row': _row(_bar(23), lean: 80, y: 72, low: 27),
  'Seal Row': Motion(
    [
      for (final h in [to(24, 38), to(10, 72)]) Pose(-25, 92, 90, arm: h, leg: ang(-90), toe: 0),
    ],
    props: [..._bench(-60, 40, 85), ..._bar(17)],
  ),
  'Meadows Row': Motion(
    [
      for (final h in [to(16, 50), to(-4, 84)])
        Pose(-22, 78, 60, arm: h, arm2: to(20, 56), leg: to(-34, 6), leg2: to(22, 6)),
    ],
    props: [
      Line(const At(96, 4), on(J.hand), w: 5, tone: _load),
      Disc(on(J.hand, 14, -5), 14, ring: true),
    ],
  ),

  // Shoulders
  'Overhead Press': _frontMove(to(27, 140), to(25, 191), _longBar()),
  'Seated DB Press': Motion(
    [_facingSeat(to(38, 122)), _facingSeat(to(22, 160))],
    view: Seen.front,
    props: [..._stoolBack, ..._wideBells],
  ),
  'Arnold Press': Motion(
    [_facingSeat(ang(8, 176, .8, 1)), _facingSeat(ang(84, 176)), _facingSeat(ang(168, 182))],
    view: Seen.front,
    props: [..._stoolBack, ..._wideBells],
    beat: 800,
  ),
  'Landmine Press': Motion(
    [
      Pose(0, 86, 6, arm: to(18, 132), arm2: _hips, leg: to(18, 6), leg2: to(-20, 8)),
      Pose(2, 86, 12, arm: to(48, 164), arm2: _hips, leg: to(18, 6), leg2: to(-20, 8)),
    ],
    props: [
      Line(const At(120, 4), on(J.hand), w: 5, tone: _load),
      Disc(on(J.hand, 12, -14), 13, ring: true),
    ],
  ),
  'Push Press': Motion(
    [_facing(to(27, 140)), _facing(to(27, 128), y: 76), _facing(to(25, 191))],
    view: Seen.front,
    props: _longBar(),
    beat: 700,
  ),
  'Machine Shoulder Press': _shoulderPress,
  'DB Lateral Raise': _frontMove(ang(8, 12), ang(84, 92), _wideBells),
  'Cable Lateral Raise': Motion(
    [_facing(ang(4, -8), arm2: ang(-28, 40)), _facing(ang(84, 90), arm2: ang(-28, 40))],
    view: Seen.front,
    props: [
      _gear(-66, 0, -66, 190, 6),
      Line(const At(-66, 14), on(J.hand), w: 2.5, tone: _cord, front: true),
      const Disc(At(-66, 14), 5, tone: Tone.gear),
      Disc(on(J.hand), 5),
    ],
  ),
  'Rear Delt Flye': Motion(
    [
      for (final a in [ang(4, 0), ang(84, 92)]) Pose(0, 82, 0, arm: a, leg: to(14, 6), tall: .4),
    ],
    view: Seen.front,
    props: _wideBells,
  ),
  'Reverse Pec Deck': _topFly(ang(176, 180), ang(94, 96), [
    const Line(At(-14, 19), At(14, 19), w: 9),
    ..._topLevers(19),
  ]),
  'Face Pull': _topFly(ang(172, 188), ang(92, 168), [
    _gear(-26, 112, 26, 112, 8),
    for (final h in [J.hand, J.hand2]) ...[Line(const At(0, 84), on(h), w: 3, tone: _load), Disc(on(h), 5)],
    const Line(At(0, 112), At(0, 84), w: 2.5, tone: _cord),
  ]),
  'Band Pull-apart': _topFly(ang(174, 178), ang(94, 94), [
    Line(on(J.hand2), on(J.hand), w: 4, tone: _load, front: true),
    for (final h in [J.hand, J.hand2]) Disc(on(h), 5),
  ]),
  'Upright Row': _frontMove(ang(4, -6), ang(98, -52), _longBar(plate: 12)),
  'Front Raise': Motion(
    [
      _up(ang(4, 8), arm2: ang(4, 8)),
      _up(ang(90, 92), arm2: ang(4, 8)),
      _up(ang(4, 8), arm2: ang(4, 8)),
      _up(ang(4, 8), arm2: ang(90, 92)),
    ],
    cycle: true,
    props: _bells,
  ),
  'Smith Machine Shoulder Press': Motion(
    [_facingSeat(to(31, 114)), _facingSeat(to(29, 159))],
    view: Seen.front,
    props: [_gear(-58, 0, -58, 180), _gear(58, 0, 58, 180), ..._stoolBack, ..._longBar(out: 40)],
  ),
  'Machine Lateral Raise': Motion(
    [_facingSeat(ang(10, 6, 1, .5)), _facingSeat(ang(88, 60, 1, .5))],
    view: Seen.front,
    props: [
      ..._stoolBack,
      for (final (s, e, d) in [(J.shoulder, J.elbow, 7.0), (J.shoulder2, J.elbow2, -7.0)]) ...[
        Line(on(s, d), on(e, d), w: 4, tone: _load),
        Disc(on(e, d), 7),
      ],
    ],
  ),
  'Cable Rear Delt Flye': _topFly(ang(192, 200), ang(98, 98), [
    for (final (h, s) in [(J.hand, -1.0), (J.hand2, 1.0)]) ...[
      _gear(88 * s, 62, 88 * s, 78, 8),
      Line(At(84 * s, 70), on(h), w: 2.5, tone: _cord),
      Disc(on(h), 5),
    ],
  ]),

  // Biceps
  'Barbell Curl': _curl(_bar(15)),
  'EZ-bar Curl': _curl(_bar(11)),
  'Hammer Curl': _curl(_bell),
  'Incline DB Curl': Motion(
    [_sit(ang(0, 4), lean: -38, x: 14), _sit(ang(6, 148), lean: -38, x: 14)],
    props: [..._seat(14, 52, -38), ..._bells],
  ),
  'Preacher Curl': Motion(
    [_sit(ang(52, 56), lean: 14), _sit(ang(52, 166), lean: 14)],
    props: [..._seat(0, 52, 0, back: false), _pad(16, 88, 42, 68), _gear(34, 0, 34, 72), ..._bar(11)],
  ),
  'Concentration Curl': Motion(
    [
      for (final a in [ang(8, 2), ang(8, 140)]) _sit(a, lean: 46, arm2: to(44, 58), leg: to(34, 6)),
    ],
    props: [..._bench(-28, 16, 43), Disc(on(J.hand), 7)],
  ),
  'Cable Curl': _curl([..._cable(62, 12), ..._bell]),
  'Straight-bar Cable Curl': _curl([..._cable(48, 12), Disc(on(J.hand), 6)]),
  'Spider Curl': Motion(
    [
      for (final a in [ang(0, 4), ang(4, 140)]) Pose(-22, 64, 46, arm: a, leg: to(-50, 6)),
    ],
    props: [_pad(-10, 53, 22, 84), _gear(6, 66, 6, 0), _gear(-10, 0, 30, 0), ..._bar(11)],
  ),
  'Machine Preacher Curl': _preacherMachine,
  'Bayesian Curl': Motion(
    [
      for (final a in [ang(-34, -28), ang(-22, 128)])
        Pose(0, 85, 6, arm: a, arm2: ang(4, 30), leg: to(18, 6), leg2: to(-20, 8)),
    ],
    props: [..._cable(-78, 14), Disc(on(J.hand), 5)],
  ),
  'Rope Hammer Curl': _curl([..._cable(62, 12), ..._rope]),

  // Triceps
  'Close-grip Bench Press': _press(_bar(), grip: 6),
  'Triceps Dip': Motion([
    hang(3, 146, 2, arm: to(2, 92), leg: ang(4, -70)),
    hang(8, 112, 8, arm: to(2, 92), leg: ang(4, -70)),
  ], props: _dipBars),
  'Skull Crusher': Motion([_lie(ang(188, 186)), _lie(ang(194, 292))], props: [..._bench(-52, 38), ..._bar(11)]),
  'Triceps Pushdown': _pushdown([Disc(on(J.hand), 6)]),
  'Rope Pushdown': _pushdown(_rope),
  'Overhead Triceps Ext.': Motion([_up(ang(174, 180)), _up(ang(170, 312))], props: [Disc(on(J.hand), 9)]),
  'DB Kickback': Motion(
    [
      for (final a in [ang(-84, 6), ang(-84, -86)]) Pose(-22, 82, 62, arm: a, arm2: to(28, 62), leg: _stand),
    ],
    props: [..._bench(18, 70, 60), ..._bell],
  ),
  'Close-grip Push-up': Motion([straight(-84, 12, 58, arm: to(36, 5)), straight(-84, 12, 23, arm: to(36, 5))]),
  'Machine Dip': Motion(
    [_sit(to(14, 88), lean: 4), _sit(to(12, 50), lean: 4)],
    props: [..._seat(0, 52, 0), _lever(62, 70, J.hand), _gear(62, 0, 62, 70), ..._bell],
  ),
  'Single-arm Pushdown': Motion(
    [
      for (final a in [ang(4, 118), ang(0, 4)]) _up(a, lean: 8, arm2: _hips),
    ],
    props: [..._cable(48, 184), Disc(on(J.hand), 5)],
  ),

  // Forearms
  'Wrist Curl': _wrist(50, 138),
  'Reverse Curl': _curl(_bar(15)),
  'Dead Hang': Motion(
    [Pose(0, 101.4, 0, arm: to(24, 206), leg: ang(3, 0))],
    view: Seen.front,
    props: _pullBar,
  ),
  'Farmer Carry': _carry(_bells2Heavy),
  'Trap Bar Carry': _carry(_trapBar),
  'Reverse Wrist Curl': _wrist(40, 122),

  // Traps
  'Barbell Shrug': Motion(
    [
      for (final s in [0.0, 11.0]) _facing(ang(4, 0), shrug: s),
    ],
    view: Seen.front,
    props: _longBar(),
  ),
  'DB Shrug': Motion(
    [
      for (final s in [0.0, 11.0]) _facing(ang(8, 4), shrug: s),
    ],
    view: Seen.front,
    props: [
      for (final h in [J.hand, J.hand2]) Disc(on(h, 0, -3), 9),
    ],
  ),

  // Abs
  'Plank': Motion([straight(-84, 12, 35, arm: ang(0, 90))]),
  'Hanging Leg Raise': Motion(
    [
      hang(0, 152, 0, arm: to(0, 206), leg: ang(0), toe: 30),
      hang(-2, 152, -8, arm: to(0, 206), leg: ang(92, 88), toe: 150, curve: 5),
    ],
    props: [
      _gear(-46, 0, -46, 206),
      _gear(-46, 206, 0, 206),
      const Disc(At(0, 206), 5, tone: Tone.gear),
    ],
  ),
  'Cable Crunch': Motion(
    [
      Pose(0, 48, 8, arm: _atHead, leg: to(-40, 7), toe: -90),
      Pose(-6, 46, 82, arm: _atHead, leg: to(-40, 7), toe: -90, curve: 13, nod: 20),
    ],
    props: [..._cable(66, 184), Disc(on(J.hand), 5)],
  ),
  'Ab Wheel Rollout': Motion(
    [
      Pose(-4, 47, 66, arm: to(44, 12), leg: to(-40, 7), toe: -90, curve: 5),
      Pose(30, 34, 86, arm: to(130, 12), leg: to(-40, 7), toe: -90),
    ],
    props: [Disc(on(J.hand), 12, ring: true)],
  ),
  'Dead Bug': Motion([
    for (final i in [0, 1, 0, 2])
      Pose(
        20,
        8,
        -90,
        arm: i == 1 ? ang(262) : ang(180),
        arm2: i == 2 ? ang(262) : ang(180),
        leg: i == 2 ? ang(96, 94) : ang(180, 92),
        leg2: i == 1 ? ang(96, 94) : ang(180, 92),
        toe: 170,
      ),
  ], cycle: true),
  'Russian Twist': Motion(
    [
      for (final s in [1.0, -1.0])
        Pose(0, 14, 9 * s, arm: to(38 * s + 3, 34), arm2: to(38 * s - 3, 34), leg: ang(150, 10, .8, .8), tall: .9),
    ],
    view: Seen.front,
    props: [Disc(on(J.mid), 10)],
  ),
  'Pallof Press': _topFly(ang(70, 229, .6, 1.1), ang(172, 214), [
    _gear(-96, 10, -96, 42, 8),
    const Line(At(-92, 26), At(0, 0, J.mid), w: 2.5, tone: _cord),
    Disc(on(J.mid), 6),
  ]),
  'Side Plank': Motion([straight(-84, 9, 35, arm: ang(182), arm2: ang(2, 90, 1, .5), toe: 40)], caption: Seen.front),
  'Bird Dog': Motion([
    for (final i in [0, 1, 0, 2])
      Pose(
        -26,
        49,
        82,
        arm: i == 1 ? ang(96) : ang(0),
        arm2: i == 2 ? ang(96) : ang(0),
        leg: i == 2 ? ang(-92) : ang(0, -90),
        leg2: i == 1 ? ang(-92) : ang(0, -90),
        toe: i == 2 ? -10 : -90,
        toe2: i == 1 ? -10 : -90,
      ),
  ], cycle: true),
  'Crunch': Motion([_floor(_behindHead), _floor(_behindHead, lean: -58, curve: 8)]),
  'Stomach Vacuum': Motion(
    [Pose(0, 88, 0, arm: _hips, leg: _stand, belly: 9), Pose(0, 88, 0, arm: _hips, leg: _stand, belly: -7)],
    props: [Disc(on(J.belly, 3), 7)],
  ),
  'Ab Crunch Machine': _abMachine,
  "Captain's Chair Knee Raise": Motion(
    [
      hang(0, 150, 0, arm: ang(4, 90), leg: ang(4, 0), toe: 40),
      hang(0, 150, -4, arm: ang(4, 90), leg: ang(98, 4), toe: 70, curve: 4),
    ],
    props: [_pad(-13, 98, -13, 152), _pad(-4, 114, 30, 114), _gear(-26, 0, -26, 160), _gear(-26, 114, -4, 114)],
  ),
  'Decline Sit-up': Motion(
    [
      for (final (l, c) in [(-108.0, 0.0), (-20.0, 7.0)])
        Pose(14, 62, l, arm: _crossed, leg: to(62, 38), toe: 60, curve: c),
    ],
    props: [
      _pad(30, 56, -48, 30),
      _gear(20, 0, 20, 50),
      _gear(-36, 0, -36, 32),
      _gear(20, 34, 50, 48),
      const Disc(At(52, 48), 6, tone: Tone.gear),
    ],
  ),
  'Cable Woodchop': _woodchop([
    _gear(96, 0, 96, 195, 6),
    const Line(At(96, 186), At(0, 0, J.mid), w: 2.5, tone: _cord),
    const Disc(At(96, 186), 5, tone: Tone.gear),
    Disc(on(J.mid), 6),
  ]),

  // Quads
  'Back Squat': _squat(_onBack, _backBar),
  'Front Squat': _squat(rel(98, 210), [Disc(on(J.shoulder, 9, 4), 19, ring: true)], lean: 20, hx: -22, hy: 42),
  'Leg Press': _legPress([_legPressAt(79), _legPressAt(46)]),
  'Hack Squat': _slantSquat,
  'Goblet Squat': _squat(rel(22, 150), [Disc(on(J.hand, 3), 10)], lean: 22, hx: -24, hy: 40),
  'Box Squat': _squat(_onBack, [..._box(-62, -26, 40), ..._backBar], lean: 38, hx: -38, hy: 50),
  'Bulgarian Split Squat': Motion(
    [
      for (final (x, y, l) in [(-2.0, 82.0, 6.0), (-10.0, 48.0, 20.0)])
        Pose(x, y, l, arm: ang(0), arm2: ang(0), leg: to(18, 6), leg2: to(-58, 52), toe2: -60),
    ],
    props: [..._bench(-82, -46), ..._bells],
  ),
  'Walking Lunge': Motion(
    [_lunge(0, 0, 87, 0), _lunge(36, -40, 48, 0), _lunge(0, 0, 87, 0), _lunge(-40, 36, 48, 0)],
    cycle: true,
    props: _bells,
    beat: 900,
  ),
  'Step-up': Motion(
    [
      Pose(-8, 84, 14, arm: ang(0), arm2: ang(0), leg: to(26, 46), leg2: to(-14, 6)),
      Pose(26, 127, 2, arm: ang(0), arm2: ang(0), leg: to(26, 46), leg2: to(24, 46)),
    ],
    props: [..._box(6, 56, 40), ..._bells],
  ),
  'Pistol Squat': Motion([
    Pose(0, 88, 0, arm: ang(60), leg: _stand, leg2: ang(26, 22)),
    Pose(-26, 34, 34, arm: ang(92), leg: _stand, leg2: ang(98, 92), toe2: 160),
  ]),
  'Leg Extension': _legExtension,
  'Wall Sit': Motion(
    [Pose(-34, 47, 0, arm: ang(6, 40), leg: to(8, 6))],
    props: [_gear(-46, 0, -46, 150, 8)],
  ),
  'Smith Machine Squat': Motion(
    [Pose(-6, 86, -2, arm: _onBack, leg: to(16, 6)), Pose(-20, 44, 14, arm: _onBack, leg: to(16, 6))],
    props: [_gear(-12, 0, -12, 178), ..._backBar],
  ),
  'Pendulum Squat': Motion(
    [
      Pose(-2, 86, -12, arm: rel(20, 155), leg: to(18, 10), toe: 100),
      Pose(-16, 46, -2, arm: rel(20, 155), leg: to(18, 10), toe: 100),
    ],
    props: [
      _gear(8, 4, 42, 2, 7),
      _gear(-90, 0, -90, 178, 6),
      Line(const At(-90, 178), on(J.shoulder, -12, 6), w: 5, tone: _load),
      Line(on(J.hip, -13, -4), on(J.shoulder, -13, 8), w: 9, tone: _load),
      Line(on(J.shoulder, -9, 10), on(J.shoulder, 8, 12), w: 8, tone: _load, front: true),
    ],
  ),
  'Belt Squat': Motion(
    [Pose(0, 104, 4, arm: to(40, 128), leg: to(0, 22)), Pose(-26, 62, 24, arm: to(40, 128), leg: to(0, 22))],
    props: [
      _gear(-14, 10, 22, 10, 9),
      _gear(46, 0, 40, 130),
      Line(on(J.hip, -7, 4), on(J.hip, 9, 0), w: 6, tone: _load, front: true),
      Line(on(J.hip, 8, 0), const At(6, 16), w: 3, tone: _cord, front: true),
    ],
  ),

  // Hamstrings
  'Romanian Deadlift': _hinge(_bar(), low: 42),
  'Good Morning': _hinge(_backBar, arm: _onBack, bottomArm: _onBack, lean: 70),
  'Single-leg RDL': Motion(
    [
      Pose(0, 88, 0, arm: ang(4), leg: ang(-4, -14), leg2: _stand, toe: 80, toe2: 90),
      Pose(-6, 87, 80, arm: ang(0), leg: ang(-94, -92), leg2: _stand, toe: 0, toe2: 90),
    ],
    props: [Disc(on(J.hand), 8)],
  ),
  'Lying Leg Curl': _lyingCurl,
  'Seated Leg Curl': _seatedCurl,
  'Nordic Curl': Motion(
    [
      Pose(0, 48, 0, arm: rel(20, 140), leg: to(-40, 7), toe: -90),
      Pose(35, 29, 57, arm: rel(35, 130), leg: to(-40, 7), toe: -90),
    ],
    props: [
      const Disc(At(-38, 18), 7, tone: Tone.gear),
      _gear(-54, 3, -54, 20),
    ],
  ),
  'Standing Leg Curl': Motion(
    [
      Pose(0, 88, 10, arm: to(40, 112), leg: ang(0, -4), leg2: _stand),
      Pose(0, 88, 10, arm: to(40, 112), leg: ang(0, -104), leg2: _stand, toe: -20, toe2: 90),
    ],
    props: [
      _gear(42, 0, 42, 116),
      _pad(13, 56, 13, 78),
      _gear(16, 66, 42, 66),
      Line(const At(0, 46), on(J.foot), w: 4, tone: _load),
      _roll(J.foot, -6, -3),
    ],
  ),
  'Glute-ham Raise': Motion(
    [
      Pose(22, 64, 90, arm: _crossed, leg: to(-60, 64), toe: 0),
      Pose(-14, 102, 4, arm: _crossed, leg: to(-60, 64), toe: 0),
    ],
    props: [
      const Disc(At(-8, 50), 13, tone: Tone.gear, front: false),
      _gear(-8, 0, -8, 50),
      _gear(-70, 54, -70, 74, 7),
      const Disc(At(-54, 76), 6, tone: Tone.gear),
      _gear(-70, 0, -70, 60),
    ],
  ),
  'Stiff-leg Deadlift': _hinge(_bar(), lean: 92, hx: -14, hy: 86.5, low: 30),

  // Glutes
  'Hip Thrust': Motion(
    [Pose(0, 28, -61, arm: to(2, 40), leg: to(48, 6)), Pose(6, 52, -90, arm: to(4, 64), leg: to(48, 6))],
    props: [..._bench(-62, -32), Disc(on(J.hip, 0, 13), 19, ring: true)],
  ),
  'Glute Bridge': Motion([
    Pose(5, 8, -90, arm: ang(90), leg: to(48, 6)),
    Pose(2, 31, -117, arm: ang(94, 90), leg: to(48, 6), nod: 27),
  ]),
  'Sumo Deadlift': Motion(
    [Pose(0, 46, 0, arm: ang(-4, 0), leg: to(46, 6), tall: .78), Pose(0, 77, 0, arm: ang(-4, 0), leg: to(46, 6))],
    view: Seen.front,
    props: _longBar(out: 52, plate: 20),
  ),
  'Reverse Lunge': Motion([
    Pose(0, 88, 0, arm: ang(0), arm2: ang(0), leg: to(0, 6), leg2: to(-2, 6)),
    Pose(-28, 48, 8, arm: ang(0), arm2: ang(0), leg: to(0, 6), leg2: to(-72, 12), toe2: 20),
  ], props: _bells),
  'Kettlebell Swing': Motion(
    [Pose(-26, 74, 66, arm: ang(-26, -30), leg: _stand), _up(ang(84, 90), lean: -3)],
    props: [
      Line(on(J.hand, -4), on(J.hand, 4), w: 5, tone: _load, front: true),
      Disc(on(J.hand, 0, -10), 10),
    ],
    beat: 750,
  ),
  'Banded Hip Hinge': _hinge(
    [_gear(-88, 0, -88, 40, 6), Line(const At(-88, 24), on(J.hip, 8, 0), w: 5, tone: _load, front: true)],
    arm: _hips,
    bottomArm: _hips,
    lean: 66,
  ),
  'Cable Kickback': Motion(
    [
      for (final l in [ang(6, 0), ang(-38, -44)])
        Pose(0, 88, 20, arm: to(52, 112), leg: l, leg2: _stand, toe: l.a > 0 ? 90 : 40, toe2: 90),
    ],
    props: [
      ..._cable(58, 14, j: J.foot),
      Disc(on(J.foot), 6),
    ],
  ),
  'Hip Abduction': _hipOut,
  'Banded Lateral Walk': Motion(
    [
      Pose(-14, 78, 0, arm: ang(30, -40), leg: to(4, 6), leg2: to(-32, 6, flip: true)),
      Pose(0, 74, 0, arm: ang(30, -40), leg: to(38, 6), leg2: to(-32, 6, flip: true)),
      Pose(14, 78, 0, arm: ang(30, -40), leg: to(38, 6), leg2: to(4, 6, flip: true)),
      Pose(0, 74, 0, arm: ang(30, -40), leg: to(38, 6), leg2: to(-32, 6, flip: true)),
    ],
    view: Seen.front,
    cycle: true,
    beat: 700,
    props: [Line(on(J.foot2, 0, 9), on(J.foot, 0, 9), w: 5, tone: _load, front: true)],
  ),
  'Hip Adduction': _hipIn,
  'Cable Pull-through': _hinge(
    [..._cable(-84, 16), Disc(on(J.hand), 5)],
    arm: ang(8, 4),
    bottomArm: ang(-28, -34),
    lean: 72,
    hy: 78,
  ),
  'Glute Kickback Machine': Motion(
    [
      for (final (l, t) in [(ang(48, -46), 40.0), (ang(-42, -48), 40.0)])
        Pose(-8, 86, 58, arm: to(52, 84), leg: l, leg2: _stand, toe: t, toe2: 90),
    ],
    props: [
      _pad(14, 76, 44, 95),
      _gear(32, 0, 32, 84),
      _gear(32, 72, 54, 84),
      Line(on(J.foot, -11, 1), on(J.foot, 6, -14), w: 7, tone: _load),
      _lever(-8, 130, J.foot, -4, -6),
    ],
  ),

  // Calves
  'Standing Calf Raise': _calfRaise,
  'Seated Calf Raise': Motion(
    [
      for (final (h, t) in [(10.0, 105.0), (24.0, 40.0)]) Pose(-42, 53, 0, arm: to(-4, 68), leg: to(0, h), toe: t),
    ],
    props: [
      _gear(6, 7, 26, 7, 13),
      _pad(-56, 40, -26, 40),
      _gear(-42, 0, -42, 38),
      Line(on(J.knee, -12, 11), on(J.knee, 6, 11), w: 9, tone: _load, front: true),
      _lever(48, 30, J.knee, 4, 11),
      _gear(48, 0, 48, 30),
    ],
  ),
  'Donkey Calf Raise': Motion(
    [
      for (final (h, t) in [(10.0, 105.0), (24.0, 40.0)]) Pose(0, h + 82, 78, arm: to(66, 76), leg: to(0, h), toe: t),
    ],
    props: [
      _gear(6, 7, 26, 7, 13),
      ..._box(54, 88, 72),
      Line(on(J.hip, -6, 13), on(J.hip, 18, 15), w: 9, tone: _load, front: true),
    ],
  ),
  'Leg Press Calf Raise': _legPress([_legPressAt(76, toe: 205), _legPressAt(81.5, toe: 172)]),
  'Tibialis Raise': Motion(
    [
      for (final t in [90.0, 132.0]) Pose(-22, 82, -6, arm: ang(4, 8), leg: to(2, 6), toe: t),
    ],
    props: [_gear(-42, 0, -42, 178, 8)],
  ),

  // Cardio
  'Rower Intervals': Motion(
    [
      Pose(-2, 32, 26, arm: ang(88, 86), leg: to(42, 26), toe: 130),
      Pose(-34, 32, 8, arm: ang(84, 84), leg: to(42, 26), toe: 130),
      Pose(-36, 32, -18, arm: to(-34, 66), leg: to(42, 26), toe: 130),
    ],
    props: [
      _gear(-90, 14, 84, 14, 6),
      _gear(-84, 0, -84, 14),
      Line(on(J.hip, -12, -13), on(J.hip, 12, -13), w: 8),
      const Disc(At(82, 34), 20, tone: Tone.gear, ring: true, front: false),
      const Line(At(74, 48), At(0, 0, J.hand), w: 2.5, tone: _cord),
      _gear(44, 12, 58, 36, 7),
      ..._bell,
    ],
    beat: 700,
  ),
  'Assault Bike': _bike(arms: true, lean: 14),
  'Bike Sprint': _bike(lean: 44, beat: 130),
  'Sled Push': _stride(
    52,
    30,
    24,
    fixed: to(76, 96),
    beat: 300,
    props: [
      _gear(70, 6, 130, 6, 8),
      _gear(76, 8, 76, 112),
      _gear(110, 8, 110, 40),
      const Disc(At(110, 26), 16, ring: true, front: false),
    ],
  ),
  'Burpee': Motion(
    [
      _up(ang(4, 10)),
      Pose(-24, 40, 66, arm: to(34, 5), leg: to(-4, 8), toe: 60),
      straight(-92, 12, 58, arm: to(34, 5)),
      straight(-92, 12, 20, arm: to(34, 5)),
      straight(-92, 12, 58, arm: to(34, 5)),
      Pose(-24, 40, 66, arm: to(34, 5), leg: to(-4, 8), toe: 60),
      Pose(0, 108, 0, arm: ang(172, 178), leg: to(0, 26), toe: 30),
    ],
    cycle: true,
    beat: 620,
  ),
  'Jump Rope': Motion(
    [
      for (final (h, y) in [(0.0, 330.0), (12.0, -78.0)])
        Pose(0, 87 + h, 0, arm: ang(18, 62), leg: to(9, 6 + h), aux: (x: 0, y: y)),
    ],
    view: Seen.front,
    props: [
      Line(on(J.hand2), on(J.hand), w: 3, tone: _load, bend: on(J.aux)),
      Disc(on(J.hand), 4),
      Disc(on(J.hand2), 4),
    ],
    beat: 380,
  ),
  'Box Jump': Motion(
    [
      _up(ang(4, 10)),
      Pose(-24, 54, 44, arm: ang(-50, -40), leg: _stand),
      Pose(34, 118, 18, arm: ang(110, 120), leg: to(50, 66), toe: 80),
      Pose(40, 88, 34, arm: ang(70, 90), leg: to(58, 46)),
      Pose(58, 128, 0, arm: ang(4, 10), leg: to(58, 46)),
    ],
    props: [..._box(38, 90, 40)],
    beat: 560,
  ),
  'Battle Ropes': Motion(
    [
      for (final u in [true, false])
        Pose(
          -16,
          68,
          24,
          arm: to(44, u ? 118 : 72),
          arm2: to(44, u ? 72 : 118),
          leg: _stand,
          aux: (x: 92, y: u ? 10 : 118),
        ),
    ],
    props: [
      Line(on(J.hand2), const At(150, 4), w: 5, bend: on(J.aux, 0, 0)),
      Line(on(J.hand), const At(150, 4), w: 5, tone: _load, bend: on(J.aux, 24, -4)),
      const Disc(At(150, 6), 6, tone: Tone.gear),
    ],
    beat: 300,
  ),
  'Mountain Climber': Motion([
    for (final n in [true, false])
      Pose(
        -7,
        44,
        70,
        arm: to(40, 5),
        leg: n ? to(-10, 14) : to(-84, 12),
        leg2: n ? to(-84, 12) : to(-10, 14),
        toe: 20,
        toe2: 20,
      ),
  ], beat: 420),
  'Easy Run': _stride(8, 30, 44, bounce: 3, beat: 220),
  'Zone 2 Bike': _bike(),
  'Incline Walk': _stride(
    10,
    24,
    14,
    rise: .18,
    beat: 300,
    props: [_gear(-60, -5, 64, 17, 8), _gear(64, 14, 64, 112), _gear(50, 112, 68, 112)],
  ),
  'Stair Climber': Motion(
    [
      for (final n in [true, false])
        Pose(0, 98, 12, arm: to(42, 110), leg: n ? to(20, 46) : to(-2, 18), leg2: n ? to(-2, 18) : to(20, 46)),
    ],
    props: [
      _gear(-16, 12, 14, 12),
      _gear(14, 12, 14, 40),
      _gear(8, 40, 44, 40),
      _gear(44, 40, 44, 66),
      _gear(44, 66, 66, 66),
      _gear(66, 0, 66, 66),
      _gear(66, 66, 40, 112),
    ],
    beat: 600,
  ),
  'Elliptical': Motion(
    [
      for (final (a, y1, y2) in [(24.0, 22.0, 22.0), (0.0, 14.0, 34.0), (-24.0, 22.0, 22.0), (0.0, 34.0, 14.0)])
        Pose(0, 100, 4, arm: to(38 - a * .6, 124), arm2: to(38 + a * .6, 124), leg: to(a, y1), leg2: to(-a, y2)),
    ],
    cycle: true,
    beat: 330,
    props: [
      const Disc(At(-66, 26), 22, ring: true, front: false, tone: Tone.gear),
      _gear(-66, 2, 66, 2),
      Line(const At(-66, 26), on(J.foot2, 12, -6), w: 5),
      Line(const At(-66, 26), on(J.foot, 12, -6), w: 5, tone: _load),
      Line(const At(50, 40), on(J.hand2), w: 5),
      Line(const At(50, 40), on(J.hand), w: 5, tone: _load),
      _gear(50, 2, 50, 40),
    ],
  ),
  'Ski Erg': Motion(
    [_up(ang(140, 168), lean: 6), Pose(-22, 74, 52, arm: ang(-10, -20), leg: _stand)],
    props: [
      _gear(66, 0, 66, 205, 7),
      const Line(At(62, 198), At(0, 0, J.hand), w: 2.5, tone: _cord),
      const Disc(At(66, 186), 14, ring: true, front: false, tone: Tone.gear),
      ..._bell,
    ],
  ),

  // Mobility
  'Cat-Cow': Motion([
    for (final (c, n) in [(15.0, 45.0), (-11.0, -35.0)])
      Pose(-26, 49, 84, arm: ang(0), leg: ang(0, -90), toe: -90, curve: c, nod: n),
  ], beat: 1500),
  "World's Greatest Stretch": Motion([
    for (final a in [ang(4, 0), ang(178)])
      Pose(-20, 44, 62, arm: a, arm2: to(28, 5), leg: to(30, 6), leg2: to(-96, 12), toe2: 20),
  ], beat: 1500),
  '90/90 Hip Switch': Motion(
    [
      for (final (a, b) in [
        (ang(165, 270), ang(-90, 0)),
        (ang(140, 180, .6, .3), ang(-140, -180, .6, .3)),
        (ang(90, 0), ang(-165, -270)),
      ])
        Pose(0, -4, 0, arm: ang(40, 20, .7), leg: a, leg2: b),
    ],
    view: Seen.above,
    beat: 1300,
  ),
  'Thoracic Rotation': Motion(
    [
      for (final a in [ang(90), ang(262, 268)]) Pose(0, 50, 0, arm: a, arm2: ang(90), leg: ang(88, -4), toe: 60),
    ],
    floor: false,
    caption: Seen.above,
    beat: 1500,
    props: _mat(0, 128),
  ),
  'Couch Stretch': Motion(
    [Pose(16, 45, 2, arm: to(52, 56), leg: ang(-30, 178), leg2: to(56, 6), toe: 178, toe2: 90)],
    props: [_gear(-16, 0, -16, 140, 8)],
  ),
  'Lying Quad Stretch': Motion(
    [Pose(0, 0, 0, arm: ang(-18, -12), arm2: ang(170, 150), leg: ang(-8, -166), leg2: ang(4, 0), toe: -170, toe2: 40)],
    floor: false,
    caption: Seen.above,
    props: _mat(-88, 92),
  ),
  'Deep Squat Hold': Motion([Pose(-22, 30, 28, arm: rel(52, 150), leg: _stand)]),
  'Doorway Pec Stretch': Motion(
    [Pose(0, 87.5, 0, arm: ang(90, 180), leg: to(11, 6))],
    view: Seen.front,
    props: [_gear(-52, 0, -52, 200, 8), _gear(52, 0, 52, 200, 8), _gear(-52, 200, 52, 200, 8)],
  ),

  // Pneumatics
  'Keiser Seated Chest Press': _chestPress,
  'Keiser Seated Row': _machineRow,
  'Keiser Lat Pulldown': _latPulldown,
  'Keiser Military Press': _shoulderPress,
  'Keiser Seated Biceps Curl': _preacherMachine,
  'Keiser Triceps Extension': Motion(
    [_sit(ang(56, 168), lean: 14), _sit(ang(56, 58), lean: 14)],
    props: [
      ..._seat(0, 52, 0, back: false),
      _pad(16, 88, 42, 68),
      _gear(34, 0, 34, 72),
      _lever(37, 84, J.hand),
      ..._bell,
    ],
  ),
  'Keiser Standing Squat Machine': Motion(
    [_up(rel(20, 155)), Pose(-26, 44, 26, arm: rel(20, 155), leg: _stand)],
    props: [..._shoulderPads, _lever(-96, 90, J.shoulder, -30, 9), _gear(-96, 0, -96, 90), _gear(-16, 1, 28, 1, 6)],
  ),
  'Keiser Seated Leg Press': Motion(
    [
      for (final x in [52.0, 76.0]) Pose(0, 40, -14, arm: rel(8, 20), leg: to(x, 46), toe: 175),
    ],
    props: [
      ..._seat(0, 40, -14),
      Line(on(J.foot, 5, -8), on(J.foot, 3, 22), w: 7, tone: _load, front: true),
      _lever(100, 4, J.foot, 6, 2),
    ],
  ),
  'Keiser Leg Extension': _legExtension,
  'Keiser Seated Leg Curl': _seatedCurl,
  'Keiser Lying Leg Curl': _lyingCurl,
  'Keiser Standing Calf Raise': _calfRaise,
  'Keiser Hip Abductor': _hipOut,
  'Keiser Hip Adductor': _hipIn,
  'Keiser Abdominal Machine': _abMachine,
  'Keiser Lower Back Extension': Motion(
    [_sit(_crossed, lean: 48, y: 54, curve: 6), _sit(_crossed, lean: -16, y: 54)],
    props: [
      ..._seat(0, 54, 0, back: false),
      _pad(-14, 50, -14, 66),
      Line(on(J.shoulder, -14, -10), on(J.shoulder, -12, 6), w: 9, tone: _load),
      _lever(-30, 40, J.shoulder, -14, -4),
      _gear(-30, 0, -30, 40),
    ],
  ),
  'Keiser Pec Fly / Rear Delt': _topFly(ang(98, 104), ang(172, 188), [
    const Line(At(-18, -14), At(18, -14), w: 9),
    ..._topLevers(-14),
  ]),
  'Keiser Functional Trainer': _woodchop([
    for (final s in [-1.0, 1.0]) _gear(96 * s, 0, 96 * s, 195, 6),
    const Line(At(96, 186), At(0, 0, J.mid), w: 2.5, tone: _cord),
    const Disc(At(96, 186), 5, tone: Tone.gear),
    Disc(on(J.mid), 6),
  ]),
};

/// An exercise mat under someone lying on their side, seen from above.
List<Prop> _mat(double y1, double y2) => [_gear(0, y1 + 20, 0, y2 - 10, 96)];

const _rope = [Across(J.hand, J.elbow, 7)];
final _bells2Heavy = [
  for (final h in [J.hand2, J.hand]) ...[
    Line(on(h, -13), on(h, 13), w: 5, tone: _load, front: true),
    for (final s in [-13.0, 13.0]) Line(on(h, s, -7), on(h, s, 7), w: 8, tone: _load, front: true),
  ],
];
final _trapBar = [
  Line(on(J.hand, -34, -5), on(J.hand, 34, -5), w: 5, tone: _load, front: true),
  for (final s in [-26.0, 26.0]) Disc(on(J.hand, s, -5), 19, ring: true),
];

/// Lying flyes from behind the head, shoulders at [y].
Motion _headOn(double y, double open) => Motion(
  [
    for (final a in [ang(open, open + 14), ang(192, 197)]) Pose(0, y + 8, 0, arm: a, leg: to(34, 6)),
  ],
  view: Seen.lying,
  props: [_pad(-14, y - 5, 14, y - 5), _gear(0, 0, 0, y - 8, 7), _gear(-16, 1, 16, 1), ..._wideBells],
);

/// Two cables drawn together in front of the body.
Motion _crossover(double pulley, Limb open, Limb shut) => Motion(
  [_facing(open), _facing(shut)],
  view: Seen.front,
  props: [
    for (final (h, s) in [(J.hand, 1.0), (J.hand2, -1.0)]) ...[
      _gear(100 * s, 0, 100 * s, 192, 6),
      Line(At(100 * s, pulley), on(h), w: 2.5, tone: _cord),
      Disc(At(100 * s, pulley), 5, tone: Tone.gear),
      Disc(on(h), 5),
    ],
  ],
);

Motion _cableRow({required bool both}) => Motion(
  [
    for (final (h, l) in [(to(58, 74), 12.0), (to(8, 66), -4.0)])
      Pose(-10, 34, l, arm: h, arm2: both ? null : ang(20, 50), leg: to(64, 26), toe: 165),
  ],
  props: [
    _pad(-28, 21, 14, 21),
    _gear(-8, 0, -8, 20),
    _gear(72, 14, 66, 48, 7),
    ..._cable(104, 62, top: 150),
    ..._bell,
  ],
);

/// Only the wrists move, forearms resting on the thighs.
Motion _wrist(double low, double high) => Motion(
  [
    for (final w in [low, high]) _sit(ang(-42, 86), lean: 40, wrist: w, leg: to(34, 6)),
  ],
  props: [..._bench(-28, 16, 43), Disc(on(J.grip), 11, ring: true)],
);

Pose _lunge(double near, double far, double y, double x) => Pose(
  x,
  y,
  y < 60 ? 6 : 0,
  arm: ang(0),
  arm2: ang(0),
  leg: to(near, near < 0 ? 12 : 6),
  leg2: to(far, far < 0 ? 12 : 6),
  toe: near < 0 ? 20 : 90,
  toe2: far < 0 ? 20 : 90,
);
