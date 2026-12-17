import 'package:flutter/services.dart';

import '../models/song_model.dart';

class MediaStoreDatasource {
  // Same name as in MainActivity.kt
  static const _channel = MethodChannel('com.sandaruwan.musicplayer/media_store');

  Future<List<SongModel>> getSongs() async {
    final list = await _channel.invokeListMethod<Map<Object?, Object?>>('getSongs');
    return (list ?? []).map(SongModel.fromMap).toList();
  }
}