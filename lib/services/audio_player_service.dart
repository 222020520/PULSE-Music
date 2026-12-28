import 'package:just_audio/just_audio.dart';
import '../models/song.dart';

class AudioPlayerService {
  final AudioPlayer player = AudioPlayer();
  List<LocalSong> queue = [];
  int currentIndex = -1;

  Future<void> playAt(List<LocalSong> songs, int index) async {
    if (songs.isEmpty || index < 0 || index >= songs.length) return;
    queue = List.of(songs);
    currentIndex = index;
    await player.setFilePath(queue[index].path);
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
    if (queue.isEmpty) return;
    currentIndex = (currentIndex + 1) % queue.length;
    await player.setFilePath(queue[currentIndex].path);
    await player.play();
  }

  Future<void> previous() async {
    if (queue.isEmpty) return;
    currentIndex = currentIndex <= 0 ? queue.length - 1 : currentIndex - 1;
    await player.setFilePath(queue[currentIndex].path);
    await player.play();
  }

  Future<void> dispose() => player.dispose();
}
