// lib/models/song_model.dart

class SongModel {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String url;       // Local path
  final String imageUrl;
  final int duration;     // Duration in seconds
  bool isFavorite;

  SongModel({
    required this.id,
    required this.title,
    required this.artist,
    this.album = '',
    required this.url,
    this.imageUrl = '',
    this.duration = 0,
    this.isFavorite = false,
  });

  /// Convert SongModel to JSON (for local storage)
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'artist': artist,
    'album': album,
    'url': url,
    'imageUrl': imageUrl,
    'duration': duration,
    'isFavorite': isFavorite,
  };

  /// Create SongModel from JSON (for local storage)
  factory SongModel.fromJson(Map<String, dynamic> json) => SongModel(
    id: json['id'] as String,
    title: json['title'] as String,
    artist: json['artist'] as String,
    album: json['album'] as String? ?? '',
    url: json['url'] as String,
    imageUrl: json['imageUrl'] as String? ?? '',
    duration: json['duration'] as int? ?? 0,
    isFavorite: json['isFavorite'] as bool? ?? false,
  );
}
