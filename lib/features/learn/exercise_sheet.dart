import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';

import '../../app/router.dart';
import '../../data/bolt_store.dart';
import '../../data/how_video.dart';
import '../../data/lifts.dart';
import '../../data/seed/learn.dart';
import '../../data/seed/motions.dart';
import '../../theme/text_styles.dart';
import '../../theme/tokens.dart';
import '../../widgets/box.dart';
import '../../widgets/common.dart';
import '../../widgets/motion_view.dart';
import '../../widgets/tap.dart';

/// How to do an exercise: the move drawn, a video search, numbered cues and
/// the common mistake.
class ExerciseSheet extends StatelessWidget {
  const ExerciseSheet({super.key, required this.name});

  final String name;

  Future<void> _watch(BoltStore store) async {
    var opened = false;
    try {
      opened = await launchUrl(howVideo(name), mode: LaunchMode.externalApplication);
    } on PlatformException {
      // No browser or YouTube app: said below.
    }
    if (!opened) store.toast(tx('Could not open YouTube on this phone.'));
  }

  @override
  Widget build(BuildContext context) {
    final h = kHow[name];
    if (h == null) return const SizedBox(height: 120);
    final motion = kMotions[name];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Kicker(tx(h.muscles).toUpperCase(), size: 10),
        const SizedBox(height: 6),
        Text(tx(name).toUpperCase(), style: BoltText.display(34, color: BoltColors.neon, height: 1)),
        Consumer(
          builder: (context, ref, _) {
            final d = ref.watch(boltProvider);
            final store = ref.read(boltProvider.notifier);
            final t = (d.account?.isTrainee ?? false) ? store.trOrNull(d.account!.id) : null;
            if (t == null || liftHistory(store.plan(t.id), name).isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Tap(
                  onTap: () {
                    Navigator.of(context).pop();
                    rootNavigatorKey.currentContext?.push('/lift/${Uri.encodeComponent(name)}');
                  },
                  child: Text(
                    tx('Your progress on this lift →'),
                    style: BoltText.a(13, weight: 700, color: BoltColors.neon),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        if (motion != null) ...[MotionView(motion: motion, name: name), const SizedBox(height: 10)],
        Consumer(
          builder: (context, ref, _) => OutlineButton(
            label: tx('Watch videos on YouTube'),
            height: 44,
            radius: 12,
            fontSize: 13,
            onTap: () => _watch(ref.read(boltProvider.notifier)),
          ),
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < h.cues.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: BoltColors.neon, shape: BoxShape.circle),
                child: Text('${i + 1}', style: BoltText.m(12, weight: 700, color: BoltColors.onNeon, height: 1)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(tx(h.cues[i]), style: BoltText.a(14, height: 1.45)),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        BoltBox(
          radius: 14,
          color: BoltColors.warn.withAlpha(0x0F),
          stroke: Stroke(BoltColors.warn.withAlpha(0x73)),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Kicker(tx('COMMON MISTAKE'), size: 9, color: BoltColors.warn),
              const SizedBox(height: 4),
              Text(tx(h.avoid), style: BoltText.a(13, height: 1.45)),
            ],
          ),
        ),
      ],
    );
  }
}
