import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/library/data/datasources/media_store_datasource.dart';
import 'features/library/data/repositories/song_repository_impl.dart';
import 'features/library/domain/repositories/song_repository.dart';
import 'features/library/presentation/bloc/library_bloc.dart';
import 'features/permission/presentation/permission_gate.dart';
import 'features/player/data/nada_audio_handler.dart';
import 'features/shell/main_shell.dart';
import 'features/player/presentation/bloc/player_bloc.dart';
import 'features/settings/data/folder_filter_storage.dart';
import 'features/settings/presentation/bloc/folder_filter_bloc.dart';
import 'features/sleep_timer/presentation/bloc/sleep_timer_cubit.dart';

class NadaApp extends StatelessWidget {
  const NadaApp({super.key, required this.audioHandler});

  // Made in main.dart before the app starts.
  final NadaAudioHandler audioHandler;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<SongRepository>(
      create: (_) => SongRepositoryImpl(MediaStoreDatasource()),
      child: MultiBlocProvider(
        providers: [
          // The permission gate sends "load songs" after Allow.
          BlocProvider<LibraryBloc>(
            create: (context) => LibraryBloc(context.read<SongRepository>()),
          ),
          // Plays the music. Lives as long as the app.
          BlocProvider<PlayerBloc>(create: (_) => PlayerBloc(audioHandler)),
          // Sleep timer. When the time is up, it pauses the music.
          BlocProvider<SleepTimerCubit>(
            create: (context) => SleepTimerCubit(
              onFinished: () {
                final player = context.read<PlayerBloc>();
                // The toggle event pauses a playing song. Do nothing if paused.
                if (player.state.isPlaying) {
                  player.add(const PlayerPlayPauseToggled());
                }
              },
            ),
          ),
          // Remembers which music folders are ticked. Loads the saved choice at start.
          BlocProvider<FolderFilterBloc>(
            create: (_) => FolderFilterBloc(FolderFilterStorage())
              ..add(const FolderFilterStarted()),
          ),
        ],
        child: MaterialApp(
          title: 'Nada',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          home: const PermissionGate(child: MainShell()),
        ),
      ),
    );
  }
}