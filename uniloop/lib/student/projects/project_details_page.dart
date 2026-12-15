import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../data/student_supabase_service.dart';
import '../profile/edit_profile_page.dart';
import '../student_ui.dart';

class ProjectDetailsPage extends StatelessWidget {
  final Map<String, dynamic> projectData;
  const ProjectDetailsPage({super.key, required this.projectData});

  bool get _canApply {
    final status = projectData['status']?.toString().trim().toLowerCase();
    return status == 'open' || status == 'reviewing';
  }

  @override
  Widget build(BuildContext context) {
    final status = projectData['status']?.toString().trim() ?? '';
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StudentHeroCard(
              eyebrow:
                  projectData['type']?.toString().toUpperCase() ?? 'PROJECT',
              title: projectData['title']?.toString() ?? 'Project details',
              subtitle:
                  'A clear brief is the first step toward meaningful work.',
              image: 'assets/student/student_workspace_hero.png',
              icon: Icons.rocket_launch_outlined,
            ),
            SizedBox(height: 22),
            Text(
              projectData['type']?.toString().toUpperCase() ?? 'PROJECT',
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              projectData['title'],
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Posted by ${projectData['postedBy']}',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),

            SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoBox(
                  'Budget',
                  projectData['budget'],
                  Icons.currency_rupee,
                ),
                _buildInfoBox(
                  'Duration',
                  projectData['duration'],
                  Icons.timer_outlined,
                ),
                _buildInfoBox(
                  'Status',
                  projectData['status'],
                  Icons.circle,
                  color: _canApply ? AppColors.accent : AppColors.textSecondary,
                ),
              ],
            ),

            SizedBox(height: 30),

            Text(
              'Project Description',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              projectData['desc'],
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
                height: 1.5,
              ),
            ),

            SizedBox(height: 24),
            Text(
              'Expected Deliverables',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Working prototype, source code, documentation, and a short demo presentation.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.5),
            ),

            SizedBox(height: 24),
            Text(
              'Timeline',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              projectData['duration'],
              style: TextStyle(color: AppColors.textSecondary),
            ),

            SizedBox(height: 30),

            Text(
              'Required Skills',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: (projectData['skills'] as List<String>)
                  .map(
                    (skill) => Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        skill,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),

            SizedBox(height: 40),

            if (_canApply)
              StudentGradientButton(
                label: 'Apply for this Project',
                icon: Icons.send_rounded,
                onPressed: () => _showApplyDialog(context),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.textSecondary.withValues(alpha: .28),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline, color: AppColors.textSecondary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        status.isEmpty || status.toLowerCase() == 'closed'
                            ? 'Applications are closed for this project.'
                            : 'Applications are not open for this project yet.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBox(
    String label,
    String value,
    IconData icon, {
    Color? color,
  }) {
    final iconColor = color ?? AppColors.textPrimary;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textPrimary.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 20),
          SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showApplyDialog(BuildContext context) {
    if (!_canApply) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Applications are closed for this project.'),
        ),
      );
      return;
    }

    final pageContext = context;
    final coverNote = TextEditingController();
    final service = StudentSupabaseService(
      StudentSessionScope.maybeOf(context)?.client,
    );
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Submit Proposal',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Write a short cover letter or upload your team resume.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              SizedBox(height: 16),

              Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: coverNote,
                  maxLines: 4,
                  style: TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Why are you a good fit for this project?',
                    hintStyle: TextStyle(color: AppColors.textSecondary),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                ),
              ),
              SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    pageContext,
                    MaterialPageRoute(builder: (_) => EditProfilePage()),
                  );
                },
                icon: Icon(Icons.attach_file, color: AppColors.accent),
                label: Text(
                  'Attach Resume / Portfolio',
                  style: TextStyle(color: AppColors.accent),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.accent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 14),
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
              SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!_canApply) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(pageContext).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Applications are closed for this project.',
                          ),
                        ),
                      );
                      return;
                    }

                    try {
                      await service.applyToProject(
                        projectId:
                            projectData['id']?.toString() ??
                            projectData['title'].toString(),
                        coverNote: coverNote.text.trim().isEmpty
                            ? 'Interested in contributing to this project.'
                            : coverNote.text.trim(),
                      );
                      await service.addReminder(
                        title: 'Follow up on application',
                        detail: projectData['title'].toString(),
                        kind: 'Form',
                      );
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Application submitted successfully.'),
                        ),
                      );
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Could not submit the application. Please retry.',
                            ),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Submit Application',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30),
            ],
          ),
        );
      },
    ).whenComplete(coverNote.dispose);
  }
}
