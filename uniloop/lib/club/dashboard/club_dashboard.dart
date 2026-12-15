import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../home/club_home_tab.dart';
import '../events/club_events_tab.dart';
import '../profile/club_profile_tab.dart';
import '../projects/club_projects_tab.dart';
import '../club_editor.dart';
import '../club_access.dart';
import '../profile/club_settings_page.dart';
import '../themes/club_theme_config.dart';
import '../../core/role_search_delegate.dart';
import '../../role_data/role_data.dart';

// ---------------------------------------------------
// OPTIONAL: keep ClubDrawer in this file or import it
// ---------------------------------------------------
class ClubDrawer extends StatelessWidget {
  const ClubDrawer({super.key, required this.addEvent, required this.logout});
  final VoidCallback addEvent;
  final Future<void> Function() logout;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: ClubColors.surface,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: ClubColors.background),
            child: Text(
              'Club Menu',
              style: TextStyle(
                color: ClubColors.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person, color: ClubColors.textPrimary),
            title: const Text(
              'Profile',
              style: TextStyle(color: ClubColors.textPrimary),
            ),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profile is shown in the My Club tab.'),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings, color: ClubColors.textPrimary),
            title: const Text(
              'Settings',
              style: TextStyle(color: ClubColors.textPrimary),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ClubSettingsPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: ClubColors.textPrimary),
            title: const Text(
              'Logout',
              style: TextStyle(color: ClubColors.textPrimary),
            ),
            onTap: () async {
              Navigator.pop(context);
              await logout();
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.event, color: ClubColors.textPrimary),
            title: const Text(
              'Add Event',
              style: TextStyle(color: ClubColors.textPrimary),
            ),
            onTap: () {
              Navigator.pop(context);
              addEvent();
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.notifications,
              color: ClubColors.textPrimary,
            ),
            title: const Text(
              'Release Notification to Students',
              style: TextStyle(color: ClubColors.textPrimary),
            ),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Student notification composer is ready for live delivery.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------
// MAIN DASHBOARD (with Builder fix)
// ---------------------------------------------------
class ClubDashboard extends StatefulWidget {
  const ClubDashboard({super.key, this.client});
  final SupabaseClient? client;

  @override
  State<ClubDashboard> createState() => _ClubDashboardState();
}

class _ClubDashboardState extends State<ClubDashboard> {
  int _currentIndex = 0;
  int? _selected;
  late Future<List<ClubAssignment>> pages = assignments();

  Future<List<ClubAssignment>> assignments() async {
    final client = widget.client;
    if (client == null) return ClubAccess.demoAssignments();
    return ClubAccess.assignments(client);
  }

  @override
  void didUpdateWidget(ClubDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.client != oldWidget.client) {
      _selected = null;
      _currentIndex = 0;
      pages = assignments();
    }
  }

  Future<void> _logout() async {
    final client = widget.client;
    if (client == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demo preview has no active session.')),
        );
      }
      return;
    }
    try {
      await client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not sign out. Please retry.')),
        );
      }
    }
  }

  Future<void> addEvent(ClubAssignment page) async {
    final client = widget.client;
    if (client == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demo preview is read-only. Connect Supabase to edit.'),
        ),
      );
      return;
    }
    try {
      final row = await client
          .from(page.kind.table)
          .select()
          .eq('id', page.id)
          .single();
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ClubEditor(
            client: client,
            row: row,
            kind: page.kind,
            campus: page.campus,
            add: ClubAddition.event,
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open event editor. Try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    key: ObjectKey(pages),
    future: pages,
    builder: (context, snapshot) {
      final list = snapshot.data;
      if (list == null || list.isEmpty) {
        return Scaffold(
          appBar: AppBar(title: const Text('Club portal')),
          body: Center(
            child: snapshot.hasError
                ? TextButton(
                    onPressed: () => setState(() => pages = assignments()),
                    child: const Text('Could not load assignments · Retry'),
                  )
                : list == null
                ? const CircularProgressIndicator()
                : const Text('No club or council assigned to this account.'),
          ),
        );
      }
      return portal(list);
    },
  );

  Widget portal(List<ClubAssignment> pages) {
    final selected = _selected;
    final page = selected == null ? null : pages[selected];
    final tabs = [
      if (page == null)
        _ClubPagePicker(
          pages: pages,
          onSelected: (index) => setState(() {
            _selected = index;
            _currentIndex = 0;
          }),
        )
      else ...[
        ClubHomeTab(
          client: widget.client,
          localRow: page.localRow,
          id: page.id,
          kind: page.kind,
          campus: page.campus,
        ),
        ClubEventsTab(
          client: widget.client,
          localRow: page.localRow,
          id: page.id,
          kind: page.kind,
          campus: page.campus,
          addEvent: () => addEvent(page),
        ),
        ClubProjectsTab(
          client: widget.client,
          localRow: page.localRow,
          id: page.id,
          kind: page.kind,
          campus: page.campus,
        ),
        ClubProfileTab(
          client: widget.client,
          localRow: page.localRow,
          id: page.id,
          kind: page.kind,
          campus: page.campus,
        ),
      ],
    ];
    return Scaffold(
      backgroundColor: ClubColors.background,
      drawer: ClubDrawer(
        addEvent: page == null
            ? () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Choose a club first.')),
              )
            : () => addEvent(page),
        logout: _logout,
      ),

      appBar: AppBar(
        backgroundColor: ClubColors.background,
        elevation: 0,

        // ----- LEFT‑HAND MENU (opens drawer) -----
        leading: Builder(
          builder: (innerContext) => IconButton(
            icon: const Icon(Icons.menu, color: ClubColors.textPrimary),
            onPressed: () => Scaffold.of(innerContext).openDrawer(),
          ),
        ),

        // ----- TITLE -----
        title: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: selected,
            hint: const Text(
              'Choose a club or council',
              overflow: TextOverflow.ellipsis,
            ),
            isExpanded: true,
            dropdownColor: ClubColors.surface,
            style: const TextStyle(color: ClubColors.textPrimary, fontSize: 17),
            items: [
              for (final (i, option) in pages.indexed)
                DropdownMenuItem(
                  value: i,
                  child: Text(option.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (i) {
              setState(() => _selected = i);
            },
          ),
        ),

        // ----- RIGHT‑HAND ACTIONS (search) -----
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: ClubColors.textPrimary),
            onPressed: () => _showSearch(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: page == null ? tabs.first : tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        backgroundColor: ClubColors.surface,
        selectedItemColor: ClubColors.accent,
        unselectedItemColor: ClubColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Events'),
          BottomNavigationBarItem(icon: Icon(Icons.work), label: 'Projects'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'My Club'),
        ],
      ),
    );
  }

  void _showSearch(BuildContext context) {
    showSearch(
      context: context,
      delegate: RoleSearchDelegate(
        roleName: 'Club',
        items: RoleMockData.clubItems, // <-- role‑specific data
      ),
    );
  }
}

class _ClubPagePicker extends StatelessWidget {
  const _ClubPagePicker({required this.pages, required this.onSelected});
  final List<ClubAssignment> pages;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
    children: [
      const Text(
        'Your club pages',
        style: TextStyle(
          color: ClubColors.textPrimary,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 8),
      const Text(
        'Choose a page to manage. Each club has its own events, projects, team and theme.',
        style: TextStyle(color: ClubColors.textSecondary, height: 1.4),
      ),
      const SizedBox(height: 22),
      ...pages.indexed.map(
        (entry) => Card(
          color: ClubColors.surface,
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: Icon(
              entry.$2.kind == PageKind.council
                  ? Icons.account_balance_outlined
                  : Icons.groups_outlined,
              color: ClubColors.accent,
            ),
            title: Text(
              entry.$2.name,
              style: const TextStyle(
                color: ClubColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              entry.$2.kind == PageKind.council ? 'Council page' : 'Club page',
              style: const TextStyle(color: ClubColors.textSecondary),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: ClubColors.textSecondary,
            ),
            onTap: () => onSelected(entry.$1),
          ),
        ),
      ),
    ],
  );
}
