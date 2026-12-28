import 'package:on_audio_query/on_audio_query.dart';
import '../models/song.dart';

class MusicLibrary {
  final OnAudioQuery _query = OnAudioQuery();

  Future<bool> requestPermission() async {
    return _query.checkAndRequest(retryRequest: true);
  }

  Future<List<LocalSong>> scan() async {
    final permitted = await requestPermission();
    if (!permitted) return [];
    final result = await _query.querySongs(
      sortType: SongSortType.TITLE,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );
    return result
        .where((song) => song.data.isNotEmpty)
        .map(LocalSong.new)
        .toList();
  }

  OnAudioQuery get query => _query;
}
