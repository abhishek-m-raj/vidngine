import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/media_item.dart';

class StorageService {
  static const String _keyMediaHistory = 'vidngine_example_media_history';

  Future<List<MediaItem>> loadMediaHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_keyMediaHistory);
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      final List<dynamic> list = jsonDecode(jsonString) as List<dynamic>;
      return list
          .map((item) => MediaItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveMediaHistory(List<MediaItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> jsonList =
        items.map((item) => item.toJson()).toList();
    await prefs.setString(_keyMediaHistory, jsonEncode(jsonList));
  }

  Future<void> addMediaItem(MediaItem item) async {
    final items = await loadMediaHistory();
    // Remove if duplicate source exists
    items.removeWhere((element) => element.source == item.source);
    items.insert(0, item);
    await saveMediaHistory(items);
  }

  Future<void> updateMediaItem(MediaItem item) async {
    final items = await loadMediaHistory();
    final index = items.indexWhere((element) => element.id == item.id);
    if (index != -1) {
      items[index] = item;
      await saveMediaHistory(items);
    }
  }

  Future<void> removeMediaItem(String id) async {
    final items = await loadMediaHistory();
    items.removeWhere((item) => item.id == id);
    await saveMediaHistory(items);
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyMediaHistory);
  }
}
