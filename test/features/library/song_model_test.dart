import 'package:flutter_test/flutter_test.dart';
import 'package:musicplayer/features/library/data/models/song_model.dart';

// Tests how one song from Kotlin is read.
void main() {
  test('reads all values', () {
    final song = SongModel.fromMap({
      'id': 7,
      'title': 'My song',
      'artist': 'Singer',
      'album': 'Best',
      'albumId': 3,
      'durationMs': 2000,
      'uri': 'content://songs/7',
      'folder': 'Music',
      'mimeType': 'audio/mpeg',
      'dateAdded': 100,
    });
    expect(song.id, 7);
    expect(song.title, 'My song');
    expect(song.artist, 'Singer');
    expect(song.album, 'Best');
    expect(song.albumId, 3);
    expect(song.duration, const Duration(seconds: 2));
    expect(song.uri, 'content://songs/7');
    expect(song.folder, 'Music');
    expect(song.mimeType, 'audio/mpeg');
    expect(song.dateAdded, 100);
  });

  test('missing values get safe defaults', () {
    final song = SongModel.fromMap({});
    expect(song.id, 0);
    expect(song.title, 'Unknown title');
    expect(song.artist, 'Unknown artist');
    expect(song.album, 'Unknown album');
    expect(song.durationMs, 0);
  });

  test('the Android word <unknown> is replaced', () {
    final song = SongModel.fromMap({'artist': '<unknown>', 'album': '<unknown>'});
    expect(song.artist, 'Unknown artist');
    expect(song.album, 'Unknown album');
  });

  test('a title with only spaces is unknown', () {
    expect(SongModel.fromMap({'title': '   '}).title, 'Unknown title');
  });
}
