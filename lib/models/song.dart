import 'package:on_audio_query/on_audio_query.dart';

class LocalSong {
  const LocalSong(this.model);
  final SongModel model;

  String get title =>
      model.title.trim().isEmpty ? 'Unknown title' : model.title;
  String get artist =>
      (model.artist == null || model.artist!.trim().isEmpty)
          ? 'Unknown artist'
          : model.artist!;
  String get album =>
      (model.album == null || model.album!.trim().isEmpty)
          ? 'Unknown album'
          : model.album!;
  String get path => model.data;
  int get id => model.id;
  Duration get duration => Duration(milliseconds: model.duration ?? 0);
}
