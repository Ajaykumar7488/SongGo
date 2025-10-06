import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../services/audio_player_service.dart';
import '../screens/now_playing_screen.dart';

class NowPlayingCard extends StatelessWidget {
  final AudioPlayerService playerService;

  const NowPlayingCard({super.key, required this.playerService});

  @override
  Widget build(BuildContext context) {
    final song = playerService.currentSong;
    if (song == null) return const SizedBox(); // nothing playing

    return GestureDetector(
      onTap: () {
        // Open full-screen Now Playing
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NowPlayingScreen(audioService: playerService),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Color(0xFF7F00FF), Color(0xFFE100FF)], // purple to pink
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: QueryArtworkWidget(
              id: song.id,
              type: ArtworkType.AUDIO,
              nullArtworkWidget: Container(
                color: Colors.white24,
                width: 50,
                height: 50,
                child: const Icon(Icons.music_note, color: Colors.white),
              ),
              artworkHeight: 50,
              artworkWidth: 50,
            ),
          ),
          title: Text(
            song.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            song.artist ?? "Unknown Artist",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          trailing: StreamBuilder<bool>(
            stream: playerService.playingStream,
            builder: (context, snapshot) {
              final isPlaying = snapshot.data ?? false;
              return IconButton(
                icon: Icon(
                  isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                  color: Colors.white,
                  size: 36,
                ),
                onPressed: () => playerService.playPause(), // ✅ fixed
              );
            },
          ),
        ),
      ),
    );
  }
}
