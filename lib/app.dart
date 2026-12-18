import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/library/data/datasources/media_store_datasource.dart';
import 'features/library/data/repositories/song_repository_impl.dart';
import 'features/library/domain/entities/song.dart';
import 'features/library/domain/repositories/song_repository.dart';

class NadaApp extends StatelessWidget {
  const NadaApp({super.key});

  @override
  Widget build(BuildContext context) {
    // RepositoryProvider: makes ONE repository and shares it with all screens.
    // The type is SongRepository (the interface), not the Impl.
    return RepositoryProvider<SongRepository>(
      create: (_) => SongRepositoryImpl(MediaStoreDatasource()),
      child: MaterialApp(
        title: 'Nada',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: const _TestHome(),
      ),
    );
  }
}

// Temporary screen. Only to test the repository. Replaced later.
class _TestHome extends StatefulWidget {
  const _TestHome();

  @override
  State<_TestHome> createState() => _TestHomeState();
}

class _TestHomeState extends State<_TestHome> {
  late Future<List<Song>> _songs;

  @override
  void initState() {
    super.initState();
    _songs = context.read<SongRepository>().getSongs();
  }

  void _reload() {
    setState(() {
      _songs = context.read<SongRepository>().getSongs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: FutureBuilder<List<Song>>(
            future: _songs,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                final error = snapshot.error;
                final text = error is PlatformException
                    ? '${error.code}: ${error.message}'
                    : '$error';
                return _body('Error', [text]);
              }
              final songs = snapshot.data ?? [];
              final lines = songs
                  .take(5)
                  .map((s) => '${s.title} - ${s.artist}')
                  .toList();
              if (songs.isEmpty) {
                lines.add('No songs. Allow Music permission in phone settings.');
              }
              return _body('${songs.length} songs', lines);
            },
          ),
        ),
      ),
    );
  }

  Widget _body(String heading, List<String> lines) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nada - Part 1E',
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
        FilledButton(onPressed: _reload, child: const Text('Reload')),
      ],
    );
  }
}