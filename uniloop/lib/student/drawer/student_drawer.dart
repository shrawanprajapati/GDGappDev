import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

// Common Pages
import '../../common/settings_page.dart';
import '../../common/terms_page.dart';

// Profile & Projects
import '../profile/profile_page.dart';
import '../profile/profile_files.dart';
import '../projects/find_project_page.dart';
import '../workspace/my_projects_page.dart';

// Clubs
import '../council_clubs_page.dart';
import '../../club/gdg_live.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Alumni & Misc
import '../alumni/alumni_list_page.dart';
import '../misc/alumni_talks_page.dart';
import '../misc/internship_page.dart';
import '../misc/companies_page.dart';
import '../misc/scholarship_page.dart';
import '../misc/campus_map_page.dart';
import '../misc/reminders_page.dart';
import '../../common/logout_dialog.dart';
import '../../core/data/mock_store.dart';

class StudentDrawer extends StatelessWidget {
  const StudentDrawer({super.key, this.signOut});
  final VoidCallback? signOut;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MockStore.instance,
      builder: (context, _) {
        final student = MockStore.instance.currentUser;
        return Drawer(
          backgroundColor: AppColors.surface,
          child: SafeArea(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
              children: [
                // 1. Header
                Row(
                  children: [
                    ProfileAvatar(files: student?['files'], size: 60),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student?['name'] ?? 'Student',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            student?['bio'] ?? 'Student at IIT Indore',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),
                Divider(
                  color: AppColors.textPrimary.withValues(alpha: 0.12),
                  thickness: 1,
                ),

                // 2. Main Options
                _drawerItem(
                  context,
                  Icons.person_outline,
                  'Profile',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProfilePage()),
                    );
                  },
                ),
                _drawerItem(
                  context,
                  Icons.work_outline,
                  'Find Project',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FindProjectPage(),
                      ),
                    );
                  },
                ),
                _drawerItem(
                  context,
                  Icons.assignment_outlined,
                  'My Projects',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => MyProjectsPage()),
                    );
                  },
                ),
                _drawerItem(
                  context,
                  Icons.class_outlined,
                  'Reminder (classroom type)',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => RemindersPage()),
                    );
                  },
                ),
                _drawerItem(
                  context,
                  Icons.map_outlined,
                  'Campus Map',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CampusMapPage()),
                    );
                  },
                ),

                Divider(
                  color: AppColors.textPrimary.withValues(alpha: 0.12),
                  thickness: 1,
                  height: 30,
                ),

                // 3. College Clubs
                _drawerHeader('Know your College clubs'),
                _technicalCouncil(
                  context,
                  student?['campusClient'],
                  Icons.computer,
                  Colors.blueAccent,
                  [
                    {
                      'id': 'gdg',
                      'name': 'GDG - Google Developer Group',
                      'icon': Icons.developer_board,
                      'desc': 'Build, learn, and grow with Google tech.',
                    },
                    {
                      'name': 'Programming Club',
                      'icon': Icons.code,
                      'desc': 'Competitive coding & dev.',
                    },
                    {
                      'name': 'Robotics Club',
                      'icon': Icons.smart_toy,
                      'desc': 'Hardware & automation.',
                    },
                    {
                      'name': 'Astronomy Club',
                      'icon': Icons.public,
                      'desc': 'Space & stargazing.',
                    },
                  ],
                ),
                _buildCouncilItem(
                  context,
                  'Cultural Club',
                  Icons.music_note,
                  Colors.pinkAccent,
                  [
                    {
                      'name': 'Music Club',
                      'icon': Icons.piano,
                      'desc': 'Singing & instruments.',
                    },
                    {
                      'name': 'Dance Club',
                      'icon': Icons.directions_run,
                      'desc': 'Choreography & street dance.',
                    },
                    {
                      'name': 'Drama Club',
                      'icon': Icons.theater_comedy,
                      'desc': 'Acting & theatre.',
                    },
                  ],
                ),
                _buildCouncilItem(
                  context,
                  'Sports',
                  Icons.sports_soccer,
                  Colors.greenAccent,
                  [
                    {
                      'name': 'Cricket Team',
                      'icon': Icons.sports_cricket,
                      'desc': 'Institute cricket team.',
                    },
                    {
                      'name': 'Football Team',
                      'icon': Icons.sports_soccer,
                      'desc': 'Institute football team.',
                    },
                    {
                      'name': 'Athletics Team',
                      'icon': Icons.directions_run,
                      'desc': 'Track & field events.',
                    },
                  ],
                ),
                _buildCouncilItem(
                  context,
                  'Association',
                  Icons.groups,
                  Colors.orangeAccent,
                  [
                    {
                      'name': 'Alumni Connect',
                      'icon': Icons.people,
                      'desc': 'Networking with alumni.',
                    },
                    {
                      'name': 'Counselling Cell',
                      'icon': Icons.psychology,
                      'desc': 'Mental health support.',
                    },
                  ],
                ),

                Divider(
                  color: AppColors.textPrimary.withValues(alpha: 0.12),
                  thickness: 1,
                  height: 30,
                ),

                // 4. Connect Alumni
                _drawerHeader('Connect Alumni'),
                _drawerItem(
                  context,
                  Icons.mic_none_outlined,
                  'Talks',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AlumniTalksPage(),
                      ),
                    );
                  },
                ),
                _drawerItem(
                  context,
                  Icons.people_outline,
                  'Know our Alumni',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AlumniListPage()),
                    );
                  },
                ),
                _drawerItem(
                  context,
                  Icons.handshake_outlined,
                  'Request for Guidance',
                  onTap: () =>
                      _showComingSoon(context, 'Alumni guidance requests'),
                ),
                _drawerItem(
                  context,
                  Icons.work_history_outlined,
                  'Internship',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => InternshipPage()),
                    );
                  },
                ),

                Divider(
                  color: AppColors.textPrimary.withValues(alpha: 0.12),
                  thickness: 1,
                  height: 30,
                ),

                // 5. Placement
                _drawerHeader('Placement'),
                _drawerItem(
                  context,
                  Icons.business_outlined,
                  'Know different companies',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CompaniesPage()),
                    );
                  },
                ),
                _drawerItem(
                  context,
                  Icons.school_outlined,
                  'Scholarship',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ScholarshipPage(),
                      ),
                    );
                  },
                ),

                Divider(
                  color: AppColors.textPrimary.withValues(alpha: 0.12),
                  thickness: 1,
                  height: 30,
                ),

                // 6. Others (Common)
                _drawerItem(
                  context,
                  Icons.storefront_outlined,
                  'UniLoop MarketPlace',
                  onTap: () => _showComingSoon(context, 'UniLoop Marketplace'),
                ),
                _drawerItem(
                  context,
                  Icons.settings_outlined,
                  'Settings',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SettingsPage(signOut: signOut),
                      ),
                    );
                  },
                ),
                _drawerItem(
                  context,
                  Icons.logout,
                  'Logout',
                  onTap: () {
                    Navigator.pop(context);
                    LogoutDialog.show(context, signOut: signOut);
                  },
                ),
                _drawerItem(
                  context,
                  Icons.description_outlined,
                  'Terms and conditions',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => TermsPage()),
                    );
                  },
                ),

                SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _drawerHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Icon(Icons.chevron_right, color: AppColors.accent, size: 20),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    Navigator.pop(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$feature will be available soon.')));
  }

  Widget _drawerItem(
    BuildContext context,
    IconData icon,
    String title, {
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
      leading: Icon(icon, color: AppColors.textSecondary, size: 22),
      title: Text(
        title,
        style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
      ),
      onTap: onTap ?? () {},
    );
  }

  Widget _technicalCouncil(
    BuildContext context,
    SupabaseClient? client,
    IconData icon,
    Color color,
    List<Map<String, dynamic>> clubs,
  ) {
    if (client == null)
      return _buildCouncilItem(context, 'Technical Club', icon, color, clubs);
    return StreamBuilder(
      stream: client
          .from('councils')
          .stream(primaryKey: ['id'])
          .eq('id', technicalId),
      builder: (context, snapshot) {
        final rows = snapshot.data;
        if (rows == null || rows.isEmpty) {
          return ListTile(
            leading: Icon(icon),
            title: Text(
              snapshot.hasError ? 'Council unavailable' : 'Technical Council',
            ),
          );
        }
        return _buildCouncilItem(
          context,
          rows.first['name'],
          icon,
          color,
          clubs,
        );
      },
    );
  }

  Widget _buildCouncilItem(
    BuildContext context,
    String name,
    IconData icon,
    Color color,
    List<Map<String, dynamic>> clubs,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
      leading: Icon(icon, color: color, size: 22),
      title: Text(
        name,
        style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
      ),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CouncilClubsPage(
              client: MockStore.instance.currentUser?['campusClient'],
              councilName: name,
              clubs: clubs,
              themeColor: color,
            ),
          ),
        );
      },
    );
  }
}
