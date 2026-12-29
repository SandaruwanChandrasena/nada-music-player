import 'package:equatable/equatable.dart';

// One song on the phone. Plain Dart. No file path: the player uses [uri].
class Song extends Equatable {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.albumId,
    required this.durationMs,
    required this.uri,
    required this.folder,
    required this.mimeType,
    required this.dateAdded,
  });

  final int id;
  final String title;
  final String artist;
  final String album;
  final int albumId;
  final int durationMs;
  final String uri;
  final String folder;
  final String mimeType;
  // When the file was added to the phone, in seconds. Bigger = newer.
  final int dateAdded;

  Duration get duration => Duration(milliseconds: durationMs);

  @override
  List<Object?> get props => [
        id,
        title,
        artist,
        album,
        albumId,
        durationMs,
        uri,
        folder,
        mimeType,
        dateAdded,
      ];
}