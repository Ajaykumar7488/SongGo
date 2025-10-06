import 'dart:convert';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const String key = 'favorite_songs';

  static Future<void> saveFavorites(List<SongModel> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    final favData = favorites
        .map((song) => {
      "id": song.id,
      "title": song.title,
      "artist": song.artist,
      "uri": song.uri,
    })
        .toList();
    await prefs.setString(key, jsonEncode(favData));
  }

  static Future<List<Map<String, dynamic>>> loadFavoritesRaw() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(key);
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }

  static Future<bool> isFavorite(int songId) async {
    final data = await loadFavoritesRaw();
    return data.any((song) => song["id"] == songId);
  }
}
