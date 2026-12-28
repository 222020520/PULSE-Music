import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.pulse.music.channel.audio',
    androidNotificationChannelName: 'PULSE music playback',
    androidNotificationChannelDescription: 'Controls for music playing on PULSE',
    androidNotificationOngoing: true,
  );
  runApp(const PulseApp());
}

class PulseApp extends StatelessWidget {
  const PulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF080B18);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PULSE',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFA78BFA),
          brightness: Brightness.dark,
          surface: const Color(0xFF11182B),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}
