import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../features/personalization/models/user_model.dart';

class DailyWelcomePopup extends StatefulWidget {
  const DailyWelcomePopup({super.key, required this.user});
  final UserModel user;

  static OverlayEntry? _currentEntry;

  // Static method to trigger the popup overlay
  static bool show(BuildContext context, UserModel user) {
    if (_currentEntry != null) return true;
    try {
      OverlayState? overlayState = Overlay.of(context);
      _currentEntry = OverlayEntry(
        builder: (context) => DailyWelcomePopup(user: user),
      );
      overlayState.insert(_currentEntry!);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  State<DailyWelcomePopup> createState() => _DailyWelcomePopupState();
}

class _DailyWelcomePopupState extends State<DailyWelcomePopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _autoHideTimer;
  bool _isDismissed = false;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller with a premium smooth duration
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Bounce effect for an engaging entrance
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.bounceInOut));

    _controller.forward();
    _playWelcomeSound();

    // Auto-dismiss timer set to a long duration for testing/viewing
    _autoHideTimer = Timer(const Duration(seconds: 8), () => _dismiss());
  }

  // Play a welcoming sound effect from a premium source
  Future<void> _playWelcomeSound() async {
    try {
      await _audioPlayer.play(
        UrlSource(
          'https://assets.mixkit.co/active_storage/sfx/2869/2869-preview.mp3',
        ),
      );
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }
  }

  // Reverse animation and remove overlay
  void _dismiss() {
    if (_isDismissed) return;
    _isDismissed = true;
    _autoHideTimer?.cancel();
    _controller.reverse().then((_) {
      DailyWelcomePopup._currentEntry?.remove();
      DailyWelcomePopup._currentEntry = null;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    _autoHideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final txt = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background Blur (Frosted glass effect)
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(color: Colors.black.withValues(alpha: 0.4)),
            ),
          ),
          Center(
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: GestureDetector(
                onTap: _dismiss,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    // Main Container with deep navy/carbon gradient
                    Container(
                      width: MediaQuery.of(context).size.width * 0.82,
                      padding: const EdgeInsets.fromLTRB(24, 70, 24, 30),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1A1F26), AppColors.primaryColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(30),
                        // Golden glowing border
                        border: Border.all(
                          color: AppColors.secondary.withValues(alpha: 0.6),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.secondary.withValues(alpha: 0.25),
                            blurRadius: 40,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // User Full Name with a subtle golden glow
                          Text(
                            widget.user.fullName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w900,
                              fontSize: 24,
                              shadows: [
                                Shadow(
                                  color: AppColors.secondary.withValues(
                                    alpha: 0.5,
                                  ),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 15),
                          // Title inside a subtle glassmorphic capsule
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              txt.welcomeDailyTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          // Welcome message with high readability
                          Text(
                            txt.welcomeDailyMessage,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 25),
                          // Interactive Call-to-Action button
                          Container(
                            width: 180,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFD4AF37), Color(0xFFC5A028)],
                              ),
                              borderRadius: BorderRadius.circular(25),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                // "",
                                txt.startExploring,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Floating Avatar with a golden radiant border
                    Positioned(
                      top: -50,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.secondary.withValues(alpha: 0.6),
                              blurRadius: 20,
                            ),
                          ],
                          gradient: const LinearGradient(
                            colors: [Color(0xFFD4AF37), Colors.white],
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 46,
                          backgroundColor: AppColors.primaryColor,
                          child: CircleAvatar(
                            radius: 43,
                            backgroundImage:
                                widget.user.profilePicture.isNotEmpty
                                ? CachedNetworkImageProvider(
                                    widget.user.profilePicture,
                                  )
                                : null,
                            child: widget.user.profilePicture.isEmpty
                                ? const Icon(
                                    Icons.person,
                                    size: 45,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
