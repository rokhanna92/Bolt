import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/motion.dart';
import '../l10n/l10n.dart';
import '../theme/text_styles.dart';
import '../theme/tokens.dart';

/// Plays an exercise's [motion] in a loop. With animations turned off on the
/// phone it shows the start, with the end of the move faintly behind it.
class MotionView extends StatefulWidget {
  const MotionView({super.key, required this.motion, required this.name});

  final Motion motion;
  final String name;

  @override
  State<MotionView> createState() => _MotionViewState();
}

class _MotionViewState extends State<MotionView> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this);

  void _play() {
    final m = widget.motion;
    if (m.still || MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
      _c.value = 0;
    } else {
      _c.duration = Duration(milliseconds: m.beat * m.steps);
      _c.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _play();
  }

  @override
  void didUpdateWidget(MotionView old) {
    super.didUpdateWidget(old);
    if (old.motion != widget.motion) _play();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: '${tx(widget.name)}, ${tx(widget.motion.caption.label)}',
    child: ExcludeSemantics(
      child: Container(
        height: 210,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: BoltColors.surface1,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: BoltColors.lineSoft),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: MotionPainter(widget.motion, _c, ghost: MediaQuery.disableAnimationsOf(context)),
              ),
            ),
            Positioned(
              left: 12,
              top: 10,
              child: Text(
                tx(widget.motion.caption.label).toUpperCase(),
                style: BoltText.m(9, weight: 700, color: BoltColors.muted),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class MotionPainter extends CustomPainter {
  MotionPainter(this.motion, this.clock, {this.ghost = false}) : super(repaint: clock);

  final Motion motion;

  /// 0 to 1 over one full loop.
  final Animation<double> clock;
  final bool ghost;

  late final Rect _box = _bounds();

  Rect _bounds() {
    Rect? r;
    void add(Pt p, double pad) {
      final b = Rect.fromCircle(center: Offset(p.x, p.y), radius: pad);
      r = r?.expandToInclude(b) ?? b;
    }

    final n = motion.still ? 0 : motion.steps * 4;
    for (var i = 0; i <= n; i++) {
      final p = motion.at(i / 4);
      for (final e in p.entries) {
        if (e.key != J.aux) add(e.value, e.key == J.head ? 12 : 6);
      }
      for (final o in motion.props) {
        switch (o) {
          case Line():
            add(o.a.on(p), o.w / 2);
            add(o.b.on(p), o.w / 2);
            if (o.bend case final c?) {
              final a = o.a.on(p), b = o.b.on(p), m = c.on(p);
              add((x: (a.x + b.x + 2 * m.x) / 4, y: (a.y + b.y + 2 * m.y) / 4), o.w / 2);
            }
          case Disc():
            add(o.c.on(p), o.r);
          case Across():
            add(p[o.hand]!, o.len);
        }
      }
    }
    return r!;
  }

  /// Slows into each end of the move and rests there for a moment.
  double _step() {
    final s = clock.value * motion.steps;
    if (motion.still || motion.beat < 500) return s;
    final t = ((s - s.floor() - .12) / .76).clamp(0.0, 1.0);
    return s.floor() + Curves.easeInOut.transform(t);
  }

  @override
  void paint(Canvas canvas, Size size) {
    const edge = 16.0, top = 26.0;
    final room = Size(size.width - edge * 2, size.height - top - edge);
    final scale = math.min(1.35, math.min(room.width / _box.width, room.height / _box.height));
    canvas.save();
    // On the floor the figure stands at the bottom, otherwise in the middle.
    final low = motion.floor ? size.height - edge : top + room.height / 2 + _box.height * scale / 2;
    canvas.translate(size.width / 2 - _box.center.dx * scale, low + _box.top * scale);
    canvas.scale(scale, -scale);
    if (motion.floor) {
      final p = Paint()
        ..color = BoltColors.line
        ..strokeWidth = 2;
      canvas.drawLine(Offset(_box.center.dx - 500, -1), Offset(_box.center.dx + 500, -1), p);
    }
    if (ghost && !motion.still) {
      canvas.saveLayer(null, Paint()..color = const Color(0x40000000));
      _figure(canvas, motion.at((motion.cycle ? 1 : motion.poses.length - 1).toDouble()));
      canvas.restore();
    }
    _figure(canvas, motion.at(_step()));
    canvas.restore();
  }

  void _figure(Canvas canvas, Map<J, Pt> p) {
    Offset o(J j) => Offset(p[j]!.x, p[j]!.y);
    const near = BoltColors.text;
    const far = Color(0xFF7C8375);
    final wide = motion.view != Seen.side;
    final flat = motion.view.flat;

    void stroke(List<Offset> pts, double w, Color c, {bool edge = true}) {
      final path = Path()..addPolygon(pts, false);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      // A rim in the panel's color keeps limbs apart where they cross.
      if (edge) {
        canvas.drawPath(
          path,
          paint
            ..color = BoltColors.surface1
            ..strokeWidth = w + 3.5,
        );
      }
      canvas.drawPath(
        path,
        paint
          ..color = c
          ..strokeWidth = w,
      );
    }

    void leg(bool second, Color c) {
      final (h, k, f, t) = second
          ? (o(J.hip2), o(J.knee2), o(J.foot2), o(J.toe2))
          : (o(J.hip), o(J.knee), o(J.foot), o(J.toe));
      stroke([h, k, f], 9, c);
      stroke([f, t], 6.5, c, edge: false);
    }

    void arm(bool second, Color c) {
      stroke(second ? [o(J.shoulder2), o(J.elbow2), o(J.hand2)] : [o(J.shoulder), o(J.elbow), o(J.hand)], 7.5, c);
      if (!second && p[J.grip] != p[J.hand]) stroke([o(J.hand), o(J.grip)], 6, c, edge: false);
    }

    for (final e in motion.props) {
      if (!e.front) _prop(canvas, e, p);
    }
    final both = motion.poses.any((x) => x.arm2 != null), bothLegs = motion.poses.any((x) => x.leg2 != null);
    final back = wide ? near : far;
    if (wide || both) arm(true, back);
    if (wide || bothLegs) leg(true, back);
    if (wide) leg(false, near);

    // The torso, rounded through the middle of the back.
    final neck = Offset.lerp(o(J.shoulder), o(J.shoulder2), .5)!, base = Offset.lerp(o(J.hip), o(J.hip2), .5)!;
    final m = o(J.belly);
    final ctrl = Offset(2 * m.dx - (neck.dx + base.dx) / 2, 2 * m.dy - (neck.dy + base.dy) / 2);
    final body = Paint()
      ..color = near
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = wide ? 20 : 14;
    if (!flat) {
      canvas.drawPath(
        Path()
          ..moveTo(base.dx, base.dy)
          ..quadraticBezierTo(ctrl.dx, ctrl.dy, neck.dx, neck.dy),
        body,
      );
    }
    if (wide) {
      canvas.drawLine(o(J.shoulder), o(J.shoulder2), body..strokeWidth = flat ? 17 : 11);
      if (!flat) canvas.drawLine(o(J.hip), o(J.hip2), body..strokeWidth = 12);
    } else {
      leg(false, near);
    }
    if (wide) arm(false, near);
    final head = o(J.head);
    canvas.drawCircle(head, flat ? 13 : 12.5, Paint()..color = BoltColors.surface1);
    canvas.drawCircle(head, 10.5, Paint()..color = near);
    if (!wide) arm(false, near);
    for (final e in motion.props) {
      if (e.front) _prop(canvas, e, p);
    }
  }

  void _prop(Canvas canvas, Prop e, Map<J, Pt> p) {
    final color = switch (e.tone) {
      Tone.gear => const Color(0xFF4B5246),
      Tone.load => BoltColors.neon,
      Tone.cord => BoltColors.neon.withAlpha(0xB0),
    };
    Offset at(At a) => Offset(a.on(p).x, a.on(p).y);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    switch (e) {
      case Line():
        final a = at(e.a), b = at(e.b);
        final path = Path()..moveTo(a.dx, a.dy);
        if (e.bend case final c?) {
          path.quadraticBezierTo(at(c).dx, at(c).dy, b.dx, b.dy);
        } else {
          path.lineTo(b.dx, b.dy);
        }
        canvas.drawPath(path, paint..strokeWidth = e.w);
      case Disc():
        if (e.ring) {
          canvas.drawCircle(at(e.c), e.r, Paint()..color = color.withAlpha(0x2E));
          canvas.drawCircle(at(e.c), e.r - 1.5, paint..strokeWidth = 3);
          canvas.drawCircle(at(e.c), 3.5, Paint()..color = color);
        } else {
          canvas.drawCircle(at(e.c), e.r, Paint()..color = color);
        }
      case Across():
        final h = Offset(p[e.hand]!.x, p[e.hand]!.y), v = h - Offset(p[e.elbow]!.x, p[e.elbow]!.y);
        final n = v.distance < 1 ? const Offset(1, 0) : Offset(-v.dy, v.dx) / v.distance;
        canvas.drawLine(h - n * e.len, h + n * e.len, paint..strokeWidth = 4);
        for (final s in [-1, 1]) {
          final c = h + n * (e.len * s), d = Offset(-n.dy, n.dx) * 4;
          canvas.drawLine(c - d, c + d, paint..strokeWidth = 6);
        }
    }
  }

  @override
  bool shouldRepaint(MotionPainter old) => old.motion != motion || old.ghost != ghost;
}
