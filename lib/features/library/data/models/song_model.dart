import '../../domain/entities/song.dart';

/// A [Song] that knows how to build itself from the map sent by Kotlin.
///
/// Kotlin sends a list of maps. Each map is one song.
/// This class turns one map into one Song.
class SongModel extends Song {
  const SongModel({
    required super.id,
    required super.title,
    required super.artist,
    required super.album,
    required super.albumId,
    required super.durationMs,
    required super.uri,
    required super.path,
    required super.folder,
    required super.mimeType,
  });

  factory SongModel.fromMap(Map<Object?, Object?> map) {
    return SongModel(
      id: _toInt(map['id']),
      title: _toText(map['title'], fallback: 'Unknown title'),
      artist: _cleanUnknown(_toText(map['artist']), 'Unknown artist'),
      album: _cleanUnknown(_toText(map['album']), 'Unknown album'),
      albumId: _toInt(map['albumId']),
      durationMs: _toInt(map['durationMs']),
      uri: _toText(map['uri']),
      path: _toText(map['path']),
      folder: _toText(map['folder']),
      mimeType: _toText(map['mimeType']),
    );
  }

  static int _toInt(Object? value) {
    if (value is num) return value.toInt();
    return 0;
  }

  static String _toText(Object? value, {String fallback = ''}) {
    if (value is String && value.trim().isNotEmpty) return value;
    return fallback;
  }

  // Android writes "<unknown>" when a song has no artist or album.
  static String _cleanUnknown(String value, String fallback) {
    if (value.isEmpty || value == '<unknown>') return fallback;
    return value;
  }
}