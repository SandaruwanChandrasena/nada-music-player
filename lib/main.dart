import 'package:audio_service/audio_service.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/player/data/nada_audio_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Start the audio handler before the app. It shows the notification.
  final audioHandler = await AudioService.init(
    builder: () => NadaAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.sandaruwan.musicplayer.channel.audio',
      androidNotificationChannelName: 'Nada playback',
      androidNotificationOngoing: true,
      // Small Nada icon (white clef) in res/drawable.
      androidNotificationIcon: 'drawable/ic_notification',
    ),
  );

  runApp(NadaApp(audioHandler: audioHandler));
}