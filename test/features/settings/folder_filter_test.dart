import 'package:flutter_test/flutter_test.dart';
import 'package:musicplayer/features/library/domain/entities/song.dart';
import 'package:musicplayer/features/settings/data/folder_filter_storage.dart';
import 'package:musicplayer/features/settings/presentation/bloc/folder_filter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

Song song(int id, String folder) {
  return Song(
    id: id,
    title: 'Song $id',
    artist: 'Artist',
    album: 'Album',
    albumId: 1,
    durationMs: 1000,
    uri: 'content://songs/$id',
    folder: folder,
    mimeType: 'audio/mpeg',
    dateAdded: 1,
  );
}

void main() {
  late FolderFilterBloc bloc;

  setUp(() {
    // A fake, empty phone storage.
    SharedPreferences.setMockInitialValues({});
    bloc = FolderFilterBloc(FolderFilterStorage());
  });
  tearDown(() => bloc.close());

  Future<void> send(FolderFilterEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  test('a new folder is ticked', () {
    expect(bloc.state.isTicked('Music'), isTrue);
  });

  test('tapping a folder unticks it, tapping again ticks it', () async {
    await send(const FolderToggled('Music'));
    expect(bloc.state.isTicked('Music'), isFalse);
    await send(const FolderToggled('Music'));
    expect(bloc.state.isTicked('Music'), isTrue);
  });

  test('songs from an unticked folder are removed', () async {
    await send(const FolderToggled('Calls'));
    final left = bloc.state.filter([song(1, 'Music'), song(2, 'Calls')]);
    expect(left.map((s) => s.id).toList(), [1]);
  });

  test('untick all, then tick all', () async {
    await send(const FolderAllUnticked({'A', 'B'}));
    expect(bloc.state.isTicked('A'), isFalse);
    expect(bloc.state.isTicked('B'), isFalse);
    await send(const FolderAllTicked({'A', 'B'}));
    expect(bloc.state.isTicked('A'), isTrue);
    expect(bloc.state.isTicked('B'), isTrue);
  });

  test('tick all changes only the folders given', () async {
    await send(const FolderAllUnticked({'A', 'B'}));
    await send(const FolderAllTicked({'A'}));
    expect(bloc.state.isTicked('B'), isFalse);
  });

  test('the ticks are saved and loaded again', () async {
    await send(const FolderToggled('Calls'));
    final again = FolderFilterBloc(FolderFilterStorage())
      ..add(const FolderFilterStarted());
    await pumpEventQueue();
    expect(again.state.isTicked('Calls'), isFalse);
    await again.close();
  });

  test('the folder sort is saved', () async {
    final storage = FolderFilterStorage();
    expect(await storage.loadSort(), isNull);
    await storage.saveSort('mostSongs');
    expect(await storage.loadSort(), 'mostSongs');
  });
}
