import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import '../models/song.dart';

class AudioPlayerService {
  final AudioPlayer player = AudioPlayer();
  List<LocalSong> queue = [];

  Future<void> playAt(List<LocalSong> songs, int index) async {
    if (songs.isEmpty || index < 0 || index >= songs.length) return;

    queue = List.of(songs);
    final sources = queue.map((song) {
      return AudioSource.uri(
        Uri.file(song.path),
        tag: MediaItem(
          id: song.id.toString(),
          title: song.title,
          artist: song.artist,
          album: song.album,
        ),
      );
    }).toList();

    await player.setAudioSource(
      ConcatenatingAudioSource(children: sources),
      initialIndex: index,
      initialPosition: Duration.zero,
    );
    await player.play();
  }

  Future<void> toggle() async {
    if (player.playing) {
      await player.pause();
    } else if (player.audioSource != null) {
      await player.play();
    }
  }

  Future<void> next() async {
    if (player.hasNext) await player.seekToNext();
  }

  Future<void> previous() async {
    if (player.hasPrevious) {
      await player.seekToPrevious();
    } else if (player.audioSource != null) {
      await player.seek(Duration.zero);
    }
  }

  Future<void> dispose() => player.dispose();
}
