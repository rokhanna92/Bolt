import '../core/format.dart';
import '../data/bolt_store.dart';
import '../services/backup.dart' if (dart.library.js_interop) '../web/backup.dart';

/// Lets the user pick a backup file and puts it on this phone. Says so when
/// the file cannot be used; cancelling changes nothing.
Future<void> pickBackup(BoltStore store) async {
  try {
    final text = await BackupFiles.open();
    if (text == null) return;
    final error = store.restore(text);
    if (error != null) store.toast(error);
  } catch (_) {
    store.toast(tx('Could not read that file'));
  }
}
