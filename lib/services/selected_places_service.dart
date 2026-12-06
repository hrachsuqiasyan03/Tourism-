import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/catalog.dart';
import '../models/place.dart';
import 'api_client.dart';
import 'app_feedback.dart';

class SelectedPlacesService {
  static final ValueNotifier<List<Place>> selectedPlacesNotifier =
      ValueNotifier<List<Place>>([]);

  static List<Place> get selectedPlaces =>
      List.unmodifiable(selectedPlacesNotifier.value);

  static bool isSelected(Place place) =>
      selectedPlacesNotifier.value.any((item) => item.id == place.id);

  static Future<void> load() async {
    final result = await ApiClient.instance.get('/selected-places') as List;
    selectedPlacesNotifier.value = result
        .map((item) => _mapPlace(item as Map<String, dynamic>))
        .toList();
  }

  static void togglePlace(Place place) {
    final list = List<Place>.of(selectedPlacesNotifier.value);
    final index = list.indexWhere((item) => item.id == place.id);
    if (index >= 0) {
      list.removeAt(index);
    } else {
      list.add(place);
    }
    setPlaces(list);
  }

  static void addPlace(Place place) {
    if (!isSelected(place)) {
      setPlaces([...selectedPlacesNotifier.value, place]);
    }
  }

  static void removePlace(Place place) {
    setPlaces(
      selectedPlacesNotifier.value
          .where((item) => item.id != place.id)
          .toList(),
    );
  }

  static void setPlaces(List<Place> places) {
    final previous = selectedPlacesNotifier.value;
    final updated = List<Place>.of(places);
    selectedPlacesNotifier.value = updated;
    unawaited(_persist(previous, updated));
  }

  static Future<void> _persist(List<Place> previous, List<Place> updated) async {
    try {
      await ApiClient.instance.put('/selected-places', {
        'placeIds': updated.map((place) => place.id).toList(),
      });
    } catch (error) {
      selectedPlacesNotifier.value = previous;
      AppFeedback.showError(error);
    }
  }

  static void clearSelected() => selectedPlacesNotifier.value = [];

  static Place _mapPlace(Map<String, dynamic> json) => places.firstWhere(
    (place) => place.id == json['id'],
    orElse: () => Place(
      id: json['id'] as int,
      name: json['name'] as String,
      type: json['type'] as String,
      description: json['description'] as String,
      imagePath: (json['imagePath'] ?? json['image_path']) as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      city: json['city'] as String? ?? '',
    ),
  );
}
