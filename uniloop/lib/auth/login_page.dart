import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_routes.dart';
import 'campus_access.dart';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'University member',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          demo ? 'Offline preview' : 'Use your university Google account.',
          style: const TextStyle(color: Colors.white70, fontSize: 15),
        ),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          onPressed: busy ? null : signIn,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            minimumSize: const Size(0, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: Icon(
            demo ? Icons.school_outlined : Icons.g_mobiledata,
            size: 28,
          ),
          label: Text(
            demo ? 'Preview dashboard' : 'Continue with Google',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
        ),
        const SizedBox(height: 12),
        for (final option in [
          (Icons.explore_outlined, 'Continue as guest', AppRoutes.explore),
          (Icons.business_outlined, 'Business owner', AppRoutes.industryLogin),
        ])
          TextButton(
            onPressed: () => Navigator.pushNamed(context, option.$3),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 52),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: Row(
              children: [
                Icon(option.$1, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(option.$2, style: const TextStyle(fontSize: 16)),
                ),
                const Icon(Icons.chevron_right, size: 20),
              ],
            ),
          ),
      ],
    );
  }
}
