import '../entities/song.dart';

// The rest of the app asks this class for songs.
// It does not know where songs come from (phone now, internet later).
abstract class SongRepository {
  Future<List<Song>> getSongs();
}