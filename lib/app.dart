import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/library/data/datasources/media_store_datasource.dart';
import 'features/library/data/repositories/song_repository_impl.dart';
import 'features/library/domain/repositories/song_repository.dart';
import 'features/library/presentation/bloc/library_bloc.dart';
import 'features/library/presentation/screens/song_list_screen.dart';
import 'features/permission/presentation/permission_gate.dart';
import 'features/player/presentation/bloc/player_bloc.dart';

class NadaApp extends StatelessWidget {
  const NadaApp({super.key});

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
          BlocProvider<PlayerBloc>(create: (_) => PlayerBloc()),
        ],
        child: MaterialApp(
          title: 'Nada',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          home: const PermissionGate(child: SongListScreen()),
        ),
      ),
    );
  }
}