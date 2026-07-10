import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/primary_button.dart';

class _Slide {
  const _Slide({
    required this.icon,
    required this.accent,
    required this.chips,
    required this.title,
    required this.body,
  });
  final IconData icon;
  final Color accent;
  final List<_FloatingChip> chips;
  final String title;
  final String body;
}

class _FloatingChip {
  const _FloatingChip(this.icon, this.color, this.alignment);
  final IconData icon;
  final Color color;
  final Alignment alignment;
}

const List<_Slide> _slides = [
  _Slide(
    icon: Icons.mic_rounded,
    accent: AppColors.primary,
    chips: [
      _FloatingChip(
        Icons.auto_awesome_rounded,
        AppColors.sage,
        Alignment(-1.15, -0.7),
      ),
      _FloatingChip(
        Icons.favorite_rounded,
        AppColors.instagram,
        Alignment(1.15, -0.3),
      ),
      _FloatingChip(Icons.tag_rounded, AppColors.google, Alignment(1.0, 0.9)),
    ],
    title: 'Speak it.\nWe’ll post it.',
    body:
        'Record a 30-second voice note about your day — BizEcho turns it into ready-to-post content in seconds.',
  ),
  _Slide(
    icon: Icons.reviews_rounded,
    accent: AppColors.star,
    chips: [
      _FloatingChip(Icons.star_rounded, AppColors.star, Alignment(-1.15, -0.4)),
      _FloatingChip(
        Icons.chat_bubble_rounded,
        AppColors.primary,
        Alignment(1.15, -0.7),
      ),
      _FloatingChip(
        Icons.thumb_up_rounded,
        AppColors.sage,
        Alignment(1.1, 0.8),
      ),
    ],
    title: 'Never miss\na review',
    body:
        'See every new review in one place and reply in seconds with warm, on-brand responses we draft for you.',
  ),
  _Slide(
    icon: Icons.share_rounded,
    accent: AppColors.sage,
    chips: [
      _FloatingChip(
        Icons.camera_alt_rounded,
        AppColors.instagram,
        Alignment(-1.15, -0.6),
      ),
      _FloatingChip(
        Icons.facebook_rounded,
        AppColors.facebook,
        Alignment(1.15, -0.4),
      ),
      _FloatingChip(
        Icons.storefront_rounded,
        AppColors.google,
        Alignment(-1.0, 0.9),
      ),
    ],
    title: 'Everywhere\nat once',
    body:
        'Publish to Instagram, Facebook and Google Business in a single tap. No more juggling five different apps.',
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  bool get _isLast => _page == _slides.length - 1;

  void _next() {
    if (_isLast) {
      context.go('/home');
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip — hidden on the last slide (no empty tap target). (Audit F13)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, right: 12),
                child: _isLast
                    ? const SizedBox(height: 48)
                    : TextButton(
                        onPressed: () => context.go('/home'),
                        child: Text(
                          'Skip',
                          style: AppText.label.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: _slides.length,
                itemBuilder: (context, i) => _SlideView(slide: _slides[i]),
              ),
            ),
            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) {
                final active = i == _page;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: active ? 26 : 8,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: PrimaryButton(
                label: _isLast ? 'Get started' : 'Continue',
                icon: _isLast ? Icons.arrow_forward_rounded : null,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideView extends StatefulWidget {
  const _SlideView({required this.slide});
  final _Slide slide;

  @override
  State<_SlideView> createState() => _SlideViewState();
}

class _SlideViewState extends State<_SlideView>
    with SingleTickerProviderStateMixin {
  // Floating chips gently pop in when the slide first appears.
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..forward();

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Fit-or-scroll: fills the viewport normally, scrolls at large text scale
    // instead of overflowing. (Audit F11)
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(child: _content(context)),
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context) {
    final slide = widget.slide;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const Spacer(flex: 2),
          // Illustration — clipBehavior none so the floating chips that sit
          // outside the 260px box aren't clipped. (Audit F12)
          SizedBox(
            height: 260,
            width: 260,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // soft halo
                Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    color: slide.accent.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: slide.accent.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        slide.accent.withValues(alpha: 0.85),
                        slide.accent,
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: slide.accent.withValues(alpha: 0.4),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Icon(slide.icon, size: 48, color: Colors.white),
                ),
                ...slide.chips.asMap().entries.map((entry) {
                  final i = entry.key;
                  final c = entry.value;
                  final anim = CurvedAnimation(
                    parent: _entrance,
                    curve: Interval(
                      (i * 0.12).clamp(0.0, 1.0),
                      1.0,
                      curve: Curves.easeOutBack,
                    ),
                  );
                  return Align(
                    alignment: c.alignment,
                    child: ScaleTransition(
                      scale: anim,
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          boxShadow: AppColors.softShadow,
                        ),
                        child: Icon(c.icon, size: 20, color: c.color),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const Spacer(flex: 1),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: AppText.display,
          ),
          const SizedBox(height: 16),
          Text(
            slide.body,
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(fontSize: 16, height: 1.55),
          ),
          const Spacer(flex: 3),
        ],
      ),
    );
  }
}
