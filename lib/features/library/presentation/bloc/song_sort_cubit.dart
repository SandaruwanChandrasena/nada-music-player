import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/song.dart';

// What we sort by. Each one has a name and two direction labels.
enum SongSortBy {
  title('Title', 'A to Z', 'Z to A'),
  artist('Artist', 'A to Z', 'Z to A'),
  dateAdded('Date added', 'Newest', 'Oldest'),
  duration('Duration', 'Longest', 'Shortest');

  const SongSortBy(this.label, this.normalLabel, this.reversedLabel);

  final String label;
  final String normalLabel;
  final String reversedLabel;
}

// STATE = the sort the user picked.
class SongSort extends Equatable {
  const SongSort({this.by = SongSortBy.title, this.reversed = false});

  final SongSortBy by;
  final bool reversed;

  // Returns a sorted copy. The given list is not changed.
  List<Song> apply(List<Song> songs) {
    int byTitle(Song a, Song b) =>
        a.title.toLowerCase().compareTo(b.title.toLowerCase());

    final sorted = [...songs]..sort((a, b) {
        final result = switch (by) {
          SongSortBy.title => 0,
          SongSortBy.artist =>
            a.artist.toLowerCase().compareTo(b.artist.toLowerCase()),
          SongSortBy.dateAdded => b.dateAdded.compareTo(a.dateAdded),
          SongSortBy.duration => b.durationMs.compareTo(a.durationMs),
        };
        // Same value = order by title.
        return result != 0 ? result : byTitle(a, b);
      });

    return reversed ? sorted.reversed.toList() : sorted;
  }

  @override
  List<Object?> get props => [by, reversed];
}

// CUBIT = a small Bloc with no events. The screen calls a function,
// and the Cubit sends a new state. It also saves the choice.
class SongSortCubit extends Cubit<SongSort> {
  SongSortCubit() : super(const SongSort()) {
    _load();
  }

  static const _byKey = 'song_sort_by';
  static const _reversedKey = 'song_sort_reversed';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_byKey);
    final by = SongSortBy.values.firstWhere(
      (value) => value.name == name,
      orElse: () => SongSortBy.title,
    );
    emit(SongSort(by: by, reversed: prefs.getBool(_reversedKey) ?? false));
  }

  Future<void> change({SongSortBy? by, bool? reversed}) async {
    final sort = SongSort(
      by: by ?? state.by,
      reversed: reversed ?? state.reversed,
    );
    // Update the screen at once, then save.
    emit(sort);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_byKey, sort.by.name);
    await prefs.setBool(_reversedKey, sort.reversed);
  }
}