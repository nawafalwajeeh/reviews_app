import 'package:flutter/material.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';

class VoiceSearchOverlay extends StatefulWidget {
  final String speechText;
  final VoidCallback onStop;

  const VoiceSearchOverlay({
    super.key,
    required this.speechText,
    required this.onStop,
  });

  @override
  State<VoiceSearchOverlay> createState() => _VoiceSearchOverlayState();
}

class _VoiceSearchOverlayState extends State<VoiceSearchOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return Positioned.fill(
      child: Container(
        color: AppColors.black.withValues(alpha: 0.7),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /// Animated Voice Icon
            Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Container(
                      width: 120 * _pulseAnimation.value,
                      height: 120 * _pulseAnimation.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryColor.withValues(alpha: 0.2),
                      ),
                    );
                  },
                ),
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primaryColor, width: 2),
                  ),
                  child: const Icon(
                    Icons.mic,
                    size: 50,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.lg),

            /// Listening Text
            Text(
              // 'Listening...',
              locale.listening,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: AppColors.white),
            ),
            const SizedBox(height: AppSizes.md),

            /// Speech Text
            if (widget.speechText.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: AppSizes.defaultSpace,
                ),
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
                ),
                child: Text(
                  widget.speechText,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),

            const SizedBox(height: AppSizes.xl),

            /// Stop Button
            ElevatedButton(
              onPressed: widget.onStop,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.xl,
                  vertical: AppSizes.md,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
                ),
              ),
              // child: const Text('Stop Listening'),
              child: Text(locale.stopListening),
            ),
          ],
        ),
      ),
    );
  }
}
