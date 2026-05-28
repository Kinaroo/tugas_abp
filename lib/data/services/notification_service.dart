import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../models/notification_item.dart';

class NotificationService {
  NotificationService({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;

  Future<void> init(String uid) async {
    await _messaging.requestPermission();
    final token = await _messaging.getToken();
    if (token != null) {
      await _firestore.collection('fcm_tokens').doc(uid).set({
        'token': token,
        'platform': 'android',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    _messaging.onTokenRefresh.listen((newToken) {
      _firestore.collection('fcm_tokens').doc(uid).set({
        'token': newToken,
        'platform': 'android',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Stream<List<NotificationItem>> stream(String recipientId) {
    return _firestore
        .collection('notifications')
        .where('recipientId', isEqualTo: recipientId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((s) => s.docs.map((d) {
              final raw = Map<String, dynamic>.from(d.data());
              final created = raw['createdAt'];
              final read = raw['readAt'];
              return NotificationItem.fromMap(d.id, {
                ...raw,
                'createdAt': created is Timestamp ? created.toDate() : DateTime.now(),
                'readAt': read is Timestamp ? read.toDate() : null,
              });
            }).toList());
  }

  Future<void> markRead(String notificationId) {
    return _firestore
        .collection('notifications')
        .doc(notificationId)
        .update({'readAt': FieldValue.serverTimestamp()});
  }
}
