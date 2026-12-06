import 'dart:async';

import 'api_client.dart';
import 'app_feedback.dart';

class SearchHistoryService {
  static final List<String> _history = [];
  static final Map<String, int> _ids = {};

  static List<String> get history => List.unmodifiable(_history);

  static Future<void> load() async {
    final result = await ApiClient.instance.get('/search-history') as List;
    _history
      ..clear()
      ..addAll(result.map((item) => (item as Map)['query'] as String));
    _ids
      ..clear()
      ..addEntries(
        result.map((item) {
          final row = item as Map;
          return MapEntry(
            (row['query'] as String).toLowerCase(),
            row['id'] as int,
          );
        }),
      );
  }

  static void addQuery(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final previous = List<String>.of(_history);
    _history
      ..removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase())
      ..insert(0, trimmed);
    if (_history.length > 20) _history.removeLast();
    if (ApiClient.instance.token == null) return;
    unawaited(_saveQuery(trimmed, previous));
  }

  static Future<void> _saveQuery(
    String query,
    List<String> previous,
  ) async {
    try {
      final result = await ApiClient.instance.post('/search-history', {
        'query': query,
      }) as Map<String, dynamic>;
      if (result['id'] is int) _ids[query.toLowerCase()] = result['id'] as int;
    } catch (error) {
      _history
        ..clear()
        ..addAll(previous);
      AppFeedback.showError(error);
    }
  }

  static void removeQuery(String query) {
    final normalized = query.trim().toLowerCase();
    final previous = List<String>.of(_history);
    _history.removeWhere((item) => item.toLowerCase() == normalized);
    final id = _ids.remove(normalized);
    if (id == null || ApiClient.instance.token == null) return;
    unawaited(_remove(normalized, id, previous));
  }

  static Future<void> _remove(
    String normalized,
    int id,
    List<String> previous,
  ) async {
    try {
      await ApiClient.instance.delete('/search-history/$id');
    } catch (error) {
      _history
        ..clear()
        ..addAll(previous);
      _ids[normalized] = id;
      AppFeedback.showError(error);
    }
  }

  static void clearHistory() {
    final previous = List<String>.of(_history);
    final previousIds = Map<String, int>.of(_ids);
    _history.clear();
    _ids.clear();
    if (ApiClient.instance.token == null) return;
    unawaited(_clearRemote(previous, previousIds));
  }

  static Future<void> _clearRemote(
    List<String> previous,
    Map<String, int> previousIds,
  ) async {
    try {
      await ApiClient.instance.delete('/search-history');
    } catch (error) {
      _history
        ..clear()
        ..addAll(previous);
      _ids
        ..clear()
        ..addAll(previousIds);
      AppFeedback.showError(error);
    }
  }

  static void resetLocal() {
    _history.clear();
    _ids.clear();
  }
}
