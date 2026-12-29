import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/library/data/datasources/media_store_datasource.dart';
import 'features/library/data/repositories/song_repository_impl.dart';
import 'features/library/domain/repositories/song_repository.dart';
import 'features/home/data/recent_songs_storage.dart';
import 'features/home/presentation/bloc/recent_songs_cubit.dart';
import 'features/library/presentation/bloc/library_bloc.dart';
import 'features/library/presentation/bloc/song_sort_cubit.dart';
import 'features/permission/presentation/permission_gate.dart';
import 'features/player/data/nada_audio_handler.dart';
import 'features/shell/main_shell.dart';
import 'features/player/presentation/bloc/player_bloc.dart';
import 'features/settings/data/folder_filter_storage.dart';
import 'features/settings/presentation/bloc/animation_cubit.dart';
import 'features/settings/presentation/bloc/folder_filter_bloc.dart';
import 'features/settings/presentation/bloc/vibration_cubit.dart';
import 'features/sleep_timer/presentation/bloc/sleep_timer_cubit.dart';

// How every list scrolls: it bounces at the top and at the bottom.
class _BounceScrollBehavior extends MaterialScrollBehavior {
  const _BounceScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    // AlwaysScrollable: a short list bounces too.
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }

  // No Android stretch effect. The bounce replaces it.
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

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
          // Vibration on or off. Loads the saved choice.
          BlocProvider<VibrationCubit>(create: (_) => VibrationCubit()),
          // Animations on or off. Loads the saved choice.
          BlocProvider<AnimationCubit>(create: (_) => AnimationCubit()),
          // How song lists are sorted. Loads the saved choice.
          BlocProvider<SongSortCubit>(create: (_) => SongSortCubit()),
          // Plays the music. Lives as long as the app.
          BlocProvider<PlayerBloc>(create: (_) => PlayerBloc(audioHandler)),
          // Remembers the songs you played last. Starts with the app.
          BlocProvider<RecentSongsCubit>(
            lazy: false,
            create: (context) => RecentSongsCubit(
              RecentSongsStorage(),
              context.read<PlayerBloc>().stream,
            ),
          ),
          // Sleep timer. When the time comes, it pauses the audio player.
          // Every change is also shown in the notification.
          BlocProvider<SleepTimerCubit>(
            lazy: false,
            create: (_) {
              final timer = SleepTimerCubit(onFinished: audioHandler.pause);
              // Closing the notification turns the timer off too.
              audioHandler.onClose = timer.cancel;
              // The "+15" button in the notification.
              audioHandler.onAddTime = () {
                final endsAt = timer.state.endsAt;
                if (endsAt == null) return;
                timer.startAt(endsAt.add(const Duration(minutes: 15)));
              };
              timer.stream.listen(
                (state) => audioHandler.showStopTime(state.endsAt),
              );
              return timer;
            },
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
          scrollBehavior: const _BounceScrollBehavior(),
          // Tells every screen if animations are off. TapBounce and
          // ScrollPop read this.
          builder: (context, child) {
            final animationsOn = context.watch<AnimationCubit>().state;
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                disableAnimations: media.disableAnimations || !animationsOn,
              ),
              child: child!,
            );
          },
          home: const PermissionGate(child: MainShell()),
        ),
      ),
    );
  }
}