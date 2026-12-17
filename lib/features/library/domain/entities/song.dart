import 'package:equatable/equatable.dart';

/// One song on the phone.
///
/// This is a plain Dart class. It knows nothing about Android or Flutter.
/// The rest of the app (Bloc, screens, player) will use this class.
class Song extends Equatable {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.albumId,
    required this.durationMs,
    required this.uri,
    required this.path,
    required this.folder,
    required this.mimeType,
  });

  /// The song id from Android MediaStore.
  final int id;

  final String title;
  final String artist;
  final String album;

  /// Used later to load the cover picture.
  final int albumId;

  /// Song length in milliseconds.
  final int durationMs;

  /// The content link (content://...). The player will use this in Stage 2.
  final String uri;

  /// Full file path on the phone. Example: /storage/emulated/0/Music/a.mp3
  final String path;

  /// The folder that holds the file. Used for "music folders" in Stage 5.
  final String folder;

  /// Example: audio/mpeg, audio/flac
  final String mimeType;

  /// Song length as a Duration.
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
        path,
        folder,
        mimeType,
      ];
}