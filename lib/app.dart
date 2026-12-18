import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/library/data/datasources/media_store_datasource.dart';
import 'features/library/data/repositories/song_repository_impl.dart';
import 'features/library/domain/repositories/song_repository.dart';
import 'features/library/presentation/bloc/library_bloc.dart';
import 'features/library/presentation/bloc/library_event.dart';
import 'features/library/presentation/bloc/library_state.dart';
import 'features/permission/presentation/permission_gate.dart';

class NadaApp extends StatelessWidget {
  const NadaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<SongRepository>(
      create: (_) => SongRepositoryImpl(MediaStoreDatasource()),
      child: BlocProvider<LibraryBloc>(
        // Makes the Bloc. The permission gate sends "load songs" after Allow.
        create: (context) => LibraryBloc(context.read<SongRepository>()),
        child: MaterialApp(
          title: 'Nada',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          home: const PermissionGate(child: _TestHome()),
        ),
      ),
    );
  }
}

// Temporary screen. Only to test LibraryBloc. Replaced later.
class _TestHome extends StatelessWidget {
  const _TestHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          // BlocBuilder: draws again every time the Bloc sends a new state.
          child: BlocBuilder<LibraryBloc, LibraryState>(
            builder: (context, state) {
              if (state is LibraryLoaded) {
                final lines = state.songs
                    .take(5)
                    .map((s) => '${s.title} - ${s.artist}')
                    .toList();
                if (state.songs.isEmpty) {
                  lines.add('No songs. Allow Music permission in phone settings.');
                }
                return _body(context, '${state.songs.length} songs', lines);
              }
              if (state is LibraryError) {
                return _body(context, 'Error', [state.message]);
              }
              return const Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, String heading, List<String> lines) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nada - Part 1G',
          style: TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        Text(
          heading,
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 16),
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              line,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ),
        const Spacer(),
        FilledButton(
          onPressed: () =>
              context.read<LibraryBloc>().add(const LibraryLoadRequested()),
          child: const Text('Reload'),
        ),
      ],
    );
  }
}