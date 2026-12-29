import '../../domain/entities/song.dart';

// A Song built from one map sent by Kotlin.
class SongModel extends Song {
  const SongModel({
    required super.id,
    required super.title,
    required super.artist,
    required super.album,
    required super.albumId,
    required super.durationMs,
    required super.uri,
    required super.folder,
    required super.mimeType,
    required super.dateAdded,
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
      folder: _toText(map['folder']),
      mimeType: _toText(map['mimeType']),
      dateAdded: _toInt(map['dateAdded']),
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

  // Android writes "<unknown>" when artist or album is missing.
  static String _cleanUnknown(String value, String fallback) {
    if (value.isEmpty || value == '<unknown>') return fallback;
    return value;
  }
}