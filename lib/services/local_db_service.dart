import 'dart:async';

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
  final _syncQueueStore = stringMapStoreFactory.store('sync_queue');

  // Sync Queue Methods
  Future<void> addToSyncQueue(String module) async {
    final db = await database;
    await _syncQueueStore.record(module).put(db, {
      'module': module,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Future<void> removeFromSyncQueue(String module) async {
    final db = await database;
    await _syncQueueStore.record(module).delete(db);
  }

  Future<List<String>> getSyncQueue() async {
    final db = await database;
    final snapshots = await _syncQueueStore.find(db);
    return snapshots.map((s) => s.key).toList();
  }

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

  Future<void> saveMenuPerformance(Map<String, dynamic> data) async {
    final db = await database;
    await _analyticsStore.record('menu_performance').put(db, data);
  }

  Future<Map<String, dynamic>?> getMenuPerformance() async {
    final db = await database;
    return await _analyticsStore.record('menu_performance').get(db);
  }

  Future<void> saveRevenueAnalytics(Map<String, dynamic> data) async {
    final db = await database;
    await _analyticsStore.record('revenue_analytics').put(db, data);
  }

  Future<Map<String, dynamic>?> getRevenueAnalytics() async {
    final db = await database;
    return await _analyticsStore.record('revenue_analytics').get(db);
  }

  Future<void> saveOrderAnalytics(Map<String, dynamic> data) async {
    final db = await database;
    await _analyticsStore.record('order_analytics').put(db, data);
  }

  Future<Map<String, dynamic>?> getOrderAnalytics() async {
    final db = await database;
    return await _analyticsStore.record('order_analytics').get(db);
  }

  Future<void> savePaymentStats(Map<String, dynamic> data) async {
    final db = await database;
    await _analyticsStore.record('payment_stats').put(db, data);
  }

  Future<Map<String, dynamic>?> getPaymentStats() async {
    final db = await database;
    return await _analyticsStore.record('payment_stats').get(db);
  }

  Future<void> saveHourlyTrends(Map<String, dynamic> data) async {
    final db = await database;
    await _analyticsStore.record('hourly_trends').put(db, data);
  }

  Future<Map<String, dynamic>?> getHourlyTrends() async {
    final db = await database;
    return await _analyticsStore.record('hourly_trends').get(db);
  }

  // POS Methods
  Future<void> saveTables(Map<String, dynamic> data) async {
    final db = await database;
    await _inventoryStore.record('tables_list').put(db, data);
  }

  Future<Map<String, dynamic>?> getTables() async {
    final db = await database;
    return await _inventoryStore.record('tables_list').get(db);
  }

  Future<void> saveCategories(Map<String, dynamic> data) async {
    final db = await database;
    await _inventoryStore.record('categories_list').put(db, data);
  }

  Future<Map<String, dynamic>?> getCategories() async {
    final db = await database;
    return await _inventoryStore.record('categories_list').get(db);
  }

  Future<void> saveMenu(Map<String, dynamic> data, {String? categoryId}) async {
    final db = await database;
    final key = categoryId != null ? 'menu_list_$categoryId' : 'menu_list_all';
    await _inventoryStore.record(key).put(db, data);
  }

  Future<Map<String, dynamic>?> getMenu({String? categoryId}) async {
    final db = await database;
    final key = categoryId != null ? 'menu_list_$categoryId' : 'menu_list_all';
    return await _inventoryStore.record(key).get(db);
  }

  // User Side Methods
  Future<void> saveUserMenu(Map<String, dynamic> data, String restaurantId,
      {String? categoryId}) async {
    final db = await database;
    final key = categoryId != null
        ? 'user_menu_${restaurantId}_$categoryId'
        : 'user_menu_$restaurantId';
    await _inventoryStore.record(key).put(db, data);
  }

  Future<Map<String, dynamic>?> getUserMenu(String restaurantId,
      {String? categoryId}) async {
    final db = await database;
    final key = categoryId != null
        ? 'user_menu_${restaurantId}_$categoryId'
        : 'user_menu_$restaurantId';
    return await _inventoryStore.record(key).get(db);
  }

  Future<void> saveQrInfo(Map<String, dynamic> data, String prmData) async {
    final db = await database;
    await _inventoryStore.record('qr_info_$prmData').put(db, data);
  }

  Future<Map<String, dynamic>?> getQrInfo(String prmData) async {
    final db = await database;
    return await _inventoryStore.record('qr_info_$prmData').get(db);
  }

  Future<void> saveOrderHistory(Map<String, dynamic> data, String restaurantId) async {
    final db = await database;
    await _inventoryStore.record('order_history_$restaurantId').put(db, data);
  }

  Future<Map<String, dynamic>?> getOrderHistory(String restaurantId) async {
    final db = await database;
    return await _inventoryStore.record('order_history_$restaurantId').get(db);
  }

  Future<void> saveFullMenu(Map<String, dynamic> data, String restaurantId) async {
    final db = await database;
    await _inventoryStore.record('full_menu_$restaurantId').put(db, data);
  }

  Future<Map<String, dynamic>?> getFullMenu(String restaurantId) async {
    final db = await database;
    return await _inventoryStore.record('full_menu_$restaurantId').get(db);
  }

  Future<void> savePaymentSettings(Map<String, dynamic> data) async {
    final db = await database;
    await _inventoryStore.record('payment_settings').put(db, data);
  }

  Future<Map<String, dynamic>?> getPaymentSettings() async {
    final db = await database;
    return await _inventoryStore.record('payment_settings').get(db);
  }

  // Order Methods
  Future<void> saveOrders(Map<String, dynamic> data, {String? status}) async {
    final db = await database;
    final key = status != null ? 'orders_list_$status' : 'orders_list_all';
    await _inventoryStore.record(key).put(db, data);
  }

  Future<Map<String, dynamic>?> getOrders({String? status}) async {
    final db = await database;
    final key = status != null ? 'orders_list_$status' : 'orders_list_all';
    return await _inventoryStore.record(key).get(db);
  }

  // Banner Methods
  Future<void> saveBanners(Map<String, dynamic> data) async {
    final db = await database;
    await _inventoryStore.record('banners').put(db, data);
  }

  Future<Map<String, dynamic>?> getBanners() async {
    final db = await database;
    return await _inventoryStore.record('banners').get(db);
  }

  Future<void> saveOrderCounts(Map<String, dynamic> data) async {
    final db = await database;
    await _inventoryStore.record('order_counts').put(db, data);
  }

  Future<Map<String, dynamic>?> getOrderCounts() async {
    final db = await database;
    return await _inventoryStore.record('order_counts').get(db);
  }

  // Payment Methods
  Future<void> savePaymentSubmissions(Map<String, dynamic> data,
      {String? status}) async {
    final db = await database;
    final key = status != null
        ? 'payment_submissions_$status'
        : 'payment_submissions_all';
    await _inventoryStore.record(key).put(db, data);
  }

  Future<Map<String, dynamic>?> getPaymentSubmissions({String? status}) async {
    final db = await database;
    final key = status != null
        ? 'payment_submissions_$status'
        : 'payment_submissions_all';
    return await _inventoryStore.record(key).get(db);
  }

  // Subscription Methods
  Future<void> saveSubscriptionPlans(Map<String, dynamic> data) async {
    final db = await database;
    await _inventoryStore.record('subscription_plans').put(db, data);
  }

  Future<Map<String, dynamic>?> getSubscriptionPlans() async {
    final db = await database;
    return await _inventoryStore.record('subscription_plans').get(db);
  }

  // Settings Methods
  Future<void> saveSettingsGeneral(Map<String, dynamic> data) async {
    final db = await database;
    await _inventoryStore.record('settings_general').put(db, data);
  }

  Future<Map<String, dynamic>?> getSettingsGeneral() async {
    final db = await database;
    return await _inventoryStore.record('settings_general').get(db);
  }

  // Feedback Methods
  Future<void> saveFeedback(Map<String, dynamic> data) async {
    final db = await database;
    await _inventoryStore.record('feedback_list').put(db, data);
  }

  Future<Map<String, dynamic>?> getFeedback() async {
    final db = await database;
    return await _inventoryStore.record('feedback_list').get(db);
  }

  // Auth/Profile Methods
  Future<void> saveUserProfile(Map<String, dynamic> data) async {
    final db = await database;
    await _inventoryStore.record('user_profile').put(db, data);
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    final db = await database;
    return await _inventoryStore.record('user_profile').get(db);
  }

  // Notification Methods
  Future<void> saveNotifications(Map<String, dynamic> data, String mobile) async {
    final db = await database;
    await _inventoryStore.record('notifications_$mobile').put(db, data);
  }

  Future<Map<String, dynamic>?> getNotifications(String mobile) async {
    final db = await database;
    return await _inventoryStore.record('notifications_$mobile').get(db);
  }

  Future<void> saveNotificationCount(Map<String, dynamic> data, String mobile) async {
    final db = await database;
    await _inventoryStore.record('notification_count_$mobile').put(db, data);
  }

  Future<Map<String, dynamic>?> getNotificationCount(String mobile) async {
    final db = await database;
    return await _inventoryStore.record('notification_count_$mobile').get(db);
  }

  // Invoice Methods
  Future<void> saveUserInvoices(Map<String, dynamic> data, String mobile) async {
    final db = await database;
    await _inventoryStore.record('user_invoices_$mobile').put(db, data);
  }

  Future<Map<String, dynamic>?> getUserInvoices(String mobile) async {
    final db = await database;
    return await _inventoryStore.record('user_invoices_$mobile').get(db);
  }

  Future<void> saveInvoiceDetails(Map<String, dynamic> data, String invoiceId) async {
    final db = await database;
    await _inventoryStore.record('user_invoice_details_$invoiceId').put(db, data);
  }

  Future<Map<String, dynamic>?> getInvoiceDetails(String invoiceId) async {
    final db = await database;
    return await _inventoryStore.record('user_invoice_details_$invoiceId').get(db);
  }

  // Clear all data
  Future<void> clearAll() async {
    final db = await database;
    await _inventoryStore.delete(db);
    await _analyticsStore.delete(db);
  }
}
