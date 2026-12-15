import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import 'create_team_sheet.dart'; // 👈 Import add kiya
import 'team_profile.dart';
import '../../core/data/mock_store.dart';
import '../data/student_supabase_service.dart';
import '../student_ui.dart';

class StudentTeamsTab extends StatefulWidget {
  const StudentTeamsTab({super.key});

  @override
  State<StudentTeamsTab> createState() => _StudentTeamsTabState();
}

class _StudentTeamsTabState extends State<StudentTeamsTab> {
  late StudentSupabaseService service;
  bool loaded = false;
  List<Map<String, dynamic>> allTeams = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loaded) return;
    loaded = true;
    service = StudentSupabaseService(
      StudentSessionScope.maybeOf(context)?.client,
    );
    _loadTeams();
  }

  Future<void> _loadTeams() async {
    final teams = await service.teams();
    if (mounted) setState(() => allTeams = teams);
  }

  List<String> get studentSkills => List<String>.from(
    MockStore.instance.currentUser?['skills'] ?? const <String>[],
  );

  String get studentDept =>
      MockStore.instance.currentUser?['branch']?.toString() ??
      'Department not added';

  String get studentYear =>
      MockStore.instance.currentUser?['batch']?.toString() ?? 'Year not added';

  Map<String, dynamic>? _myTeam() {
    final id = service.userId;
    for (final team in allTeams) {
      if (team['created_by'] == id) return team;
      final members = team['members'];
      if (id != null && members is List && members.contains(id)) return team;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final myTeam = _myTeam();
    final recommendedTeams = allTeams.where((team) {
      final skills = List<String>.from(team['skills'] ?? const <String>[]);
      return skills.any((skill) => studentSkills.contains(skill));
    }).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StudentHeroCard(
            eyebrow: 'STUDENT TEAMS',
            title: 'The right people change the project.',
            subtitle: 'Find collaborators who complement the way you build.',
            image: 'assets/student/student_teams_hero.png',
            icon: Icons.groups_2_outlined,
          ),
          SizedBox(height: 22),
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Project Teams',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  // 👈 Bottom Sheet call kiya
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: AppColors.surface,
                    isScrollControlled: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    builder: (context) => CreateTeamSheet(),
                  ).whenComplete(_loadTeams);
                },
                icon: Icon(Icons.add, size: 18, color: Colors.white),
                label: Text('Create'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Find teams matching your skills, or build your own.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),

          SizedBox(height: 30),

          // 1. My Teams Section
          Text(
            'My Teams',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 12),

          if (myTeam == null) _emptyTeamState() else _myTeamCard(myTeam),

          SizedBox(height: 30),

          // 2. Discover Teams
          Text(
            'Recommended Teams (Skill Match)',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Teams looking for members with your skills.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          SizedBox(height: 16),

          if (recommendedTeams.isEmpty)
            Center(
              child: Text(
                "No matching teams found right now.",
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...recommendedTeams.map(
              (team) => Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: _buildTeamDiscoverCard(
                  title: '${team['name'] ?? 'Student team'}',
                  project:
                      '${team['project'] ?? team['project_name'] ?? 'Campus project'}',
                  members: _memberLabel(team['members']),
                  skills: List<String>.from(team['skills'] ?? const <String>[]),
                  tags: [
                    '${team['dept'] ?? 'Any department'}',
                    '${team['year'] ?? 'Open to students'}',
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
      ),
    );
  }

  String _memberLabel(dynamic value) {
    if (value is List) return '${value.length} Members';
    final text = '${value ?? '0/4'}';
    return text.contains('Member') ? text : '$text Members';
  }

  Widget _emptyTeamState() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        Icon(Icons.groups_outlined, size: 42, color: AppColors.textSecondary),
        const SizedBox(height: 10),
        Text(
          'You are not part of a team yet.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ],
    ),
  );

  Widget _myTeamCard(Map<String, dynamic> team) {
    final teamId = team['id']?.toString();
    final teamName = team['name']?.toString() ?? 'My team';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  teamName,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (teamId != null)
                TextButton.icon(
                  onPressed: () => _showInviteDialog(teamId, teamName),
                  icon: const Icon(Icons.person_add_alt_1, size: 16),
                  label: const Text('Invite'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.accent,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${_memberLabel(team['members'])} · Team owner',
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [_buildTag(studentDept), _buildTag(studentYear)],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TeamProfilePage(team: team)),
              ),
              icon: const Icon(Icons.groups_outlined),
              label: const Text('View Team Profile'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.accent,
                side: BorderSide(color: AppColors.accent),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showInviteDialog(String teamId, String teamName) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Invite Student',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: controller,
          style: TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'student@university.edu',
            hintStyle: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              try {
                await service.inviteToTeam(
                  teamId: teamId,
                  email: controller.text.trim(),
                );
                if (!mounted || !dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Invite sent to ${controller.text.trim()} for $teamName',
                    ),
                  ),
                );
              } catch (_) {
                if (mounted && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Could not send the invite. Please retry.'),
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textPrimary,
            ),
            child: Text('Send Invite'),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }

  Widget _buildTeamDiscoverCard({
    required String title,
    required String project,
    required String members,
    required List<String> skills,
    required List<String> tags,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.textPrimary.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Project: $project',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 8),

                Row(
                  children: [
                    Icon(Icons.people, size: 14, color: AppColors.accent),
                    SizedBox(width: 4),
                    Text(
                      members,
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 12),
                    ...tags.map(
                      (t) => Padding(
                        padding: EdgeInsets.only(right: 8.0),
                        child: _buildTag(t),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),

                Wrap(
                  spacing: 6,
                  children: skills.map((skill) {
                    final isMatch = studentSkills.contains(skill);
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isMatch
                            ? AppColors.accent.withValues(alpha: 0.15)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: isMatch
                              ? AppColors.accent.withValues(alpha: 0.5)
                              : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        skill,
                        style: TextStyle(
                          color: isMatch
                              ? AppColors.accent
                              : AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: isMatch
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          SizedBox(width: 10),
          ElevatedButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Join request sent to $title.')),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: Text('Join'),
          ),
        ],
      ),
    );
  }
}
