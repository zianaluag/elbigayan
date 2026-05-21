import 'dart:async';
import 'package:flutter/material.dart';
import '../api/firebase_food_item_api.dart';
import '../api/notification_api.dart';
import '../models/food_item_model.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationService _notifService;
  final FirebaseFoodItemApi _foodItemApi = FirebaseFoodItemApi();

  StreamSubscription? _subscription;
  final Set<String> _seenIds = {};
  bool _isFirstEmission = true;
  DateTime _watchStartTime = DateTime.now();

  NotificationProvider(this._notifService);

  void startWatching({
    required String currentUserId,
    required double lat,
    required double lng,
    required double radius,
    required List<String> dietaryTags,
    required bool notifyNewItems,
  }) {
    // cancel any existing subscription before starting fresh
    _subscription?.cancel();

    if (!notifyNewItems || dietaryTags.isEmpty) return;

    _seenIds.clear();
    _isFirstEmission = true;
    _watchStartTime = DateTime.now();

    _subscription = _foodItemApi
        .getLocalFoodItems(lat, lng, radius, 'For You', dietaryTags)
        .listen((docs) {
      if (_isFirstEmission) {
        // record everything already on screen as seen, don't notify
        for (var doc in docs) {
          _seenIds.add(doc.id);
        }
        _isFirstEmission = false;
        return;
      }

      for (var doc in docs) {
        if (_seenIds.contains(doc.id)) continue;
        _seenIds.add(doc.id);

        final data = doc.data() as Map<String, dynamic>;
        final item = FoodItem.fromJson(data);

        // skip own posts
        if (item.userId == currentUserId) continue;

        // skip items that existed before we started watching
        if (item.createdAt != null &&
            item.createdAt!.isBefore(_watchStartTime)) continue;

        _notifService.showNewItem(
          item.title,
          "${item.userName} posted ${item.title} nearby",
        );
      }
    });
  }

  void stopWatching() {
    _subscription?.cancel();
    _subscription = null;
    _seenIds.clear();
    _isFirstEmission = true;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}