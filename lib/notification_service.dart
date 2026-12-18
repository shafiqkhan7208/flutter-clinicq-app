import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_settings.dart';
import 'app_strings.dart';

/// Mareez ke token ko dekhta rehta hai.
/// Baari qareeb aaye ya doctor bulaye to phone par notification bhejta hai.
/// App background mein ho tab bhi kaam karta hai.
class ClinicQNotifications {
  ClinicQNotifications._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;
  static String? _watchingTokenId;
  static StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
      _tokenSubscription;
  static StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _queueSubscription;
  static String? _queueKey;

  static Future<void> initialize() async {
    if (_initialized) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
    _initialized = true;
  }

  /// Phone ka push address (FCM token) le kar save karta hai.
  /// Bhejne wala server baad mein isi address par notification bhejega.
  static Future<String> pushToken() async {
    try {
      await FirebaseMessaging.instance.requestPermission();
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) return '';
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('clinicq_fcm_token', token);
      return token;
    } catch (_) {
      return '';
    }
  }

  static Future<bool> requestPermission() async {
    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? true;
  }

  static Future<void> watchSavedToken() async {
    await initialize();
    final prefs = await SharedPreferences.getInstance();
    final tokenId = prefs.getString('clinicq_last_token_id');
    if (tokenId == null || tokenId.isEmpty) return;
    await watchToken(tokenId);
  }

  static Future<void> watchToken(String tokenId) async {
    await initialize();
    if (_watchingTokenId == tokenId && _tokenSubscription != null) return;
    _watchingTokenId = tokenId;
    await _tokenSubscription?.cancel();
    await _queueSubscription?.cancel();
    _queueSubscription = null;
    _queueKey = null;

    _tokenSubscription = FirebaseFirestore.instance
        .collection('tokens')
        .doc(tokenId)
        .snapshots()
        .listen((snapshot) {
      final data = snapshot.data();
      if (data == null) return;
      unawaited(_handleToken(tokenId, data));
    });
  }

  static Future<void> _handleToken(
    String tokenId,
    Map<String, dynamic> data,
  ) async {
    final status = (data['status'] ?? 'waiting').toString();
    final tokenNo = data['tokenNo'];
    final doctorName = (data['doctorName'] ?? '').toString();
    final room = (data['room'] ?? '').toString();
    final urdu = clinicQUrdu.value;

    if (status == 'called') {
      await _queueSubscription?.cancel();
      _queueSubscription = null;
      _queueKey = null;
      await _notifyOnce(
        tokenId: tokenId,
        kind: 'called',
        id: 1002,
        title: urdu ? 'آپ کی باری آ گئی ہے' : 'It is your turn now',
        body: urdu
            ? 'ٹوکن $tokenNo، $doctorName، کمرہ $room میں تشریف لے جائیں۔'
            : 'Token $tokenNo, please go to $doctorName, Room $room.',
      );
      return;
    }

    if (status != 'waiting') {
      await _queueSubscription?.cancel();
      _queueSubscription = null;
      _queueKey = null;
      return;
    }

    final doctorId = (data['doctorId'] ?? '').toString();
    final dateKey = (data['dateKey'] ?? '').toString();
    if (doctorId.isEmpty || dateKey.isEmpty) return;

    final key = '$doctorId|$dateKey';
    if (_queueKey == key && _queueSubscription != null) return;
    _queueKey = key;
    await _queueSubscription?.cancel();

    _queueSubscription = FirebaseFirestore.instance
        .collection('tokens')
        .where('doctorId', isEqualTo: doctorId)
        .where('dateKey', isEqualTo: dateKey)
        .where('status', isEqualTo: 'waiting')
        .snapshots()
        .listen((snapshot) {
      final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
          List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(
        snapshot.docs,
      );
      docs.sort((a, b) {
        final aEmergency = a.data()['isEmergency'] == true;
        final bEmergency = b.data()['isEmergency'] == true;
        if (aEmergency != bEmergency) return aEmergency ? -1 : 1;
        final aNo = (a.data()['tokenNo'] as num?)?.toInt() ?? 0;
        final bNo = (b.data()['tokenNo'] as num?)?.toInt() ?? 0;
        return aNo.compareTo(bNo);
      });

      var position = 0;
      for (int i = 0; i < docs.length; i++) {
        if (docs[i].id == tokenId) {
          position = i + 1;
          break;
        }
      }
      if (position == 0) return;
      if (position > clinicQAlertThreshold.value) return;

      final urduNow = clinicQUrdu.value;
      unawaited(
        _notifyOnce(
          tokenId: tokenId,
          kind: 'near',
          id: 1001,
          title: urduNow ? 'آپ کی باری قریب ہے' : 'Your turn is near',
          body: urduNow
              ? 'ٹوکن $tokenNo، آپ قطار میں نمبر $position پر ہیں۔ تیار رہیں۔'
              : 'Token $tokenNo, you are number $position in the queue. Please stay ready.',
        ),
      );
    });
  }

  static Future<void> _notifyOnce({
    required String tokenId,
    required String kind,
    required int id,
    required String title,
    required String body,
  }) async {
    if (!clinicQNotifications.value) return;
    final prefs = await SharedPreferences.getInstance();
    final flagKey = 'clinicq_notified_${kind}_$tokenId';
    if (prefs.getBool(flagKey) == true) return;
    await prefs.setBool(flagKey, true);
    await _show(id: id, title: title, body: body);
  }

  static Future<void> showTestNotification() async {
    final granted = await requestPermission();
    if (!granted) return;
    final s = AppStrings(clinicQUrdu.value);
    await _show(
      id: 1000,
      title: 'ClinicQ',
      body: s.testNotificationBody,
    );
  }

  static Future<void> _show({
    required int id,
    required String title,
    required String body,
  }) async {
    await initialize();
    const androidDetails = AndroidNotificationDetails(
      'clinicq_queue_alerts',
      'ClinicQ Queue Alerts',
      channelDescription: 'Alerts when your clinic turn is near or called.',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(id, title, body, details);
  }
}
