import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

// Explains why Nada needs permission. Shown when the user said no.
class PermissionScreen extends StatelessWidget {
  const PermissionScreen({
    super.key,
    required this.onAllow,
    required this.onOpenSettings,
  });

  final VoidCallback onAllow;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // A soft teal light from the top.
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.1,
            colors: [Color(0xFF14463F), AppColors.background],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
            child: Column(
              children: [
                // The top part is in the middle. It scrolls on small phones.
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: Image.asset(
                              'assets/icon/nada_icon.png',
                              width: 108,
                              height: 108,
                            ),
                          ),
                          const SizedBox(height: 32),
                          const Text(
                            'Find your music',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Allow Nada to read your songs',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 28),
                          const _Point(
                            icon: Icons.music_note_rounded,
                            text: 'Plays the songs on your phone',
                          ),
                          const SizedBox(height: 10),
                          const _Point(
                            icon: Icons.lock_outline_rounded,
                            text: 'Your music never leaves it',
                          ),
                          const SizedBox(height: 10),
                          const _Point(
                            icon: Icons.check_rounded,
                            text: 'Free, with no ads',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onAllow,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text('Allow'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: onOpenSettings,
                  child: const Text('Open settings'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// One card with a round icon and a short line.
class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withValues(alpha: 0.18),
            child: Icon(icon, size: 19, color: AppColors.glow),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}