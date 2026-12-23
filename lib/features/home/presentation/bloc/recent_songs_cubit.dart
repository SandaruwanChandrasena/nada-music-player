import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../player/presentation/bloc/player_bloc.dart';
import '../../data/recent_songs_storage.dart';

// CUBIT = a small Bloc. It has no events, only functions.
// Its state is the list of song ids you played last, newest first.
class RecentSongsCubit extends Cubit<List<int>> {
  RecentSongsCubit(this._storage, Stream<PlayerState> player)
      : super(const []) {
    _loaded = _load();
    // Watch the player. When a song starts to play, remember it.
    _subscription = player.listen((state) {
      final song = state.currentSong;
      if (song != null && state.isPlaying) _add(song.id);
    });
  }

  // How many songs we remember.
  static const int _max = 10;

  final RecentSongsStorage _storage;
  late final Future<void> _loaded;
  late final StreamSubscription<PlayerState> _subscription;

  Future<void> _load() async {
    final ids = await _storage.load();
    emit(ids);
  }

  Future<void> _add(int id) async {
    // Wait for the saved list first, so we do not lose it.
    await _loaded;
    // Already the newest one: nothing to do.
    if (state.isNotEmpty && state.first == id) return;
    final ids = [id, ...state.where((other) => other != id)].take(_max).toList();
    emit(ids);
    await _storage.save(ids);
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}