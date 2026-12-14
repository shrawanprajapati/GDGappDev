import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/login_page.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key, this.client});
  final SupabaseClient? client;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5E6),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, bounds) {
            final wide = bounds.maxWidth >= 920;
            final inset = wide ? 48.0 : 18.0;
            final access = AccessOptions(client: client);
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: inset),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: bounds.maxHeight,
                    maxWidth: wide ? 1180 : 520,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: wide ? 36 : 16),
                      const SizedBox(
                        width: double.infinity,
                        child: _Masthead(),
                      ),
                      SizedBox(height: wide ? 50 : 16),
                      if (wide)
                        Row(
                          children: [
                            const Expanded(child: _CampusOverview(wide: true)),
                            SizedBox(
                              width: (bounds.maxWidth * .05).clamp(44, 72),
                            ),
                            SizedBox(
                              width: (bounds.maxWidth * .35).clamp(360, 430),
                              child: access,
                            ),
                          ],
                        )
                      else ...[
                        const _CampusOverview(wide: false),
                        const SizedBox(height: 20),
                        access,
                      ],
                      SizedBox(height: wide ? 48 : 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Masthead extends StatelessWidget {
  const _Masthead();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 8,
      spacing: 12,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.all_inclusive_rounded,
              color: Color(0xFFBA4927),
              size: 36,
            ),
            SizedBox(width: 6),
            Flexible(
              child: Text(
                'UniLoop',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                  color: Color(0xFF183F34),
                ),
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 17,
              color: Color(0xFF915033),
            ),
            SizedBox(width: 4),
            Flexible(
              child: Text(
                'IIT Indore',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF694836),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CampusOverview extends StatelessWidget {
  const _CampusOverview({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final artwork = AspectRatio(
      aspectRatio: 2,
      child: Image.asset(
        'assets/campus.webp',
        excludeFromSemantics: true,
        fit: BoxFit.cover,
      ),
    );
    return Column(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        if (!wide) ...[artwork, const SizedBox(height: 14)],
        Text.rich(
          TextSpan(
            text: 'Campus life, ',
            children: [
              TextSpan(
                text: wide ? '\nin one place.' : 'in one place.',
                style: const TextStyle(color: Color(0xFFB34725)),
              ),
            ],
          ),
          style: TextStyle(
            color: const Color(0xFF173C31),
            fontWeight: FontWeight.w900,
            fontSize: wide
                ? (width * .054).clamp(48, 76)
                : (width * .079).clamp(24, 40),
            height: 1.04,
            letterSpacing: wide ? -2.5 : -1,
          ),
          textAlign: wide ? TextAlign.left : TextAlign.center,
        ),
        SizedBox(height: wide ? 18 : 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 510),
          child: Text(
            'Discover student clubs, register for campus events and build a profile with your résumé.',
            textAlign: wide ? TextAlign.left : TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF545A4E),
              fontSize: wide ? 19 : 15,
              height: 1.45,
            ),
          ),
        ),
        if (wide) ...[const SizedBox(height: 24), artwork],
      ],
    );
  }
}
