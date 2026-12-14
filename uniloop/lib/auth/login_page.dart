import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_routes.dart';
import 'campus_access.dart';
import 'email_access.dart';

class AccessOptions extends StatefulWidget {
  const AccessOptions({super.key, this.client});
  final SupabaseClient? client;

  @override
  State<AccessOptions> createState() => _AccessOptionsState();
}

class _AccessOptionsState extends State<AccessOptions> {
  bool busy = false;

  Future<void> signIn() async {
    final client = widget.client;
    if (client == null) {
      Navigator.pushNamed(context, AppRoutes.studentDashboard);
      return;
    }
    setState(() => busy = true);
    try {
      await startGoogleLogin(client);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Google sign-in could not open. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final demo = widget.client == null;
    const ink = Color(0xFF173C31);
    const muted = Color(0xFF58625C);
    const line = Color(0xFFEAE3D8);
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.all(compact ? 18 : 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10825125),
            blurRadius: 38,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!compact) ...[
            const Align(
              alignment: Alignment.centerLeft,
              child: CircleAvatar(
                backgroundColor: Color(0xFFE8F1E8),
                radius: 26,
                child: Icon(Icons.school_outlined, color: ink, size: 27),
              ),
            ),
            const SizedBox(height: 20),
          ],
          Text(
            'University member',
            style: TextStyle(
              color: ink,
              fontWeight: FontWeight.w800,
              fontSize: compact ? 21 : 26,
              letterSpacing: -.6,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            demo
                ? 'Offline preview'
                : 'Use your university email to access your campus.',
            style: const TextStyle(color: muted, fontSize: 15, height: 1.4),
          ),
          SizedBox(height: compact ? 16 : 22),
          ElevatedButton.icon(
            onPressed: busy ? null : signIn,
            style: ElevatedButton.styleFrom(
              backgroundColor: ink,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 54),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              elevation: 0,
              disabledBackgroundColor: ink,
              disabledForegroundColor: Colors.white70,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : demo
                ? const Icon(Icons.school_outlined, size: 22)
                : const ExcludeSemantics(
                    child: Text(
                      'G',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
            label: Text(
              demo ? 'Preview dashboard' : 'Continue with Google',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ),
          if (!demo) ...[
            const SizedBox(height: 10),
            EmailAccessButton(client: widget.client!, enabled: !busy),
          ],
          SizedBox(height: compact ? 12 : 18),
          const Row(
            children: [
              Expanded(child: Divider(color: line)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('or', style: TextStyle(color: muted)),
              ),
              Expanded(child: Divider(color: line)),
            ],
          ),
          const SizedBox(height: 6),
          for (final option in [
            (
              Icons.explore_outlined,
              'Continue as guest',
              'Browse the college directory',
              AppRoutes.explore,
            ),
            (
              Icons.storefront_outlined,
              'Business owner',
              'Open the business portal',
              AppRoutes.industryLogin,
            ),
          ])
            TextButton(
              onPressed: () => Navigator.pushNamed(context, option.$4),
              style: TextButton.styleFrom(
                foregroundColor: ink,
                minimumSize: const Size(0, 54),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Icon(option.$1, size: 23, color: const Color(0xFFA44728)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option.$2,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          option.$3,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.normal,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 21),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
