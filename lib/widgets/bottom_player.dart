import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../services/audio_player_service.dart';
import '../screens/now_playing_screen.dart';

class BottomPlayer extends StatelessWidget {
  final AudioPlayerService playerService;
  const BottomPlayer({super.key, required this.playerService});

  @override
  Widget build(BuildContext context) {
    final song = playerService.currentSong;
    if (song == null) return const SizedBox();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => NowPlayingScreen(audioService: playerService)),
        );
      },
      child: Container(
        color: Colors.black87,
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                QueryArtworkWidget(
                  id: song.id,
                  type: ArtworkType.AUDIO,
                  nullArtworkWidget: const Icon(Icons.music_note, size: 40),
                  artworkHeight: 40,
                  artworkWidth: 40,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ],
            ),
            StreamBuilder<Duration>(
              stream: playerService.positionStream,
              builder: (context, posSnapshot) {
                final position = posSnapshot.data ?? Duration.zero;
                final duration = playerService.player.duration ?? const Duration(seconds: 1);
                return Slider(
                  value: position.inSeconds.toDouble().clamp(0, duration.inSeconds.toDouble()),
                  max: duration.inSeconds.toDouble(),
                  onChanged: (value) => playerService.seek(Duration(seconds: value.toInt())),
                  activeColor: Colors.blue,
                  inactiveColor: Colors.white24,
                );
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(icon: const Icon(Icons.skip_previous, color: Colors.white), onPressed: () async => await playerService.playPrevious()),
                StreamBuilder<bool>(
                  stream: playerService.playingStream,
                  builder: (context, snapshot) {
                    final isPlaying = snapshot.data ?? false;
                    return IconButton(
                      icon: Icon(isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill, size: 36, color: Colors.blue),
                      onPressed: () => playerService.playPause(),
                    );
                  },
                ),
                IconButton(icon: const Icon(Icons.skip_next, color: Colors.white), onPressed: () async => await playerService.playNext()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
