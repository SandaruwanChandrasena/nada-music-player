import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

// Home tab. For now: only the greeting.
// "Play all" and "Shuffle" buttons come in Part 3G.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Morning before 12:00, afternoon before 17:00, evening after that.
  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(
            _greeting(),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}