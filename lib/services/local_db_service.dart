import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';

class LocalDatabaseService {
  static final LocalDatabaseService _singleton = LocalDatabaseService._();
  static LocalDatabaseService get instance => _singleton;
  LocalDatabaseService._();

  Database? _database;
  final _dbName = 'jarro_local.db';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    if (kIsWeb) {
      final factory = databaseFactoryWeb;
      return await factory.openDatabase(_dbName);
    } else {
      final appDocumentDir = await getApplicationDocumentsDirectory();
      final dbPath = join(appDocumentDir.path, _dbName);
      final factory = databaseFactoryIo;
      return await factory.openDatabase(dbPath);
    }
  }

  // Generic store for various modules
  final _inventoryStore = stringMapStoreFactory.store('inventory');
  final _analyticsStore = stringMapStoreFactory.store('analytics');

  // Inventory Methods
  Future<void> saveInventory(Map<String, dynamic> data) async {
    final db = await database;
    await _inventoryStore.record('dashboard_inventory').put(db, data);
  }

  Future<Map<String, dynamic>?> getInventory() async {
    final db = await database;
    return await _inventoryStore.record('dashboard_inventory').get(db);
  }

  // Analytics Methods
  Future<void> saveAnalyticsDashboard(Map<String, dynamic> data) async {
    final db = await database;
    await _analyticsStore.record('dashboard_analytics').put(db, data);
  }

  Future<Map<String, dynamic>?> getAnalyticsDashboard() async {
    final db = await database;
    return await _analyticsStore.record('dashboard_analytics').get(db);
  }

  // Clear all data
  Future<void> clearAll() async {
    final db = await database;
    await _inventoryStore.delete(db);
    await _analyticsStore.delete(db);
  }
}
