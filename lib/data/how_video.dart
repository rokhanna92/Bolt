import '../l10n/l10n.dart';

/// Gym shorthand spelled out, so a video search finds it.
const _long = {'DB': 'Dumbbell', 'RDL': 'Romanian Deadlift', 'Ext.': 'Extension'};

/// Videos of how to do the exercise [name], in the app's language. A search
/// and not one fixed video, which could be taken down.
Uri howVideo(String name) {
  final words = isSerbian
      ? '${tx(name)} vežba pravilna tehnika'
      : '${name.split(' ').map((w) => _long[w] ?? w).join(' ')} exercise proper form';
  return Uri.https('www.youtube.com', '/results', {'search_query': words});
}
