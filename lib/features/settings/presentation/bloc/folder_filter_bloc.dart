import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../library/domain/entities/song.dart';
import '../../data/folder_filter_storage.dart';

// EVENT = something that happened. Here: "app started" or "a folder was tapped".
sealed class FolderFilterEvent extends Equatable {
  const FolderFilterEvent();

  @override
  List<Object?> get props => [];
}

// The app started. Load the saved choice from the phone.
class FolderFilterStarted extends FolderFilterEvent {
  const FolderFilterStarted();
}

// A folder was tapped. Tick it or untick it.
class FolderToggled extends FolderFilterEvent {
  const FolderToggled(this.folder);

  final String folder;

  @override
  List<Object?> get props => [folder];
}

// STATE = what the screen needs to know. We keep only the UNTICKED folders.
// So a new folder is ticked by default.
class FolderFilterState extends Equatable {
  const FolderFilterState({this.untickedFolders = const {}});

  final Set<String> untickedFolders;

  bool isTicked(String folder) => !untickedFolders.contains(folder);

  // Keeps only the songs whose folder is ticked.
  List<Song> filter(List<Song> songs) =>
      songs.where((song) => isTicked(song.folder)).toList();

  @override
  List<Object?> get props => [untickedFolders];
}

// BLOC = reads events, saves the choice, sends a new state.
class FolderFilterBloc extends Bloc<FolderFilterEvent, FolderFilterState> {
  FolderFilterBloc(this._storage) : super(const FolderFilterState()) {
    on<FolderFilterStarted>(_onStarted);
    on<FolderToggled>(_onToggled);
  }

  final FolderFilterStorage _storage;

  Future<void> _onStarted(
    FolderFilterStarted event,
    Emitter<FolderFilterState> emit,
  ) async {
    final unticked = await _storage.loadUntickedFolders();
    emit(FolderFilterState(untickedFolders: unticked));
  }

  Future<void> _onToggled(
    FolderToggled event,
    Emitter<FolderFilterState> emit,
  ) async {
    final unticked = Set<String>.from(state.untickedFolders);
    if (!unticked.remove(event.folder)) {
      unticked.add(event.folder);
    }
    // Show the new tick at once, then save it.
    emit(FolderFilterState(untickedFolders: unticked));
    await _storage.saveUntickedFolders(unticked);
  }
}