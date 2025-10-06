import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../services/audio_player_service.dart';
import 'now_playing_screen.dart';

class SearchScreen extends StatefulWidget {
  final AudioPlayerService audioService;
  const SearchScreen({super.key, required this.audioService});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final OnAudioQuery _audioQuery = OnAudioQuery();
  List<SongModel> allSongs = [];
  List<SongModel> filteredSongs = [];

  @override
  void initState() {
    super.initState();
    loadSongs();
  }

  void loadSongs() async {
    List<SongModel> songs = await _audioQuery.querySongs();
    setState(() {
      allSongs = songs;
      filteredSongs = songs;
    });
  }

  void searchSongs(String query) {
    final results = allSongs.where((song) {
      final title = song.title.toLowerCase();
      final artist = (song.artist ?? "").toLowerCase();
      return title.contains(query.toLowerCase()) ||
          artist.contains(query.toLowerCase());
    }).toList();

    setState(() => filteredSongs = results);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Search")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: searchSongs,
              decoration: InputDecoration(
                hintText: "Search songs...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredSongs.length,
              itemBuilder: (context, index) {
                final song = filteredSongs[index];
                return ListTile(
                  leading: QueryArtworkWidget(
                    id: song.id,
                    type: ArtworkType.AUDIO,
                    nullArtworkWidget: const Icon(Icons.music_note),
                  ),
                  title: Text(song.title,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(song.artist ?? "Unknown Artist"),
                  onTap: () async {
                    await widget.audioService.playSong(song, filteredSongs);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            NowPlayingScreen(audioService: widget.audioService),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
