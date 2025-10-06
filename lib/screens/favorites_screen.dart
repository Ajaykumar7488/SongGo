import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../services/favorites_service.dart';
import '../services/audio_player_service.dart';
import 'now_playing_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Map<String, dynamic>> favoriteSongs = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favs = await FavoritesService.loadFavoritesRaw();
    setState(() => favoriteSongs = favs);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Favorites")),
      body: favoriteSongs.isEmpty
          ? const Center(child: Text("No favorites yet ❤️", style: TextStyle(fontSize: 18)))
          : ListView.builder(
        itemCount: favoriteSongs.length,
        itemBuilder: (context, index) {
          final song = favoriteSongs[index];
          return ListTile(
            leading: const Icon(Icons.favorite, color: Colors.red),
            title: Text(song["title"] ?? "Unknown Song"),
            subtitle: Text(song["artist"] ?? "Unknown Artist"),
            onTap: () {
              final service = AudioPlayerService();
              final model = SongModel(song);
              service.playSong(model, [model]);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NowPlayingScreen(audioService: service),
                ),
              );
            },
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.grey),
              onPressed: () async {
                setState(() => favoriteSongs.removeAt(index));
                await FavoritesService.saveFavorites(favoriteSongs
                    .map((s) => SongModel({
                  "id": s["id"],
                  "title": s["title"],
                  "artist": s["artist"],
                  "uri": s["uri"],
                }))
                    .toList());
              },
            ),
          );
        },
      ),
    );
  }
}
