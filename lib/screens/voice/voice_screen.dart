import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/placeholder_data.dart';
import '../../models/social_platform.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_card.dart';
import '../../widgets/common.dart';
import '../../widgets/primary_button.dart';
import 'voice_controller.dart';

/// Mock AI output — one caption per platform. Replaced by a real API later.
/// Business name is single-sourced from [Demo] so it stays consistent.
Map<SocialPlatform, String> get _generated => {
  SocialPlatform.instagram:
      'Something wonderful is brewing at ${Demo.businessName} today ☕✨ Our '
      'maple pecan latte is back for the season — made with locally sourced '
      'syrup and a whole lot of love. Swing by and treat yourself, '
      'you’ve earned it. 💛',
  SocialPlatform.facebook:
      'Big news for our coffee lovers! 🍁 The maple pecan latte is back for '
      'the season, made with locally sourced syrup. Come say hi this '
      'week — we’d love to see you. ☕',
  SocialPlatform.google:
      'Our seasonal maple pecan latte is now available at ${Demo.businessName}! '
      'Made with locally sourced maple syrup — the cosiest way to start your '
      'morning. Visit us this week. ☕🍁',
};

const List<String> _hashtags = [
  '#BloomCafe',
  '#MaplePecanLatte',
  '#LocalCafe',
  '#CoffeeLovers',
  '#SupportLocal',
];

class VoiceScreen extends ConsumerWidget {
  const VoiceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(voiceControllerProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          child: state.stage == VoiceStage.result
              ? const _ResultView(key: ValueKey('result'))
              : _RecordView(key: const ValueKey('record'), state: state),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Record / recording / generating
// ---------------------------------------------------------------------------

class _RecordView extends ConsumerStatefulWidget {
  const _RecordView({super.key, required this.state});
  final VoiceState state;

  @override
  ConsumerState<_RecordView> createState() => _RecordViewState();
}

class _RecordViewState extends ConsumerState<_RecordView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void initState() {
    super.initState();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _RecordView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  // Only spin the controller while there's motion to show. When idle it's
  // stopped, so the AnimatedBuilders don't rebuild every frame. (Audit F4)
  void _syncAnimation() {
    final active =
        widget.state.stage == VoiceStage.recording ||
        widget.state.stage == VoiceStage.generating;
    if (active && !_anim.isAnimating) {
      _anim.repeat();
    } else if (!active && _anim.isAnimating) {
      _anim.stop();
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stage = widget.state.stage;
    final controller = ref.read(voiceControllerProvider.notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Voice to Post', style: AppText.h1),
          const SizedBox(height: 4),
          Text('The fastest way to create. Just talk.', style: AppText.body),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (stage == VoiceStage.generating)
                    _Generating(anim: _anim)
                  else
                    _MicOrb(
                      anim: _anim,
                      recording: stage == VoiceStage.recording,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        if (stage == VoiceStage.recording) {
                          controller.stopAndGenerate();
                        } else {
                          controller.startRecording();
                        }
                      },
                    ),
                  const SizedBox(height: 34),
                  if (stage == VoiceStage.idle) ...[
                    Text(
                      'Tap to start recording',
                      style: AppText.h3,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tell us what happened today — a new dish,\na busy morning, a happy customer.',
                      textAlign: TextAlign.center,
                      style: AppText.body,
                    ),
                  ] else if (stage == VoiceStage.recording) ...[
                    Text(
                      widget.state.timeLabel,
                      style: AppText.display.copyWith(color: AppColors.primary),
                    ),
                    const SizedBox(height: 10),
                    _Waveform(anim: _anim),
                    const SizedBox(height: 14),
                    Text(
                      'Listening… tap to finish',
                      style: AppText.body,
                      textAlign: TextAlign.center,
                    ),
                  ] else ...[
                    Text(
                      'Creating your posts…',
                      style: AppText.h3,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Writing captions for every platform.',
                      style: AppText.body,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (stage == VoiceStage.idle)
            SecondaryButton(
              label: 'Add a photo instead',
              icon: Icons.add_photo_alternate_outlined,
              onPressed: () {},
            ),
        ],
      ),
    );
  }
}

class _MicOrb extends StatelessWidget {
  const _MicOrb({
    required this.anim,
    required this.recording,
    required this.onTap,
  });
  final AnimationController anim;
  final bool recording;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: anim,
        builder: (context, child) {
          final pulse = recording ? anim.value : 0.0;
          return SizedBox(
            width: 220,
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // expanding pulse ring while recording
                if (recording)
                  Container(
                    width: 150 + pulse * 60,
                    height: 150 + pulse * 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(
                        alpha: 0.16 * (1 - pulse),
                      ),
                    ),
                  ),
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.10),
                  ),
                ),
                child!,
              ],
            ),
          );
        },
        child: Container(
          width: 116,
          height: 116,
          decoration: BoxDecoration(
            gradient: AppColors.tealGradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.4),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Icon(
            recording ? Icons.stop_rounded : Icons.mic_rounded,
            color: Colors.white,
            size: 48,
          ),
        ),
      ),
    );
  }
}

class _Waveform extends StatelessWidget {
  const _Waveform({required this.anim});
  final AnimationController anim;

  @override
  Widget build(BuildContext context) {
    const bars = 28;
    return SizedBox(
      height: 46,
      child: AnimatedBuilder(
        animation: anim,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(bars, (i) {
              final phase = i * 0.5;
              final h =
                  8 +
                  (math.sin((anim.value * 2 * math.pi) + phase) + 1) / 2 * 34;
              return Container(
                width: 4,
                height: h,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: 0.5 + (h / 42) * 0.5,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

class _Generating extends StatelessWidget {
  const _Generating({required this.anim});
  final AnimationController anim;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: anim,
      builder: (context, child) {
        return Transform.rotate(angle: anim.value * 2 * math.pi, child: child);
      },
      child: Container(
        width: 116,
        height: 116,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: SweepGradient(
            colors: [
              AppColors.primary.withValues(alpha: 0.0),
              AppColors.primary,
            ],
          ),
        ),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.background,
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            color: AppColors.primary,
            size: 40,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Result
// ---------------------------------------------------------------------------

class _ResultView extends ConsumerStatefulWidget {
  const _ResultView({super.key});

  @override
  ConsumerState<_ResultView> createState() => _ResultViewState();
}

class _ResultViewState extends ConsumerState<_ResultView> {
  SocialPlatform _selected = SocialPlatform.instagram;

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(voiceControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.success,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Text('Your posts are ready', style: AppText.h2),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Review, tweak, and schedule in a tap.',
                      style: AppText.body,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: controller.reset,
                tooltip: 'Start over',
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // platform selector
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: SocialPlatform.values.map((p) {
              final active = p == _selected;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selected = p),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: active ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          p.icon,
                          size: 16,
                          color: active ? Colors.white : p.color,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          p.label,
                          style: AppText.label.copyWith(
                            color: active
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // photo placeholder
                    Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.sage.withValues(alpha: 0.35),
                            AppColors.primary.withValues(alpha: 0.25),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Text('☕🍁', style: TextStyle(fontSize: 44)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        PlatformBadge(platform: _selected, size: 26),
                        const SizedBox(width: 8),
                        Text(_selected.label, style: AppText.bodyStrong),
                        const Spacer(),
                        Text(
                          '${_generated[_selected]!.length} chars',
                          style: AppText.caption,
                        ),
                        const SizedBox(width: 10),
                        _CopyButton(text: _generated[_selected]!),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _generated[_selected]!,
                      style: AppText.body.copyWith(
                        color: AppColors.textPrimary,
                        height: 1.55,
                      ),
                    ),
                    if (_selected == SocialPlatform.instagram) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _hashtags
                            .map(
                              (h) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  h,
                                  style: AppText.caption.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _GhostAction(
                          icon: Icons.refresh_rounded,
                          label: 'Regenerate',
                          onTap: () {},
                        ),
                        const SizedBox(width: 8),
                        _GhostAction(
                          icon: Icons.edit_outlined,
                          label: 'Edit',
                          onTap: () {},
                        ),
                        const SizedBox(width: 8),
                        _GhostAction(
                          icon: Icons.image_outlined,
                          label: 'Photo',
                          onTap: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'Schedule these posts',
                icon: Icons.calendar_today_rounded,
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    'Post now',
                    style: AppText.button.copyWith(
                      color: AppColors.tealText,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Small "Copy" affordance that copies the caption and confirms via SnackBar.
class _CopyButton extends StatelessWidget {
  const _CopyButton({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        await Clipboard.setData(ClipboardData(text: text));
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Caption copied'),
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.copy_rounded, size: 15, color: AppColors.tealText),
          const SizedBox(width: 4),
          Text(
            'Copy',
            style: AppText.caption.copyWith(
              color: AppColors.tealText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _GhostAction extends StatelessWidget {
  const _GhostAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: AppColors.textPrimary),
              const SizedBox(height: 4),
              Text(label, style: AppText.caption),
            ],
          ),
        ),
      ),
    );
  }
}
