import 'dart:async';
import 'dart:collection';
import 'dart:developer';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

/// Service to handle Text-to-Speech notifications for new orders and payments
/// with queue system to prevent overlapping announcements
class TtsNotificationService extends GetxService {
  late FlutterTts _flutterTts;
  final RxBool _isInitialized = false.obs;

  // Queue system to handle multiple announcements
  final Queue<_TtsAnnouncement> _announcementQueue = Queue<_TtsAnnouncement>();
  bool _isProcessing = false;

  // Track recent announcements to prevent duplicates
  final Set<String> _recentAnnouncements = {};

  static TtsNotificationService get to => Get.find<TtsNotificationService>();

  Future<TtsNotificationService> init() async {
    _flutterTts = FlutterTts();

    // Default settings (will be changed per announcement type)
    await _flutterTts.setLanguage("hi-IN"); // Hindi (India)
    await _flutterTts.setVolume(1.0); // Maximum volume

    _isInitialized.value = true;
    return this;
  }

  /// Add announcement to queue and process
  Future<void> _queueAnnouncement(_TtsAnnouncement announcement) async {
    if (!_isInitialized.value) {
      await init();
    }

    // Check for duplicate announcement
    if (_recentAnnouncements.contains(announcement.message)) {
      log('⚠️ Duplicate announcement blocked: ${announcement.message}');
      return;
    }

    // Add to recent announcements and auto-remove after 5 seconds
    _recentAnnouncements.add(announcement.message);
    Future.delayed(const Duration(seconds: 5), () {
      _recentAnnouncements.remove(announcement.message);
    });

    _announcementQueue.add(announcement);
    log('📢 Announcement queued. Queue size: ${_announcementQueue.length}');

    // Start processing if not already processing
    if (!_isProcessing) {
      _processQueue();
    }
  }

  /// Process announcements from queue one by one
  Future<void> _processQueue() async {
    if (_isProcessing || _announcementQueue.isEmpty) {
      return;
    }

    _isProcessing = true;
    final announcement = _announcementQueue.removeFirst();
    log('📢 Processing announcement: ${announcement.message}');

    try {
      // Set specific settings for this announcement
      await _flutterTts.setLanguage(announcement.language);
      await _flutterTts.setSpeechRate(announcement.speechRate);
      await _flutterTts.setPitch(announcement.pitch);
      await _flutterTts.setVolume(announcement.volume);

      // Speak the message (fire and forget)
      var result = await _flutterTts.speak(announcement.message);

      if (result == 1) {
        log('✅ Speech started successfully');
        // Wait for estimated completion time based on message length and speech rate
        // Average: ~3 seconds per announcement
        await Future.delayed(const Duration(seconds: 3));
      }
    } catch (e) {
      log('❌ TTS Error: $e');
    } finally {
      // Always reset processing flag
      _isProcessing = false;

      // Small delay before processing next
      await Future.delayed(const Duration(milliseconds: 300));

      // Process next announcement if any
      if (_announcementQueue.isNotEmpty) {
        log('📢 Processing next in queue...');
        _processQueue();
      } else {
        log('✅ Queue empty, all announcements completed');
      }
    }
  }

  /// Announce new order arrival
  /// tableNumber: Table number from which order came
  Future<void> announceNewOrder({String? tableNumber}) async {
    String message = tableNumber != null && tableNumber.isNotEmpty
        ? "टेबल $tableNumber से नया आर्डर आया है।"
        : "नया आर्डर आया है।";

    final announcement = _TtsAnnouncement(
      message: message,
      language: "hi-IN",
      speechRate: 0.85,
      pitch: 0.9,
      volume: 3.0,
    );

    await _queueAnnouncement(announcement);
  }

  /// Announce new payment arrival
  /// tableNumber: Table number from which payment came
  Future<void> announceNewPayment({String? tableNumber}) async {
    String message = tableNumber != null && tableNumber.isNotEmpty
        ? "टेबल $tableNumber का payment received हो गया है।"
        : "Payment received हो गया है।";

    final announcement = _TtsAnnouncement(
      message: message,
      language: "hi-IN",
      speechRate: 0.85,
      pitch: 0.9,
      volume: 3.0,
    );

    await _queueAnnouncement(announcement);
  }

  /// Stop any ongoing speech and clear queue
  Future<void> stop() async {
    if (_isInitialized.value) {
      await _flutterTts.stop();
      _announcementQueue.clear();
      _isProcessing = false;
    }
  }

  @override
  void onClose() {
    _flutterTts.stop();
    _announcementQueue.clear();
    super.onClose();
  }
}

/// Internal class to hold announcement details
class _TtsAnnouncement {
  final String message;
  final String language;
  final double speechRate;
  final double pitch;
  final double volume;

  _TtsAnnouncement({
    required this.message,
    required this.language,
    required this.speechRate,
    required this.pitch,
    required this.volume,
  });
}
