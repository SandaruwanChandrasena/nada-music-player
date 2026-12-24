import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

// Three welcome pages. Swipe or tap "Next". The last page has "Allow".
// Shown only while Nada has no permission (for example, the first start).
class PermissionScreen extends StatefulWidget {
  const PermissionScreen({
    super.key,
    required this.onAllow,
    required this.onOpenSettings,
  });

  final VoidCallback onAllow;
  final VoidCallback onOpenSettings;

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  static const int _lastPage = 2;

  // Moves between the pages.
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final onLastPage = _page == _lastPage;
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
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (page) => setState(() => _page = page),
                  children: [
                    _Page(
                      picture: ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: Image.asset(
                          'assets/icon/nada_icon.png',
                          width: 132,
                          height: 132,
                        ),
                      ),
                      title: 'Welcome to Nada',
                      text: 'Your music player. Works without internet.',
                    ),
                    const _Page(
                      picture: _RoundIcon(Icons.lock_outline_rounded),
                      title: 'Private and free',
                      text: 'Your music never leaves your phone. No ads.',
                    ),
                    const _Page(
                      picture: _RoundIcon(Icons.library_music_rounded),
                      title: 'Find your music',
                      text: 'Allow Nada to read your songs.',
                    ),
                  ],
                ),
              ),
              // The dots. The wide one is the page you are on.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i <= _lastPage; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _page ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? AppColors.primary
                            : AppColors.divider,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                child: Column(
                  children: [
                    FilledButton(
                      onPressed: onLastPage
                          ? widget.onAllow
                          : () => _goTo(_page + 1),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      child: Text(onLastPage ? 'Allow' : 'Next'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: onLastPage
                          ? widget.onOpenSettings
                          : () => _goTo(_lastPage),
                      child: Text(onLastPage ? 'Open settings' : 'Skip'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// One page: picture, title and a short line, in the middle.
class _Page extends StatelessWidget {
  const _Page({
    required this.picture,
    required this.title,
    required this.text,
  });

  final Widget picture;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      // Scrolls on small phones.
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: Column(
          children: [
            picture,
            const SizedBox(height: 40),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

// A big icon inside a soft teal circle.
class _RoundIcon extends StatelessWidget {
  const _RoundIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132,
      height: 132,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withValues(alpha: 0.18),
      ),
      child: Icon(icon, size: 60, color: AppColors.glow),
    );
  }
}