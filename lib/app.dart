import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/library/data/datasources/media_store_datasource.dart';
import 'features/library/data/models/song_model.dart';

class NadaApp extends StatelessWidget {
  const NadaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nada',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      home: const _TestHome(),
    );
  }
}

// Temporary screen. Only to test the Kotlin bridge. Replaced later.
class _TestHome extends StatefulWidget {
  const _TestHome();

  @override
  State<_TestHome> createState() => _TestHomeState();
}

class _TestHomeState extends State<_TestHome> {
  final _datasource = MediaStoreDatasource();
  late Future<List<SongModel>> _songs = _datasource.getSongs();

  void _reload() {
    setState(() {
      _songs = _datasource.getSongs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: FutureBuilder<List<SongModel>>(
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
          'Nada - Part 1D',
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