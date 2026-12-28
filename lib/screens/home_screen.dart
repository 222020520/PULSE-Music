import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../models/song.dart';
import '../services/audio_player_service.dart';
import '../services/music_library.dart';

const Color pulseBg = Color(0xFF080B18);
const Color pulsePanel = Color(0xFF11182B);
const Color pulsePurple = Color(0xFFA78BFA);
const Color pulseMuted = Color(0xFF9BA7C5);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MusicLibrary _library = MusicLibrary();
  final AudioPlayerService _audio = AudioPlayerService();
  final TextEditingController _search = TextEditingController();
  List<LocalSong> _songs = [];
  bool _loading = false;
  String _error = '';
  int _tab = 0;
  LocalSong? _current;
  bool _liked = false;

  @override
  void initState() {
    super.initState();
    _scan();
    _audio.player.playerStateStream.listen((_) {
      if (mounted) setState(() {});
    });
    _audio.player.currentIndexStream.listen((index) {
      if (!mounted) return;
      setState(() {
        if (index != null && index >= 0 && index < _audio.queue.length) {
          _current = _audio.queue[index];
        }
      });
    });
  }

  Future<void> _scan() async {
    setState(() { _loading = true; _error = ''; });
    try {
      final songs = await _library.scan();
      if (!mounted) return;
      setState(() {
        _songs = songs;
        _loading = false;
        if (songs.isEmpty) {
          _error = 'No indexed audio found. Add music to your device and scan again.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not scan music. Check media permission and try again.';
      });
    }
  }

  List<LocalSong> get _visibleSongs {
    final q = _search.text.toLowerCase().trim();
    if (q.isEmpty) return _songs;
    return _songs.where((s) =>
      s.title.toLowerCase().contains(q) ||
      s.artist.toLowerCase().contains(q) ||
      s.album.toLowerCase().contains(q)
    ).toList();
  }

  Future<void> _play(LocalSong song) async {
    final index = _songs.indexWhere((s) => s.id == song.id);
    if (index < 0) return;
    try {
      await _audio.playAt(_songs, index);
      setState(() { _current = song; });
    } catch (_) {
      if (mounted) _message('This audio file could not be played.');
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  String _time(Duration d) {
    final m = d.inMinutes;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _search.dispose();
    _audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homeContent(),
      _searchContent(),
      _libraryContent(),
      _playlistContent(),
      _settingsContent(),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: pages[_tab],
            )),
            if (_current != null) _miniPlayer(),
            _navigation(),
          ],
        ),
      ),
    );
  }

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
    child: Row(children: [
      Container(
        width: 44, height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF22D3EE)]),
          boxShadow: [BoxShadow(color: pulsePurple.withOpacity(.25), blurRadius: 20)],
        ),
        child: const Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 27),
      ),
      const SizedBox(width: 12),
      const Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PULSE', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: 2)),
          Text('YOUR MUSIC. YOUR WAY.', style: TextStyle(fontSize: 9, color: pulseMuted, letterSpacing: 1.4)),
        ],
      )),
      IconButton(
        tooltip: 'Scan music',
        onPressed: _scan,
        icon: const Icon(Icons.refresh_rounded, color: pulsePurple),
      ),
    ]),
  );

  Widget _homeContent() => ListView(
    key: const ValueKey('home'),
    padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
    children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF29204F), Color(0xFF132C45), Color(0xFF11182B)],
          ),
          border: Border.all(color: Colors.white.withOpacity(.08)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('YOUR PERSONAL MUSIC SPACE', style: TextStyle(color: Color(0xFFC4B5FD), fontSize: 10, letterSpacing: 1.3)),
          const SizedBox(height: 12),
          const Text('Feel the rhythm.', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text('Every beat, right here.', style: TextStyle(color: pulseMuted)),
          const SizedBox(height: 18),
          Row(children: [
            const Icon(Icons.offline_bolt_rounded, color: Color(0xFF67E8F9), size: 17),
            const SizedBox(width: 6),
            Text('${_songs.length} tracks found on this device', style: const TextStyle(color: Color(0xFFBAE6FD), fontSize: 12)),
          ]),
        ]),
      ),
      const SizedBox(height: 25),
      _sectionTitle('Your music', trailing: _loading ? 'SCANNING' : '${_songs.length} TRACKS'),
      if (_loading)
        const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator(color: pulsePurple)))
      else if (_songs.isEmpty)
        _emptyState()
      else
        ..._songs.take(30).map(_songTile),
    ],
  );

  Widget _searchContent() => ListView(
    key: const ValueKey('search'),
    padding: const EdgeInsets.all(18),
    children: [
      const Text('Find your sound', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      TextField(
        controller: _search,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Search songs, artists, albums...',
          prefixIcon: const Icon(Icons.search, color: pulsePurple),
          filled: true, fillColor: pulsePanel,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        ),
      ),
      const SizedBox(height: 18),
      ..._visibleSongs.map(_songTile),
    ],
  );

  Widget _libraryContent() => ListView(
    key: const ValueKey('library'),
    padding: const EdgeInsets.all(18),
    children: [
      const Text('Your library', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      const SizedBox(height: 15),
      _libraryCard(Icons.music_note_rounded, 'All songs', '${_songs.length} tracks', () => setState(() => _tab = 0)),
      _libraryCard(Icons.favorite_rounded, 'Liked songs', 'Your personal favourites', () => _message('Favourites persistence is coming in the next milestone.')),
      _libraryCard(Icons.album_rounded, 'Albums', 'Browse by album', () => _message('Album browsing is coming next.')),
      _libraryCard(Icons.person_rounded, 'Artists', 'Browse by artist', () => _message('Artist browsing is coming next.')),
    ],
  );

  Widget _playlistContent() => ListView(
    key: const ValueKey('playlists'),
    padding: const EdgeInsets.all(18),
    children: [
      const Text('Playlists', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      const Text('Build collections from music stored on your phone.', style: TextStyle(color: pulseMuted)),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: pulsePanel, borderRadius: BorderRadius.circular(20), border: Border.all(color: pulsePurple.withOpacity(.2))),
        child: const Column(children: [
          Icon(Icons.queue_music_rounded, color: pulsePurple, size: 42),
          SizedBox(height: 10),
          Text('Your next favourite mix starts here', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 5),
          Text('Playlist creation and saving are planned for the next build.', textAlign: TextAlign.center, style: TextStyle(color: pulseMuted, fontSize: 12)),
        ]),
      ),
    ],
  );

  Widget _settingsContent() => ListView(
    key: const ValueKey('settings'),
    padding: const EdgeInsets.all(18),
    children: [
      const Text('Settings', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      _libraryCard(Icons.folder_open_rounded, 'Music scanning', 'Scan indexed phone and SD-card audio', _scan),
      _libraryCard(Icons.equalizer_rounded, 'Equalizer', 'Coming in a future update', () => _message('Equalizer is planned.')),
      _libraryCard(Icons.notifications_active_outlined, 'Background playback', 'Notification and lock-screen controls', () => _message('Background controls are planned next.')),
      _libraryCard(Icons.info_outline_rounded, 'About PULSE', 'Offline-first Android music player · v0.1.0', () => _message('PULSE v0.1.0')),
    ],
  );

  Widget _emptyState() => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(color: pulsePanel, borderRadius: BorderRadius.circular(20)),
    child: Column(children: [
      const Icon(Icons.library_music_rounded, size: 42, color: pulsePurple),
      const SizedBox(height: 10),
      Text(_error.isEmpty ? 'Your library is waiting' : _error, textAlign: TextAlign.center, style: const TextStyle(color: pulseMuted)),
      const SizedBox(height: 14),
      FilledButton.icon(onPressed: _scan, icon: const Icon(Icons.refresh), label: const Text('Scan again')),
    ]),
  );

  Widget _songTile(LocalSong song) {
    final selected = _current?.id == song.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? const Color(0xFF242344) : pulsePanel,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _play(song),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: QueryArtworkWidget(
                  id: song.id, type: ArtworkType.AUDIO, artworkWidth: 48, artworkHeight: 48,
                  nullArtworkWidget: Container(
                    width: 48, height: 48,
                    color: const Color(0xFF28204D),
                    child: const Icon(Icons.music_note_rounded, color: pulsePurple),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: selected ? const Color(0xFFC4B5FD) : Colors.white)),
                const SizedBox(height: 3),
                Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: pulseMuted, fontSize: 12)),
              ])),
              Text(_time(song.duration), style: const TextStyle(color: pulseMuted, fontSize: 11)),
              const SizedBox(width: 7),
              Icon(selected && _audio.player.playing ? Icons.graphic_eq_rounded : Icons.play_circle_outline_rounded, color: pulsePurple),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _miniPlayer() => Container(
    margin: const EdgeInsets.fromLTRB(14, 4, 14, 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0xFF1B2038),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: pulsePurple.withOpacity(.28)),
    ),
    child: Row(children: [
      const Icon(Icons.equalizer_rounded, color: pulsePurple),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_current?.title ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(_current?.artist ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: pulseMuted, fontSize: 11)),
      ])),
      IconButton(onPressed: _audio.previous, icon: const Icon(Icons.skip_previous_rounded)),
      IconButton(
        onPressed: () => setState(() => _audio.toggle()),
        icon: Icon(_audio.player.playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: pulsePurple, size: 32),
      ),
      IconButton(onPressed: _audio.next, icon: const Icon(Icons.skip_next_rounded)),
    ]),
  );

  Widget _sectionTitle(String title, {String? trailing}) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: Row(children: [
      Expanded(child: Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold))),
      if (trailing != null) Text(trailing, style: const TextStyle(color: pulseMuted, fontSize: 10, letterSpacing: 1)),
    ]),
  );

  Widget _libraryCard(IconData icon, String title, String subtitle, VoidCallback action) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      onTap: action,
      tileColor: pulsePanel,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: Icon(icon, color: pulsePurple),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: const TextStyle(color: pulseMuted, fontSize: 12)),
      trailing: const Icon(Icons.chevron_right_rounded, color: pulseMuted),
    ),
  );

  Widget _navigation() {
    const items = [
      (Icons.home_rounded, 'Home'),
      (Icons.search_rounded, 'Search'),
      (Icons.library_music_rounded, 'Library'),
      (Icons.queue_music_rounded, 'Playlists'),
      (Icons.settings_rounded, 'Settings'),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(5, 8, 5, 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1222),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(.06))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (i) {
          final active = _tab == i;
          return InkWell(
            onTap: () => setState(() => _tab = i),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(items[i].$1, color: active ? pulsePurple : pulseMuted),
                const SizedBox(height: 3),
                Text(items[i].$2, style: TextStyle(fontSize: 9, color: active ? pulsePurple : pulseMuted)),
              ]),
            ),
          );
        }),
      ),
    );
  }
}
