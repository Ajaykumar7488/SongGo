import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';

class AudioPlayerService {
  final AudioPlayer _player = AudioPlayer();
  SongModel? currentSong;
  List<SongModel> _playlist = [];
  int _currentIndex = -1;

  AudioPlayer get player => _player;
  final ValueNotifier<int> currentIndexNotifier = ValueNotifier(-1);
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<bool> get playingStream => _player.playingStream;
  final ValueNotifier<List<SongModel>> favoritesNotifier = ValueNotifier([]);

  bool get isPlaying => _player.playing;
  int get currentIndex => _currentIndex;
  List<SongModel> get playlist => _playlist;

  void toggleFavorite(SongModel song) {
    final currentFavorites = List<SongModel>.from(favoritesNotifier.value);
    final isFav = currentFavorites.any((s) => s.id == song.id);
    if (isFav) {
      currentFavorites.removeWhere((s) => s.id == song.id);
    } else {
      currentFavorites.add(song);
    }
    favoritesNotifier.value = currentFavorites;
  }

  bool isFavorite(SongModel song) {
    return favoritesNotifier.value.any((s) => s.id == song.id);
  }

  Future<void> playSong(SongModel song, List<SongModel> songs) async {
    if (_player.playing) await _player.stop();
    currentSong = song;
    _playlist = songs;
    _currentIndex = songs.indexOf(song);
    currentIndexNotifier.value = _currentIndex;
    await _player.setAudioSource(AudioSource.uri(Uri.parse(song.uri!)));
    await _player.play();
  }

  void playPause() => _player.playing ? _player.pause() : _player.play();
  void seek(Duration position) => _player.seek(position);

  Future<void> playNext() async {
    if (_playlist.isEmpty) return;
    _currentIndex = (_currentIndex + 1) % _playlist.length;
    currentSong = _playlist[_currentIndex];
    currentIndexNotifier.value = _currentIndex;
    await _player.setAudioSource(AudioSource.uri(Uri.parse(currentSong!.uri!)));
    _player.play();
  }

  Future<void> playPrevious() async {
    if (_playlist.isEmpty) return;
    _currentIndex = (_currentIndex - 1 + _playlist.length) % _playlist.length;
    currentSong = _playlist[_currentIndex];
    currentIndexNotifier.value = _currentIndex;
    await _player.setAudioSource(AudioSource.uri(Uri.parse(currentSong!.uri!)));
    _player.play();
  }

  void stop() => _player.stop();
  void dispose() {
    _player.dispose();
    currentIndexNotifier.dispose();
    favoritesNotifier.dispose();
  }
}
