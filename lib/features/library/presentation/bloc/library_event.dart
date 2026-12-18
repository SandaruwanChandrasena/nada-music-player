import 'package:equatable/equatable.dart';

// Events = things that happen. The screen sends them to the Bloc.
sealed class LibraryEvent extends Equatable {
  const LibraryEvent();

  @override
  List<Object?> get props => [];
}

// "Please load the songs." Used at start and for Reload.
class LibraryLoadRequested extends LibraryEvent {
  const LibraryLoadRequested();
}