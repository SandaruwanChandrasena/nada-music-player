import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musicplayer/features/library/domain/entities/song.dart';
import 'package:musicplayer/features/library/domain/repositories/song_repository.dart';
import 'package:musicplayer/features/library/presentation/bloc/library_bloc.dart';
import 'package:musicplayer/features/library/presentation/bloc/library_event.dart';
import 'package:musicplayer/features/library/presentation/bloc/library_state.dart';

// A fake song source. It gives an empty list, or it fails.
class FakeRepository implements SongRepository {
  FakeRepository({this.error});

  final Object? error;

  @override
  Future<List<Song>> getSongs() async {
    final problem = error;
    if (problem != null) throw problem;
    return [];
  }
}

void main() {
  Future<LibraryState> load(FakeRepository repository) async {
    final bloc = LibraryBloc(repository)..add(const LibraryLoadRequested());
    await pumpEventQueue();
    final state = bloc.state;
    await bloc.close();
    return state;
  }

  test('gives the songs', () async {
    expect(await load(FakeRepository()), const LibraryLoaded([]));
  });

  test('shows an error when reading fails', () async {
    final state = await load(FakeRepository(error: 'broken'));
    expect(state, const LibraryError('broken'));
  });

  test('shows the code and message of an Android error', () async {
    final error = PlatformException(code: 'DENIED', message: 'No permission');
    final state = await load(FakeRepository(error: error));
    expect(state, const LibraryError('DENIED: No permission'));
  });
}
