import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as s3;

/// Fichiers de la base locale. La base n'est pas chiffrée : sans comptes ni
/// mot de passe administrateur, une clé perdue rendrait les données
/// irrécupérables. La protection des crédits passe par le PIN facultatif (E5-S6).
class DbFiles {
  DbFiles._();

  static const String dbName = 'ma_boutique.sqlite';
  static const String pendingRestoreName = 'restore.pending.sqlite';

  static Future<File> databaseFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, dbName));
  }

  static Future<File> pendingRestoreFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, pendingRestoreName));
  }

  static bool _opens(File file) {
    s3.Database? db;
    try {
      db = s3.sqlite3.open(file.path);
      db.select('SELECT count(*) FROM sqlite_master');
      return true;
    } catch (_) {
      return false;
    } finally {
      db?.dispose();
    }
  }

  /// Une sauvegarde en attente remplace la base avant son ouverture.
  /// L'ancienne base est gardée à côté (`.before-restore`).
  static Future<void> _applyPendingRestore(File file) async {
    final pending = await pendingRestoreFile();
    if (!pending.existsSync()) return;
    if (!_opens(pending)) {
      pending.deleteSync();
      return;
    }
    if (file.existsSync()) {
      final prev = File('${file.path}.before-restore');
      if (prev.existsSync()) prev.deleteSync();
      file.renameSync(prev.path);
    }
    pending.renameSync(file.path);
  }

  static LazyDatabase openConnection() {
    return LazyDatabase(() async {
      final file = await databaseFile();
      await _applyPendingRestore(file);
      return NativeDatabase.createInBackground(file);
    });
  }
}
