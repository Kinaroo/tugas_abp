import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/notification_item.dart';
import '../data/services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  NotificationProvider(this._service);
  final NotificationService _service;

  List<NotificationItem> _items = const [];
  StreamSubscription? _sub;

  List<NotificationItem> get items => _items;
  int get unreadCount => _items.where((n) => !n.isRead).length;

  void watch(String uid) {
    _sub?.cancel();
    _sub = _service.stream(uid).listen((list) {
      _items = list;
      notifyListeners();
    });
  }

  Future<void> markRead(String id) => _service.markRead(id);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
