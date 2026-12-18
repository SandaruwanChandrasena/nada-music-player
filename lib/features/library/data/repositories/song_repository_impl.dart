import '../../domain/entities/song.dart';
import '../../domain/repositories/song_repository.dart';
import '../datasources/media_store_datasource.dart';

// Gets songs from the phone (Kotlin MediaStore).
class SongRepositoryImpl implements SongRepository {
  SongRepositoryImpl(this._datasource);

  final MediaStoreDatasource _datasource;

  @override
  Future<List<Song>> getSongs() => _datasource.getSongs();
}