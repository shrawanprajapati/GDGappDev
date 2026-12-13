import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../core/app_colors.dart';
import '../auth/login_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, this.client});
  final SupabaseClient? client;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  static const String _appName = 'UniLoop';
  static const String _slogan = 'Your University,\nYour Loop';
  static const String _subtitle = 'CONNECT · DISCOVER · BELONG';

  late final VideoPlayerController _video;
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _video = VideoPlayerController.asset('assets/videos/onboarding_video.mp4');
    _initializeVideo();

    _anim = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000),
    )..forward();
  }

  Future<void> _initializeVideo() async {
    try {
      await _video.initialize();
      await _video.setLooping(true);
      await _video.setVolume(0);
      await _video.play();
      if (mounted) setState(() {});
    } catch (_) {
      // The onboarding remains usable when video playback is unavailable.
    }
  }

  @override
  void dispose() {
    _video.dispose();
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Video Background (Fixed Fit)
          if (_video.value.isInitialized)
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _video.value.size.width,
                  height: _video.value.size.height,
                  child: VideoPlayer(_video),
                ),
              ),
            ),

          // Gradient Scrim
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.75),
                  Colors.black.withValues(alpha: 0.48),
                  Colors.black.withValues(alpha: 0.92),
                ],
                stops: [0.0, 0.45, 1.0],
              ),
            ),
          ),

          // Content
          SafeArea(
            child: LayoutBuilder(
              builder: (context, bounds) {
                final wide = bounds.maxWidth >= 800;
                final inset = wide
                    ? (bounds.maxWidth * .09).clamp(40.0, 180.0)
                    : 24.0;
                return Align(
                  alignment: Alignment.centerLeft,
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: bounds.maxHeight,
                        maxWidth: 520 + inset * 2,
                      ),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(inset, 24, inset, 24),
                          child: FadeTransition(
                            opacity: _anim,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Brand
                                Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: AppColors.accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      _appName,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                                Spacer(flex: 3),
                                // Slogan
                                Text(
                                  _slogan,
                                  style: TextStyle(
                                    fontSize: wide
                                        ? 60
                                        : (bounds.maxWidth * .105).clamp(
                                            24.0,
                                            44.0,
                                          ),
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    height: 1.15,
                                    letterSpacing: -0.5,
                                    shadows: [
                                      Shadow(
                                        offset: Offset(0, 2),
                                        blurRadius: 12,
                                        color: Colors.black54,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 14),
                                Text(
                                  _subtitle,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.white70,
                                    letterSpacing: 3.0,
                                  ),
                                ),
                                Spacer(flex: 2),
                                const SizedBox(height: 32),
                                AccessOptions(client: widget.client),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
