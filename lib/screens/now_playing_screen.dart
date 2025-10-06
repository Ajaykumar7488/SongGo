import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/audio_player_service.dart';
import '../services/favorites_service.dart';
import 'favorites_screen.dart';

class NowPlayingScreen extends StatefulWidget {
  final AudioPlayerService audioService;

  const NowPlayingScreen({super.key, required this.audioService});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  static final List<Gradient> bgGradients = [
    LinearGradient(colors: [Colors.blue, Colors.purple]),
    LinearGradient(colors: [Colors.red, Colors.orange]),
    LinearGradient(colors: [Colors.green, Colors.teal]),
    LinearGradient(colors: [Colors.pink, Colors.deepPurple]),
  ];

  List<Map<String, dynamic>> favorites = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favs = await FavoritesService.loadFavoritesRaw();
    setState(() => favorites = favs);
  }

  Future<void> _toggleFavorite(SongModel song) async {
    final isFav = favorites.any((s) => s["id"] == song.id);
    setState(() {
      if (isFav) {
        favorites.removeWhere((s) => s["id"] == song.id);
      } else {
        favorites.add({
          "id": song.id,
          "title": song.title,
          "artist": song.artist,
          "uri": song.uri,
        });
      }
    });
    await FavoritesService.saveFavorites(favorites
        .map((f) => SongModel({
      "id": f["id"],
      "title": f["title"],
      "artist": f["artist"],
      "uri": f["uri"],
    }))
        .toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Colors.blue, Colors.purple, Colors.red, Colors.orange],
          ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
          child: const Text(
            "Now Playing",
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.pinkAccent),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
          ),
        ],
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: widget.audioService.currentIndexNotifier,
        builder: (context, value, child) {
          final song = widget.audioService.currentSong;
          if (song == null) return const SizedBox();

          final bgGradient = bgGradients[value % bgGradients.length];
          bool isFavorite = favorites.any((s) => s["id"] == song.id);

          return Stack(
            children: [
              Positioned.fill(child: Container(decoration: BoxDecoration(gradient: bgGradient))),
              Positioned.fill(child: Container(color: Colors.black45)),
              Column(
                children: [
                  const SizedBox(height: 50),
                  Center(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black54, blurRadius: 20, offset: const Offset(0, 10)),
                        ],
                      ),
                      child: QueryArtworkWidget(
                        id: song.id,
                        type: ArtworkType.AUDIO,
                        artworkHeight: 280,
                        artworkWidth: 280,
                        nullArtworkWidget: Container(
                          width: 280,
                          height: 280,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.white24,
                          ),
                          child: const Icon(Icons.music_note, size: 120, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    song.artist ?? "Unknown Artist",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 20, color: Colors.white70),
                  ),
                  const Spacer(),
                  StreamBuilder<Duration>(
                    stream: widget.audioService.positionStream,
                    builder: (context, posSnapshot) {
                      final position = posSnapshot.data ?? Duration.zero;
                      final duration = widget.audioService.player.duration ?? const Duration(seconds: 1);
                      return Column(
                        children: [
                          Slider(
                            activeColor: Colors.white,
                            inactiveColor: Colors.white38,
                            value: position.inSeconds.toDouble().clamp(0, duration.inSeconds.toDouble()),
                            min: 0,
                            max: duration.inSeconds.toDouble(),
                            onChanged: (value) =>
                                widget.audioService.seek(Duration(seconds: value.toInt())),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 30),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_formatDuration(position),
                                    style: const TextStyle(color: Colors.white70)),
                                Text(_formatDuration(duration),
                                    style: const TextStyle(color: Colors.white70)),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        iconSize: 50,
                        color: Colors.white,
                        icon: const Icon(Icons.skip_previous),
                        onPressed: () async => await widget.audioService.playPrevious(),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(colors: [Colors.blue, Colors.purple]),
                          boxShadow: [
                            BoxShadow(color: Colors.black54, blurRadius: 15, offset: const Offset(0, 6))
                          ],
                        ),
                        child: StreamBuilder<bool>(
                          stream: widget.audioService.playingStream,
                          builder: (context, snapshot) {
                            final isPlaying = snapshot.data ?? false;
                            return IconButton(
                              iconSize: 70,
                              color: Colors.white,
                              icon: Icon(isPlaying
                                  ? Icons.pause_circle
                                  : Icons.play_circle),
                              onPressed: () => widget.audioService.playPause(),
                            );
                          },
                        ),
                      ),
                      IconButton(
                        iconSize: 50,
                        color: Colors.white,
                        icon: const Icon(Icons.skip_next),
                        onPressed: () async => await widget.audioService.playNext(),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        iconSize: 40,
                        color: isFavorite ? Colors.red : Colors.white70,
                        icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
                        onPressed: () => _toggleFavorite(song),
                      ),
                    ],
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
