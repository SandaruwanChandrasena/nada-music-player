import 'package:flutter_test/flutter_test.dart';
import 'package:musicplayer/features/library/domain/entities/song.dart';
import 'package:musicplayer/features/library/presentation/widgets/song_details_sheet.dart';

Song song({String artist = 'Singer'}) {
  return Song(
    id: 1,
    title: 'My song',
    artist: artist,
    album: 'Album',
    albumId: 1,
    durationMs: 1000,
    uri: 'content://songs/1',
    folder: 'Music',
    mimeType: 'audio/mpeg',
    dateAdded: 1,
  );
}

void main() {
  test('shares the song name and artist', () {
    expect(songShareText(song()), '🎵 My song - Singer');
  });

  test('leaves out an unknown artist', () {
    expect(songShareText(song(artist: 'Unknown artist')), '🎵 My song');
  });

  test('shows a short file type', () {
    expect(songTypeName('audio/mpeg'), 'MP3');
    expect(songTypeName('audio/mp4'), 'M4A');
    expect(songTypeName('audio/aac'), 'AAC');
    expect(songTypeName(''), 'Unknown');
  });

  test('shows the added date', () {
    // Noon, so the time zone does not change the day.
    final seconds = DateTime(2026, 12, 30, 12).millisecondsSinceEpoch ~/ 1000;
    expect(songAddedDate(seconds), '30 Dec 2026');
    expect(songAddedDate(0), 'Unknown');
  });
}