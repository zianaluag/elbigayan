import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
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

  // formats meters into readable distance
  String _formatDistance(double meters) {
    if (meters < 1000) {
      return "${meters.round()}m";
    } else {
      return "${(meters / 1000).toStringAsFixed(1)}km";
    }
  }

  void startWatching({
    required String currentUserId,
    required double lat,
    required double lng,
    required double radius,
    required List<String> dietaryTags,
    required bool notifyNewItems,
  }) {
    _subscription?.cancel();

    if (!notifyNewItems || dietaryTags.isEmpty) return;

    _seenIds.clear();
    _isFirstEmission = true;
    _watchStartTime = DateTime.now();

    _subscription = _foodItemApi
        .getLocalFoodItems(lat, lng, radius, 'For You', dietaryTags)
        .listen((docs) {
      if (_isFirstEmission) {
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

        if (item.userId == currentUserId) continue;

        // calculate distance, fall back if item has no coordinates
        String distanceText = "malapit sa'yo";
        if (item.latitude != null && item.longitude != null) {
          final distance = Geolocator.distanceBetween(
            lat,
            lng,
            item.latitude!,
            item.longitude!,
          );
          distanceText = _formatDistance(distance);
        }

        _notifService.showNewItem(
          "Nag-post ng ${item.title} si ${item.userName}!",
          "Nasa $distanceText lang mula sa'yo!",
        );
      }
    }, onError: (e) {
      print('[notif] stream error: $e');
    });
  }

  Future<void> setupNotifications() async {
    await _notifService.init();
    await _notifService.requestPermission(); 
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