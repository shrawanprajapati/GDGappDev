import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_routes.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key, this.connected = false});
  final bool connected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 60),

              // Heading
              Text(
                'Get Started with',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -1.0,
                ),
              ),

              SizedBox(height: 60),

              // University member option
              _buildRoleOption(
                context: context,
                title: connected ? 'Sign in to UniLoop' : 'University member',
                icon: Icons.school_outlined,
                onTap: () {
                  // Aage naya login page khulega
                  Navigator.pushNamed(context, AppRoutes.universityLogin);
                },
              ),

              SizedBox(height: 24),

              // Industry/company option
              _buildRoleOption(
                context: context,
                title: connected ? 'Explore colleges' : 'Industry/company',
                icon: connected
                    ? Icons.explore_outlined
                    : Icons.business_outlined,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    connected ? '/explore' : AppRoutes.industryLogin,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleOption({
    required BuildContext context,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.textPrimary.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: AppColors.accent),
            SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
