import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/song_repository.dart';
import 'library_event.dart';
import 'library_state.dart';

// Gets songs from the repository and tells the screen what to show.
class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  LibraryBloc(this._repository) : super(const LibraryLoading()) {
    on<LibraryLoadRequested>(_onLoadRequested);
  }

  final SongRepository _repository;

  Future<void> _onLoadRequested(
    LibraryLoadRequested event,
    Emitter<LibraryState> emit,
  ) async {
    emit(const LibraryLoading());
    try {
      final songs = await _repository.getSongs();
      emit(LibraryLoaded(songs));
    } catch (error) {
      final text = error is PlatformException
          ? '${error.code}: ${error.message}'
          : '$error';
      emit(LibraryError(text));
    }
  }
}