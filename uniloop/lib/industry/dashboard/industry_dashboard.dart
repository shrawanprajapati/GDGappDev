import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/data/mock_store.dart';
import '../post_project/post_project_page.dart';
import '../hiring_pipeline.dart';
import '../review_applicants.dart';

class IndustryDashboard extends StatefulWidget {
  const IndustryDashboard({super.key});

  @override
  State<IndustryDashboard> createState() => _IndustryDashboardState();
}

class _IndustryDashboardState extends State<IndustryDashboard> {
  int _currentIndex = 0;
  String _companyName = 'Acme Labs';
  String _industry = 'Technology & Innovation';
  String _email = 'partnerships@acmelabs.example';
  String _phone = '+91 98765 43210';
  String _location = 'Bengaluru, India';
  String _website = 'www.acmelabs.example';

  final List<Map<String, dynamic>> _projects = [
    {
      'title': 'Campus Mobility Platform',
      'description':
          'Build a live shuttle tracking experience for university students.',
      'skills': ['Flutter', 'Maps', 'Firebase'],
      'budget': '₹80,000',
      'timeline': '8 weeks',
      'applicants': 18,
      'status': 'Active',
    },
    {
      'title': 'AI Resume Coach',
      'description':
          'Create an AI-assisted resume feedback workflow for graduating students.',
      'skills': ['Python', 'NLP', 'UX Research'],
      'budget': '₹60,000',
      'timeline': '6 weeks',
      'applicants': 11,
      'status': 'Reviewing',
    },
  ];

  final List<Map<String, String>> _activities = [
    {
      'title': 'New application received',
      'subtitle': 'Campus Mobility Platform · 12 min ago',
    },
    {
      'title': 'Project moved to reviewing',
      'subtitle': 'AI Resume Coach · Yesterday',
    },
    {
      'title': 'Shortlisted student replied',
      'subtitle': 'Priya Sharma · 2 days ago',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [_buildHome(), _buildProjects(), _buildProfile()];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          _currentIndex == 0
              ? 'Industry Portal'
              : _currentIndex == 1
              ? 'Your Projects'
              : 'Company Profile',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _showNotifications,
            icon: Icon(Icons.notifications_none, color: AppColors.textPrimary),
          ),
        ],
      ),
      body: SafeArea(child: pages[_currentIndex]),
      floatingActionButton: _currentIndex == 1
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textPrimary,
              onPressed: _openPostProject,
              icon: Icon(Icons.add),
              label: Text('Post Project'),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.work_outline),
            activeIcon: Icon(Icons.work),
            label: 'Projects',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.business_outlined),
            activeIcon: Icon(Icons.business),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildHome() => ListView(
    padding: EdgeInsets.all(20),
    children: [
      Text(
        'Good morning, $_companyName',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      SizedBox(height: 6),
      Text(
        'Track your university partnerships at a glance.',
        style: TextStyle(color: AppColors.textSecondary),
      ),
      SizedBox(height: 24),
      Row(
        children: [
          _statCard(
            'Active Projects',
            '${_projects.where((p) => p['status'] == 'Active').length}',
            Icons.rocket_launch_outlined,
          ),
          SizedBox(width: 12),
          _statCard('Total Applicants', '29', Icons.groups_outlined),
        ],
      ),
      SizedBox(height: 28),
      _sectionTitle('Recent Activity'),
      SizedBox(height: 12),
      ..._activities.map((activity) => _activityTile(activity)),
      SizedBox(height: 20),
      _sectionTitle('Quick Actions'),
      SizedBox(height: 12),
      _actionTile(
        Icons.add_circle_outline,
        'Post a new project',
        'Find talented university teams',
        _openPostProject,
      ),
      _actionTile(
        Icons.people_outline,
        'Review applicants',
        'Continue where you left off',
        () => setState(() => _currentIndex = 1),
      ),
      _actionTile(
        Icons.account_tree_outlined,
        'Hiring pipeline',
        'Move candidates through your hiring stages',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => HiringPipelinePage()),
        ),
      ),
    ],
  );

  Widget _buildProjects() => ListView(
    padding: EdgeInsets.fromLTRB(20, 8, 20, 100),
    children: [
      Text(
        'Manage opportunities and review student applications.',
        style: TextStyle(color: AppColors.textSecondary),
      ),
      SizedBox(height: 18),
      ..._projects.asMap().entries.map(
        (entry) => _projectCard(entry.value, entry.key),
      ),
    ],
  );

  Widget _buildProfile() => ListView(
    padding: EdgeInsets.all(20),
    children: [
      Center(
        child: CircleAvatar(
          radius: 38,
          backgroundColor: AppColors.primary,
          child: Icon(Icons.business, color: AppColors.textPrimary, size: 34),
        ),
      ),
      SizedBox(height: 14),
      Center(
        child: Text(
          _companyName,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      Center(
        child: Text(
          _industry,
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ),
      SizedBox(height: 28),
      _profileRow(Icons.email_outlined, 'Email', _email),
      _profileRow(Icons.phone_outlined, 'Phone', _phone),
      _profileRow(Icons.location_on_outlined, 'Location', _location),
      _profileRow(Icons.language_outlined, 'Website', _website),
      SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: _showCompanyEditor,
        icon: Icon(Icons.edit_outlined),
        label: Text('Edit Company Details'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.accent,
          side: BorderSide(color: AppColors.accent),
          padding: EdgeInsets.all(15),
        ),
      ),
    ],
  );

  void _showNotifications() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Notifications',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            for (final activity in _activities)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.notifications_none,
                  color: AppColors.accent,
                ),
                title: Text(
                  activity['title'] ?? '',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
                subtitle: Text(
                  activity['subtitle'] ?? '',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCompanyEditor() async {
    final name = TextEditingController(text: _companyName);
    final industry = TextEditingController(text: _industry);
    final email = TextEditingController(text: _email);
    final phone = TextEditingController(text: _phone);
    final location = TextEditingController(text: _location);
    final website = TextEditingController(text: _website);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Edit company details',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _editorField(name, 'Company name'),
              _editorField(industry, 'Industry'),
              _editorField(email, 'Email'),
              _editorField(phone, 'Phone'),
              _editorField(location, 'Location'),
              _editorField(website, 'Website'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (saved == true) {
      setState(() {
        _companyName = name.text.trim().isEmpty
            ? _companyName
            : name.text.trim();
        _industry = industry.text.trim().isEmpty
            ? _industry
            : industry.text.trim();
        _email = email.text.trim().isEmpty ? _email : email.text.trim();
        _phone = phone.text.trim().isEmpty ? _phone : phone.text.trim();
        _location = location.text.trim().isEmpty
            ? _location
            : location.text.trim();
        _website = website.text.trim().isEmpty ? _website : website.text.trim();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Company details updated for this session.'),
        ),
      );
    }
    name.dispose();
    industry.dispose();
    email.dispose();
    phone.dispose();
    location.dispose();
    website.dispose();
  }

  Widget _editorField(TextEditingController controller, String label) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: controller,
          style: TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );

  Widget _statCard(String label, String value, IconData icon) => Expanded(
    child: Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.accent),
          SizedBox(height: 16),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    ),
  );

  Widget _sectionTitle(String title) => Text(
    title,
    style: TextStyle(
      color: AppColors.textPrimary,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
  );

  Widget _activityTile(Map<String, String> activity) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(
      backgroundColor: AppColors.surface,
      child: Icon(Icons.bolt, color: AppColors.accent),
    ),
    title: Text(
      activity['title']!,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    ),
    subtitle: Text(
      activity['subtitle']!,
      style: TextStyle(color: AppColors.textSecondary),
    ),
  );

  Widget _actionTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) => Card(
    color: AppColors.surface,
    margin: EdgeInsets.only(bottom: 10),
    child: ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.accent),
      title: Text(
        title,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: AppColors.textSecondary),
      ),
      trailing: Icon(Icons.chevron_right, color: AppColors.textSecondary),
    ),
  );

  Widget _projectCard(Map<String, dynamic> project, int index) => Card(
    color: AppColors.surface,
    margin: EdgeInsets.only(bottom: 14),
    child: InkWell(
      onTap: () => _showApplicants(project),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    project['title'],
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _statusChip(project['status']),
              ],
            ),
            SizedBox(height: 8),
            Text(
              project['description'],
              style: TextStyle(color: AppColors.textSecondary),
            ),
            SizedBox(height: 14),
            Wrap(
              spacing: 6,
              children: (project['skills'] as List<String>)
                  .map(
                    (skill) => Chip(
                      label: Text(
                        skill,
                        style: TextStyle(color: AppColors.accent, fontSize: 11),
                      ),
                      backgroundColor: AppColors.background,
                      side: BorderSide.none,
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
            Divider(color: AppColors.background),
            Row(
              children: [
                Icon(
                  Icons.payments_outlined,
                  size: 17,
                  color: AppColors.accent,
                ),
                SizedBox(width: 5),
                Text(
                  project['budget'],
                  style: TextStyle(color: AppColors.textPrimary),
                ),
                SizedBox(width: 18),
                Icon(
                  Icons.schedule_outlined,
                  size: 17,
                  color: AppColors.accent,
                ),
                SizedBox(width: 5),
                Text(
                  project['timeline'],
                  style: TextStyle(color: AppColors.textPrimary),
                ),
                Spacer(),
                Text(
                  '${project['applicants']} applicants',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _statusChip(String status) => Container(
    padding: EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: AppColors.accent.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      status,
      style: TextStyle(
        color: AppColors.accent,
        fontSize: 11,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  Widget _profileRow(IconData icon, String label, String value) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: AppColors.accent),
    title: Text(
      label,
      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
    ),
    subtitle: Text(
      value,
      style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
    ),
  );

  void _openPostProject() async {
    final project = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => PostProjectPage()),
    );
    if (project != null) {
      final projectWithId = {
        ...project,
        'id': DateTime.now().microsecondsSinceEpoch.toString(),
        'postedBy': 'Acme Labs',
        'domain': 'Industry',
        'status': 'Open',
      };
      MockStore.instance.addProject(projectWithId);
      setState(() => _projects.insert(0, projectWithId));
    }
  }

  void _showApplicants(Map<String, dynamic> project) {
    final applicants = [
      {
        'name': 'Aarav Mehta',
        'course': 'B.Tech Computer Science',
        'skills': 'Flutter · Firebase',
      },
      {
        'name': 'Priya Sharma',
        'course': 'B.Des Interaction Design',
        'skills': 'UX Research · Figma',
      },
      {
        'name': 'Rohan Iyer',
        'course': 'B.Tech Information Science',
        'skills': 'Dart · Maps API',
      },
    ];
    showApplicantReviewSheet(context, applicants, project['title']);
  }
}

class _ApplicantsSheet extends StatefulWidget {
  const _ApplicantsSheet({required this.project, required this.applicants});
  final Map<String, dynamic> project;
  final List<Map<String, String>> applicants;
  @override
  State<_ApplicantsSheet> createState() => _ApplicantsSheetState();
}

class _ApplicantsSheetState extends State<_ApplicantsSheet> {
  final Map<String, String> _decisions = {};
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Applicants · ${widget.project['title']}',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close, color: AppColors.textSecondary),
              ),
            ],
          ),
          SizedBox(height: 8),
          ...widget.applicants.map(_applicantTile),
        ],
      ),
    ),
  );

  Widget _applicantTile(Map<String, String> applicant) {
    final decision = _decisions[applicant['name']];
    return Card(
      color: AppColors.background,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              applicant['name']!,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              applicant['course']!,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            Text(
              applicant['skills']!,
              style: TextStyle(color: AppColors.accent, fontSize: 12),
            ),
            SizedBox(height: 8),
            if (decision == null)
              Row(
                children: [
                  _decisionButton(
                    'Accept',
                    AppColors.accent,
                    applicant['name']!,
                  ),
                  _decisionButton(
                    'Shortlist',
                    AppColors.primary,
                    applicant['name']!,
                  ),
                  _decisionButton(
                    'Decline',
                    AppColors.textSecondary,
                    applicant['name']!,
                  ),
                ],
              )
            else
              Text(
                decision,
                style: TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _decisionButton(String label, Color color, String name) => Expanded(
    child: Padding(
      padding: EdgeInsets.only(right: 6),
      child: OutlinedButton(
        onPressed: () => setState(() => _decisions[name] = label),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
          padding: EdgeInsets.symmetric(vertical: 8),
        ),
        child: Text(label, style: TextStyle(fontSize: 11)),
      ),
    ),
  );
}
