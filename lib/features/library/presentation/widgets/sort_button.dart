import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/tap_bounce.dart';
import '../bloc/song_sort_cubit.dart';

// Small button that shows the current sort. Tap it to open the sort sheet.
class SortButton extends StatelessWidget {
  const SortButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SongSortCubit, SongSort>(
      builder: (context, sort) => TapBounce(
        child: TextButton.icon(
          icon: const Icon(Icons.swap_vert_rounded, size: 18),
          label: Text(sort.by.label),
          style: TextButton.styleFrom(
            backgroundColor: AppColors.card,
            foregroundColor: AppColors.glow,
            shape: const StadiumBorder(),
          ),
          onPressed: () {
            // Close the keyboard if the search bar is open.
            FocusManager.instance.primaryFocus?.unfocus();
            showModalBottomSheet<void>(
              context: context,
              useSafeArea: true,
              isScrollControlled: true,
              showDragHandle: true,
              backgroundColor: AppColors.surface,
              builder: (_) => const _SortSheet(),
            );
          },
        ),
      ),
    );
  }
}

// The sheet: four choices, then the two directions.
// It stays open, so both can be changed. Swipe down to close.
class _SortSheet extends StatelessWidget {
  const _SortSheet();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SongSortCubit, SongSort>(
      builder: (context, sort) {
        final cubit = context.read<SongSortCubit>();
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Text(
                  'Sort by',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              for (final by in SongSortBy.values)
                TapBounce(
                  scale: 0.97,
                  child: ListTile(
                    title: Text(by.label),
                    selected: by == sort.by,
                    selectedColor: AppColors.primary,
                    selectedTileColor: AppColors.card,
                    textColor: AppColors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    trailing:
                        by == sort.by ? const Icon(Icons.check_rounded) : null,
                    onTap: () => cubit.change(by: by),
                  ),
                ),
              const Divider(color: AppColors.divider),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: _direction(
                      sort.by.normalLabel,
                      selected: !sort.reversed,
                      onPressed: () => cubit.change(reversed: false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _direction(
                      sort.by.reversedLabel,
                      selected: sort.reversed,
                      onPressed: () => cubit.change(reversed: true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // One direction button. Teal when picked.
  Widget _direction(
    String label, {
    required bool selected,
    required VoidCallback onPressed,
  }) {
    return TapBounce(
      scale: 0.95,
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: selected ? AppColors.primary : AppColors.card,
          foregroundColor:
              selected ? AppColors.background : AppColors.textPrimary,
          minimumSize: const Size.fromHeight(48),
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}