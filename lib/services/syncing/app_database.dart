// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as path;
import 'package:sembast/sembast_io.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sembast_web/sembast_web.dart';

class AppDatabase {
  static final AppDatabase _singleton = AppDatabase._internal();
  static AppDatabase get instance => _singleton;

  Database? _database;

  AppDatabase._internal();

  Future<Database> get database async {
    _database ??= await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    if (kIsWeb) {
      // ✅ Use IndexedDB in browser
      return databaseFactoryWeb.openDatabase('jarro.db');
    } else {
      // ✅ Use file system on mobile/desktop
      final dir = await getApplicationDocumentsDirectory();
      final dbPath = path.join(dir.path, 'jarro.db');
      return databaseFactoryIo.openDatabase(dbPath);
    }
  }
}
