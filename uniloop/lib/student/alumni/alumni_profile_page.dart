import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../student_ui.dart';

class AlumniProfilePage extends StatelessWidget {
  final Map<String, dynamic> alumniData;
  const AlumniProfilePage({super.key, required this.alumniData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.0),
        child: Column(
          children: [
            StudentHeroCard(
              eyebrow: 'ALUMNI CONNECTION',
              title: 'One conversation can change your next step.',
              subtitle:
                  'Ask thoughtful questions and build a meaningful connection.',
              image: 'assets/student/student_alumni_hero.png',
              icon: Icons.forum_outlined,
            ),
            SizedBox(height: 24),
            // Profile Header
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      '${alumniData['name'] ?? '?'}'.trim().isEmpty
                          ? '?'
                          : '${alumniData['name']}'.trim()[0].toUpperCase(),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    alumniData['name'],
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${alumniData['role']} at ${alumniData['company']}',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    alumniData['batch'],
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 30),

            // Connect Buttons
            Row(
              children: [
                Expanded(
                  child: StudentGradientButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Mentorship Request Sent!'),
                          backgroundColor: AppColors.accent,
                        ),
                      );
                    },
                    label: 'Request Guidance',
                    icon: Icons.handshake_outlined,
                  ),
                ),
                SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.textPrimary.withValues(alpha: 0.08),
                    ),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.chat_bubble_outline,
                      color: AppColors.accent,
                    ),
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Chat will open when this mentor accepts your request.',
                        ),
                      ),
                    ),
                    padding: EdgeInsets.all(14),
                  ),
                ),
              ],
            ),

            SizedBox(height: 30),

            // Expertise Section
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Domain Expertise',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  alumniData['domain'],
                  style: TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            SizedBox(height: 30),

            // About Section
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'About',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Passionate about building scalable systems and mentoring young minds. Available for guidance on career paths, interview prep, and industry insights.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
