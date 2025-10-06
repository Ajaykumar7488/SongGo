import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../services/audio_player_service.dart';
import '../screens/now_playing_screen.dart';

class SongTile extends StatelessWidget {
  final SongModel song;
  final List<SongModel> playlist;
  final AudioPlayerService audioService;

  const SongTile({
    super.key,
    required this.song,
    required this.playlist,
    required this.audioService,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: QueryArtworkWidget(
        id: song.id,
        type: ArtworkType.AUDIO,
        nullArtworkWidget: const Icon(Icons.music_note),
      ),
      title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(song.artist ?? "Unknown Artist", maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () async {
        await audioService.playSong(song, playlist);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => NowPlayingScreen(audioService: audioService)),
        );
      },
    );
  }
}
