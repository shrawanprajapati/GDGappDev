import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../home/club_home_tab.dart';
import '../events/club_events_tab.dart';
import '../profile/club_profile_tab.dart';
import '../projects/club_projects_tab.dart';
import '../themes/club_theme_config.dart';
import '../club_editor.dart';
import '../../core/role_search_delegate.dart';
import '../../role_data/role_data.dart';

// ---------------------------------------------------
// OPTIONAL: keep ClubDrawer in this file or import it
// ---------------------------------------------------
class ClubDrawer extends StatelessWidget {
  const ClubDrawer({super.key, required this.addEvent});
  final VoidCallback addEvent;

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
              /* TODO: Open profile page */
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings, color: ClubColors.textPrimary),
            title: const Text(
              'Settings',
              style: TextStyle(color: ClubColors.textPrimary),
            ),
            onTap: () {
              /* TODO: Open settings page */
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: ClubColors.textPrimary),
            title: const Text(
              'Logout',
              style: TextStyle(color: ClubColors.textPrimary),
            ),
            onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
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
              /* TODO: Notification composer */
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
typedef _Assignment = ({String id, String name, String campus, PageKind kind});

class ClubDashboard extends StatefulWidget {
  const ClubDashboard({super.key, this.client});
  final SupabaseClient? client;

  @override
  State<ClubDashboard> createState() => _ClubDashboardState();
}

class _ClubDashboardState extends State<ClubDashboard> {
  int _currentIndex = 0;
  int _selected = 0;
  late Future<List<_Assignment>> pages = assignments();

  Future<List<_Assignment>> assignments() async {
    final client = widget.client;
    final uid = client?.auth.currentUser?.id;
    if (client == null || uid == null) return [];
    final result = <_Assignment>[];
    for (final kind in PageKind.values) {
      final relation = kind == PageKind.club
          ? 'councils(colleges(name))'
          : 'colleges(name)';
      final rows = await client
          .from(kind.assignments)
          .select('${kind.table}!inner(id,name,$relation)')
          .eq('user_id', uid);
      for (final row in rows) {
        final page = row[kind.table];
        final council = kind == PageKind.club ? page['councils'] : page;
        result.add((
          id: page['id'] as String,
          name: page['name'] as String,
          kind: kind,
          campus: council['colleges']['name'] as String,
        ));
      }
    }
    return result;
  }

  @override
  void didUpdateWidget(ClubDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.client != oldWidget.client) {
      _selected = 0;
      pages = assignments();
    }
  }

  Future<void> addEvent(_Assignment page) async {
    final client = widget.client!;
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

  Widget portal(List<_Assignment> pages) {
    final page = pages[_selected];
    final tabs = [
      ClubHomeTab(
        client: widget.client,
        id: page.id,
        kind: page.kind,
        campus: page.campus,
      ),
      ClubEventsTab(
        client: widget.client!,
        id: page.id,
        kind: page.kind,
        campus: page.campus,
        addEvent: () => addEvent(page),
      ),
      const ClubProjectsTab(),
      ClubProfileTab(
        client: widget.client,
        id: page.id,
        kind: page.kind,
        campus: page.campus,
      ),
    ];
    return Scaffold(
      backgroundColor: ClubColors.background,
      drawer: ClubDrawer(addEvent: () => addEvent(page)),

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
            value: _selected,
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
              if (i != null) setState(() => _selected = i);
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
      body: tabs[_currentIndex],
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
