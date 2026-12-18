import 'package:equatable/equatable.dart';

import '../../domain/entities/song.dart';

// States = what the screen should show. The Bloc sends them to the screen.
sealed class LibraryState extends Equatable {
  const LibraryState();

  @override
  List<Object?> get props => [];
}

class LibraryLoading extends LibraryState {
  const LibraryLoading();
}

class LibraryLoaded extends LibraryState {
  const LibraryLoaded(this.songs);

  final List<Song> songs;

  @override
  List<Object?> get props => [songs];
}

class LibraryError extends LibraryState {
  const LibraryError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}