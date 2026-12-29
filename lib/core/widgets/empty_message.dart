import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'tap_bounce.dart';

// Icon in a soft teal circle, title, short text and one wide button.
// Used when a screen has nothing to show.
class EmptyMessage extends StatelessWidget {
  const EmptyMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.buttonText,
    this.onPressed,
  });

  final IconData icon;
  final String title;
  final String text;
  // No button text = no button.
  final String? buttonText;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      // Scrolls when the keyboard leaves little space.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Two circles make the soft glow.
            _circle(
              size: 128,
              alpha: 0.08,
              child: _circle(
                size: 88,
                alpha: 0.12,
                child: Icon(icon, size: 40, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            if (buttonText != null) ...[
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: TapBounce(
                  scale: 0.95,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      shape: const StadiumBorder(),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: onPressed,
                    child: Text(buttonText!),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _circle({
    required double size,
    required double alpha,
    required Widget child,
  }) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withValues(alpha: alpha),
      ),
      child: child,
    );
  }
}