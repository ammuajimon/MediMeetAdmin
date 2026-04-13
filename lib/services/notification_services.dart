// ════════════════════════════════════════════════════════════════════════════
// 📦  lib/services/notification_service.dart
// ════════════════════════════════════════════════════════════════════════════

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseFirestore _db  = FirebaseFirestore.instance;
  final FirebaseAuth     _auth = FirebaseAuth.instance;
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  // ── Android notification channel ─────────────────────────────────────────
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'medimeet_main',
    'MediMeet Notifications',
    description: 'Appointment and approval notifications',
    importance: Importance.high,
  );

  // ════════════════════════════════════════════════════════════════════════
  //  INITIALISE  (call once from main.dart)
  // ════════════════════════════════════════════════════════════════════════

  Future<void> init() async {
    // 1. Request FCM permission
    await _fcm.requestPermission(alert: true, badge: true, sound: true);

    // 2. Set up local notifications plugin — using named parameter 'settings'
    const androidInit  = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit      = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _localNotif.initialize(
      settings: initSettings,        // ← named parameter 'settings'
    );

    // 3. Create Android channel
    await _localNotif
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // 4. Handle foreground FCM messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // 5. Save token on first launch / token refresh
    _fcm.onTokenRefresh.listen(_saveToken);
    final token = await _fcm.getToken();
    if (token != null) await _saveToken(token);
  }

  // ════════════════════════════════════════════════════════════════════════
  //  TOKEN MANAGEMENT
  // ════════════════════════════════════════════════════════════════════════

  Future<void> saveTokenForCurrentUser({required String role}) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final token = await _fcm.getToken();
    if (token == null) return;

    // 'nurse' matches your actual Firestore collection name
    final collection = role == 'doctor' ? 'doctors' : 'nurse';
    await _db.collection(collection).doc(uid).set(
      {'fcmToken': token, 'tokenUpdatedAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
  }

  Future<void> _saveToken(String token) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _db.collection('user_tokens').doc(uid).set(
      {'fcmToken': token, 'updatedAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
  }

  // ════════════════════════════════════════════════════════════════════════
  //  FOREGROUND MESSAGE HANDLER
  // ════════════════════════════════════════════════════════════════════════

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // ← named parameters for show()
    await _localNotif.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: details,
    );
  }

  // ════════════════════════════════════════════════════════════════════════
  //  WRITE IN-APP NOTIFICATION  (Firestore)
  // ════════════════════════════════════════════════════════════════════════

  Future<void> createNotification({
    required String recipientUid,
    required String recipientRole,
    required String title,
    required String body,
    String type = 'general',
    Map<String, dynamic> extra = const {},
  }) async {
    await _db.collection('notifications').add({
      'recipientUid' : recipientUid,
      'recipientRole': recipientRole,
      'title'        : title,
      'body'         : body,
      'type'         : type,
      'isRead'       : false,
      'extra'        : extra,
      'createdAt'    : FieldValue.serverTimestamp(),
    });
  }

  // ════════════════════════════════════════════════════════════════════════
  //  MARK AS READ
  // ════════════════════════════════════════════════════════════════════════

  Future<void> markAllRead(String uid) async {
    final snap = await _db
        .collection('notifications')
        .where('recipientUid', isEqualTo: uid)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  // ════════════════════════════════════════════════════════════════════════
  //  STREAMS
  // ════════════════════════════════════════════════════════════════════════

  Stream<QuerySnapshot> unreadStream(String uid) => _db
      .collection('notifications')
      .where('recipientUid', isEqualTo: uid)
      .where('isRead', isEqualTo: false)
      .snapshots();

  Stream<QuerySnapshot> allNotificationsStream(String uid) => _db
      .collection('notifications')
      .where('recipientUid', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots();
}