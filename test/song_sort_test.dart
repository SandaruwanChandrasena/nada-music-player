import 'package:flutter_test/flutter_test.dart';
import 'package:musicplayer/features/library/domain/entities/song.dart';
import 'package:musicplayer/features/library/presentation/bloc/song_sort_cubit.dart';

// A test song. Only the values used for sorting are different.
Song song(String title, {String artist = 'A', int ms = 1000, int added = 1}) {
  return Song(
    id: title.hashCode,
    title: title,
    artist: artist,
    album: 'Album',
    albumId: 1,
    durationMs: ms,
    uri: 'content://songs/$title',
    folder: 'Music',
    mimeType: 'audio/mpeg',
    dateAdded: added,
  );
}

// Sorts the songs and returns only the titles.
List<String> titles(SongSort sort, List<Song> songs) =>
    sort.apply(songs).map((s) => s.title).toList();

void main() {
  final songs = [
    song('banana', artist: 'Zed', ms: 3000, added: 1),
    song('Apple', artist: 'mia', ms: 1000, added: 3),
    song('cherry', artist: 'Ann', ms: 2000, added: 2),
  ];

  test('title: A to Z, ignoring upper case', () {
    expect(titles(const SongSort(), songs), ['Apple', 'banana', 'cherry']);
  });

  test('title reversed: Z to A', () {
    expect(titles(const SongSort(reversed: true), songs),
        ['cherry', 'banana', 'Apple']);
  });

  test('artist: A to Z', () {
    expect(titles(const SongSort(by: SongSortBy.artist), songs),
        ['cherry', 'Apple', 'banana']);
  });

  test('date added: newest first', () {
    expect(titles(const SongSort(by: SongSortBy.dateAdded), songs),
        ['Apple', 'cherry', 'banana']);
  });

  test('duration: longest first', () {
    expect(titles(const SongSort(by: SongSortBy.duration), songs),
        ['banana', 'cherry', 'Apple']);
  });

  test('same artist: ordered by title', () {
    final same = [song('b'), song('c'), song('a')];
    expect(titles(const SongSort(by: SongSortBy.artist), same), ['a', 'b', 'c']);
  });

  test('does not change the given list', () {
    final list = [song('b'), song('a')];
    const SongSort().apply(list);
    expect(list.map((s) => s.title), ['b', 'a']);
  });
}