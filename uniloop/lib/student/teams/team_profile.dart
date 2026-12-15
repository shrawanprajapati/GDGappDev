import 'package:flutter/material.dart';

import '../../core/app_colors.dart';

class TeamProfilePage extends StatefulWidget {
  const TeamProfilePage({super.key, this.team});
  final Map<String, dynamic>? team;

  @override
  State<TeamProfilePage> createState() => _TeamProfilePageState();
}

class _TeamProfilePageState extends State<TeamProfilePage> {
  @override
  Widget build(BuildContext context) {
    final team = widget.team ?? const <String, dynamic>{};
    final teamName = team['name']?.toString() ?? 'Team profile';
    final projectName =
        team['project']?.toString() ?? team['project_name']?.toString();
    final skills = List<String>.from(team['skills'] ?? const <String>[]);
    final members = _members(team['members']);
    final pastProjects = _pastProjects(team['past_projects']);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Team Profile',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: AppColors.primary,
            child: Icon(Icons.groups, color: AppColors.textPrimary, size: 36),
          ),
          SizedBox(height: 14),
          Center(
            child: Text(
              teamName,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Center(
            child: Text(
              'Building solutions that matter',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          SizedBox(height: 28),
          _section(
            'Combined Skills',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: skills
                  .map(
                    (skill) => Chip(
                      label: Text(
                        skill,
                        style: TextStyle(color: AppColors.accent),
                      ),
                      backgroundColor: AppColors.surface,
                      side: BorderSide.none,
                    ),
                  )
                  .toList(),
            ),
          ),
          _section(
            'Members',
            members.isEmpty
                ? _emptyText('No team members are available yet.')
                : Column(
                    children: [
                      for (final member in members)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: AppColors.surface,
                            child: Icon(Icons.person, color: AppColors.accent),
                          ),
                          title: Text(
                            member['name']!,
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                          subtitle: Text(
                            member['role']!,
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                    ],
                  ),
          ),
          _section(
            'Past Projects',
            projectName == null && pastProjects.isEmpty
                ? _emptyText('No past projects added yet.')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (projectName != null) _projectText(projectName),
                      for (final project in pastProjects) _projectText(project),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, Widget child) => Padding(
    padding: EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColors.accent,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 10),
        child,
      ],
    ),
  );

  List<Map<String, String>> _members(dynamic value) {
    if (value is! List) return const [];
    return [
      for (var index = 0; index < value.length; index++)
        {
          'name': value[index] is Map
              ? '${(value[index] as Map)['name'] ?? 'Member ${index + 1}'}'
              : 'Member ${index + 1}',
          'role': value[index] is Map
              ? '${(value[index] as Map)['role'] ?? 'Team member'}'
              : 'Team member',
        },
    ];
  }

  List<String> _pastProjects(dynamic value) {
    if (value is! List) return const [];
    return [for (final item in value) item.toString()];
  }

  Widget _projectText(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      title,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _emptyText(String message) =>
      Text(message, style: TextStyle(color: AppColors.textSecondary));
}
