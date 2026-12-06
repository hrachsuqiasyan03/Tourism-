import 'dart:async';

import '../data/catalog.dart';
import '../models/place.dart';
import 'api_client.dart';
import 'app_feedback.dart';

class FavoritesService {
  static final List<Place> _favorites = [];
  static List<Place> get favorites => List.unmodifiable(_favorites);

  static bool isFavorite(Place place) =>
      _favorites.any((item) => item.id == place.id);

  static Future<void> load() async {
    final result = await ApiClient.instance.get('/favorites') as List;
    _favorites
      ..clear()
      ..addAll(result.map((item) => _mapPlace(item as Map<String, dynamic>)));
  }

  static void toggleFavorite(Place place) {
    final wasFavorite = isFavorite(place);
    if (wasFavorite) {
      _favorites.removeWhere((item) => item.id == place.id);
    } else {
      _favorites.add(place);
    }
    unawaited(_persist(place, wasFavorite));
  }

  static Future<void> _persist(Place place, bool wasFavorite) async {
    try {
      if (wasFavorite) {
        await ApiClient.instance.delete('/favorites/${place.id}');
      } else {
        await ApiClient.instance.post('/favorites', {'placeId': place.id});
      }
    } catch (error) {
      if (wasFavorite) {
        _favorites.add(place);
      } else {
        _favorites.removeWhere((item) => item.id == place.id);
      }
      AppFeedback.showError(error);
    }
  }

  static void clear() => _favorites.clear();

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
