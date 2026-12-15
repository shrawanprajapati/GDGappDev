import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../student_ui.dart';
import 'alumni_profile_page.dart';

class AlumniListPage extends StatelessWidget {
  const AlumniListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final alumniList = const <Map<String, dynamic>>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Connect Alumni',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: StudentHeroCard(
              eyebrow: 'ALUMNI NETWORK',
              title: 'Learn from the people ahead of you.',
              subtitle:
                  'Find guidance for careers, interviews and life after campus.',
              image: 'assets/student/student_alumni_hero.png',
              icon: Icons.handshake_outlined,
            ),
          ),
          // Search Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.textPrimary.withValues(alpha: 0.08),
                ),
              ),
              child: TextField(
                style: TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search by company or domain...',
                  hintStyle: TextStyle(color: AppColors.textSecondary),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

          // Alumni List
          Expanded(
            child: alumniList.isEmpty
                ? const StudentEmptyState(
                    title: 'No alumni profiles are available yet.',
                    icon: Icons.people_outline,
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    itemCount: alumniList.length,
                    itemBuilder: (context, index) {
                      final alumni = alumniList[index];
                      return _buildAlumniCard(context, alumni);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlumniCard(BuildContext context, Map<String, dynamic> alumni) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AlumniProfilePage(alumniData: alumni),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.textPrimary.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          children: [
            // Profile Image
            _AlumniAvatar(name: '${alumni['name']}', radius: 30),
            SizedBox(width: 16),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alumni['name'],
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${alumni['role']} at ${alumni['company']}',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    alumni['batch'],
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _AlumniAvatar extends StatelessWidget {
  const _AlumniAvatar({required this.name, required this.radius});

  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primary,
      child: Text(
        initial,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: radius * .72,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
