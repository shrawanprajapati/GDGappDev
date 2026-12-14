import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../club_theme_config.dart';
import 'gdg_colors.dart';
import '../club_style.dart';

class GdgClubPage extends StatelessWidget {
  const GdgClubPage({
    super.key,
    required this.data,
    this.onEdit,
    this.onAddEvent,
    this.onAddMember,
    this.onRefresh,
    this.preview = false,
  });
  final ClubPageData data;
  final VoidCallback? onEdit;
  final VoidCallback? onAddEvent;
  final VoidCallback? onAddMember;
  final VoidCallback? onRefresh;
  final bool preview;

  @override
  Widget build(BuildContext context) => _GdgContent(
    key: ValueKey(data.clubId),
    page: this,
    palette: GdgPalette(
      Theme.of(context).brightness == Brightness.dark,
      tint: data.style == ClubStyle.pixel ? null : data.style.color,
    ),
  );
}

enum _PageView { admin, student }

class _GdgContent extends StatefulWidget {
  const _GdgContent({super.key, required this.page, required this.palette});
  final GdgClubPage page;
  final GdgPalette palette;

  @override
  State<_GdgContent> createState() => _GdgContentState();
}

class _GdgContentState extends State<_GdgContent> {
  // Keep the choice local to this page in this tab. Live rows can change
  // while the admin is observing the published student view.
  _PageView view = _PageView.admin;
  GdgClubPage get page => widget.page;
  GdgPalette get palette => widget.palette;
  ClubPageData get data => page.data;
  ClubStyle get style => data.style;
  bool get pixel => style == ClubStyle.pixel;
  String get title => data.clubId == gdgId ? 'GDG' : data.clubName;
  Color get accent => pixel ? GdgColors.blue : ink(style.color);
  Color ink(Color color) => pixel
      ? palette.ink(color)
      : palette.dark
      ? Color.lerp(style.color, style.detail, .86)!
      : style.color;
  Color tone(Color color) => pixel ? color : accent;
  Color swatch(int i) => pixel ? GdgColors.googleColors[i % 4] : accent;
  double get radius => pixel ? 4 : style.radius;

  Widget _viewSwitch() => FittedBox(
    fit: BoxFit.scaleDown,
    child: SegmentedButton<_PageView>(
      segments: const [
        ButtonSegment(
          value: _PageView.admin,
          icon: Icon(Icons.tune_rounded, size: 18),
          label: Text('Admin view'),
        ),
        ButtonSegment(
          value: _PageView.student,
          icon: Icon(Icons.school_outlined, size: 18),
          label: Text('Student view'),
        ),
      ],
      showSelectedIcon: false,
      selected: {view},
      onSelectionChanged: (selection) =>
          setState(() => view = selection.single),
      style: SegmentedButton.styleFrom(
        backgroundColor: palette.surface,
        foregroundColor: palette.textSecondary,
        selectedBackgroundColor: ink(GdgColors.blue).withValues(alpha: .14),
        selectedForegroundColor: ink(GdgColors.blue),
        side: BorderSide(color: palette.cardBorder),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final onRefresh = page.onRefresh;
    final preview = page.preview;
    final canSwitch = !preview && page.onEdit != null;
    final onEdit = canSwitch && view == _PageView.admin ? page.onEdit : null;
    final inlineSwitch =
        MediaQuery.sizeOf(context).width >= 720 &&
        MediaQuery.textScalerOf(context).scale(13) <= 17;
    final upcoming = data.events.where((event) => event.isUpcoming).toList();
    final featured = upcoming.isEmpty
        ? _emptyEvent()
        : _buildFeaturedEvent(context, upcoming.first);
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: palette.surface,
              foregroundColor: palette.textPrimary,
              surfaceTintColor: Colors.transparent,
              bottom: canSwitch && !inlineSwitch
                  ? PreferredSize(
                      preferredSize: const Size.fromHeight(56),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                        child: _viewSwitch(),
                      ),
                    )
                  : null,
              title: Text(
                preview
                    ? 'Page preview'
                    : data.clubId == gdgId
                    ? title
                    : 'Clubs & councils',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              actions: [
                if (onRefresh != null)
                  IconButton(
                    tooltip: 'Refresh',
                    onPressed: onRefresh,
                    icon: Icon(Icons.refresh, color: palette.textPrimary),
                  ),
                if (onEdit != null)
                  IconButton(
                    tooltip: 'Edit $title',
                    onPressed: onEdit,
                    icon: Icon(Icons.edit_outlined, color: accent),
                  ),
                if (canSwitch && inlineSwitch)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: _viewSwitch(),
                  ),
              ],
            ),
            SliverToBoxAdapter(child: _buildHero()),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: LayoutBuilder(
                    builder: (context, box) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (upcoming.isEmpty) ...[
                          _buildAbout(),
                          featured,
                        ] else if (box.maxWidth >= 900)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 6, child: featured),
                              Expanded(flex: 5, child: _buildAbout()),
                            ],
                          )
                        else ...[
                          featured,
                          _buildAbout(),
                        ],
                        if (upcoming.length > 1)
                          _buildUpcomingEvents(context, upcoming.sublist(1)),
                        if (data.team.isNotEmpty) _buildTeam(),
                        if (onEdit != null &&
                            (page.onAddMember != null ||
                                page.onAddEvent != null))
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                if (page.onAddEvent != null)
                                  _addButton(
                                    'Add event',
                                    Icons.event_outlined,
                                    page.onAddEvent!,
                                  ),
                                if (page.onAddMember != null)
                                  _addButton(
                                    'Add member',
                                    Icons.person_add_alt,
                                    page.onAddMember!,
                                  ),
                              ],
                            ),
                          ),
                        if (data.pastHighlights.isNotEmpty)
                          _buildPastHighlights(),
                        if (data.socialLinks.isNotEmpty)
                          _buildSocialLinks(context),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 1. HERO
  // ═══════════════════════════════════════════════════════════════
  Widget _addButton(String label, IconData icon, VoidCallback onPressed) =>
      OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: ink(GdgColors.blue),
          side: BorderSide(color: accent.withValues(alpha: .6)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      );

  Widget _buildHero() {
    if (!pixel) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: ClubBanner(
              style: style,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Icon(style.icon, size: 32),
                    ),
                    const SizedBox(height: 22),
                    FractionallySizedBox(
                      widthFactor: .74,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        data.clubName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          height: 1.12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.instituteName,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(bottom: BorderSide(color: palette.cardBorder, width: 1)),
      ),
      child: Stack(
        children: [
          // Decorative Google-colour bar at top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Row(
              children: GdgColors.googleColors
                  .map((c) => Expanded(child: Container(height: 4, color: c)))
                  .toList(),
            ),
          ),

          // Pixel sparkles decoration
          ..._buildPixelSparkles(),

          // Center content
          Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(36, 32, 36, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // GDG logo (4 coloured dots)
                  _buildGdgLogo(),
                  const SizedBox(height: 12),
                  Text(
                    data.clubName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data.instituteName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ink(GdgColors.blue),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGdgLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: GdgColors.googleColors
          .map(
            (c) => Container(
              width: 16,
              height: 16,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: c,
                borderRadius: BorderRadius.circular(3), // slightly pixelated
              ),
            ),
          )
          .toList(),
    );
  }

  List<Widget> _buildPixelSparkles() {
    // Small decorative crosses at random spots
    return [
      _pixelCross(top: 36, left: 20, color: GdgColors.blue),
      _pixelCross(top: 96, right: 18, color: GdgColors.yellow),
      _pixelCross(top: 108, left: 48, color: GdgColors.green),
      _pixelCross(top: 28, right: 62, color: GdgColors.red),
    ];
  }

  Widget _pixelCross({
    double? top,
    double? left,
    double? right,
    required Color color,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      child: SizedBox(
        width: 12,
        height: 12,
        child: CustomPaint(painter: _PixelCrossPainter(color: color)),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 2. FEATURED EVENT
  // ═══════════════════════════════════════════════════════════════
  Widget _emptyEvent() => _eventFrame(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.calendar_today_outlined, color: accent),
        const SizedBox(height: 12),
        Text(
          'Upcoming Events',
          style: TextStyle(
            color: palette.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'No upcoming events yet. Check back for updates.',
          style: TextStyle(color: palette.textSecondary, height: 1.5),
        ),
      ],
    ),
  );

  Widget _eventFrame(Widget content) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(radius), // pixel-sharp
          border: Border.all(color: accent, width: pixel ? 2 : 1),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.10),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (pixel)
              Row(
                children: GdgColors.googleColors
                    .map((c) => Expanded(child: Container(height: 6, color: c)))
                    .toList(),
              ),

            Padding(padding: const EdgeInsets.all(20), child: content),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedEvent(BuildContext context, ClubEvent event) {
    return _eventFrame(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              (event.category.isEmpty ? 'Event' : event.category).toUpperCase(),
              style: TextStyle(
                color: ink(GdgColors.blue),
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Title
          Text(
            event.title,
            style: TextStyle(
              color: palette.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (event.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              event.description,
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, box) {
              final info = [
                if (event.date.isNotEmpty)
                  _eventInfoChip(
                    Icons.calendar_today,
                    event.date,
                    GdgColors.blue,
                  ),
                if (event.time.isNotEmpty)
                  _eventInfoChip(
                    Icons.access_time,
                    event.time,
                    GdgColors.green,
                  ),
                if (event.venue.isNotEmpty)
                  _eventInfoChip(Icons.place, event.venue, GdgColors.red),
              ];
              if (box.maxWidth < 260 ||
                  MediaQuery.textScalerOf(context).scale(12) > 16) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: info,
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [for (final child in info) Expanded(child: child)],
                ),
              );
            },
          ),
          if (validLink(event.registrationUrl)) ...[
            const SizedBox(height: 20),
            _register(context, event),
          ],
        ],
      ),
    );
  }

  Widget _register(BuildContext context, ClubEvent event) => ElevatedButton(
    onPressed: () => open(context, event.registrationUrl),
    style: ElevatedButton.styleFrom(
      minimumSize: const Size(double.infinity, 48),
      backgroundColor: pixel ? const Color(0xFF1967D2) : style.color,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
      elevation: 0,
    ),
    child: const Text(
      'Register Now',
      textAlign: TextAlign.center,
      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
    ),
  );

  Widget _eventInfoChip(IconData icon, String text, Color source) {
    final color = tone(source);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ink(color),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // 3. ABOUT
  // ═══════════════════════════════════════════════════════════════
  Widget _buildAbout() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('About Us', GdgColors.green),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: palette.cardBorder),
            ),
            child: Text(
              data.description,
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ),
          if (data.team.isNotEmpty ||
              data.events.isNotEmpty ||
              data.pastHighlights.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              spacing: 10,
              children: [
                if (data.team.isNotEmpty)
                  _statCard('${data.team.length}', 'Team', GdgColors.blue),
                if (data.events.isNotEmpty)
                  _statCard('${data.events.length}', 'Events', GdgColors.red),
                if (data.pastHighlights.isNotEmpty)
                  _statCard(
                    '${data.pastHighlights.length}',
                    'Highlights',
                    GdgColors.yellow,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _statCard(String value, String label, Color source) {
    final color = tone(source);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: ink(color),
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 4. UPCOMING EVENTS
  // ═══════════════════════════════════════════════════════════════
  Widget _buildUpcomingEvents(BuildContext context, List<ClubEvent> upcoming) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Upcoming Events', GdgColors.blue),
          const SizedBox(height: 12),
          _cards(
            upcoming.length,
            235,
            (i) => _upcomingEventCard(context, upcoming[i], i),
          ),
        ],
      ),
    );
  }

  // Space for the full text even with large system fonts and long names.
  Widget _cards(int count, double minWidth, Widget Function(int) item) {
    return LayoutBuilder(
      builder: (context, box) {
        final width =
            minWidth * MediaQuery.textScalerOf(context).scale(14) / 14;
        final columns = ((box.maxWidth + 12) / (width + 12)).floor().clamp(
          1,
          count.clamp(1, 6),
        );
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (int i = 0; i < count; i++)
              SizedBox(
                width: (box.maxWidth - 12 * (columns - 1)) / columns,
                child: item(i),
              ),
          ],
        );
      },
    );
  }

  Widget _upcomingEventCard(BuildContext context, ClubEvent event, int index) {
    final color = swatch(index);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  event.category,
                  style: TextStyle(
                    color: ink(color),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                event.title,
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (event.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              event.description,
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ],
          for (final (icon, value) in [
            (
              Icons.calendar_today,
              [event.date, event.time].where((s) => s.isNotEmpty).join(' · '),
            ),
            (Icons.place_outlined, event.venue),
          ])
            if (value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    Icon(icon, size: 15, color: color),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        value,
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          if (validLink(event.registrationUrl)) ...[
            const SizedBox(height: 16),
            _register(context, event),
          ],
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 5. TEAM
  // ═══════════════════════════════════════════════════════════════
  Widget _buildTeam() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Our Team', GdgColors.red),
          const SizedBox(height: 12),
          _cards(
            data.team.length,
            108,
            (i) => _teamMemberCard(data.team[i], i),
          ),
        ],
      ),
    );
  }

  Widget _teamMemberCard(ClubTeamMember member, int index) {
    final color = swatch(index);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: palette.cardBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: 0.15),
            child: Text(
              member.name.isNotEmpty ? member.name.characters.first : '?',
              style: TextStyle(
                color: ink(color),
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            member.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            member.role,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ink(color),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (member.department.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              member.department,
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.textSecondary, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 6. PAST HIGHLIGHTS
  // ═══════════════════════════════════════════════════════════════
  Widget _buildPastHighlights() {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _sectionTitle('Past Highlights', GdgColors.yellow),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _cards(data.pastHighlights.length, 210, (i) {
              final color = swatch(i);
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(color: color.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.emoji_events, color: color, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        data.pastHighlights[i],
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // 7. SOCIAL LINKS
  // ═══════════════════════════════════════════════════════════════
  Widget _buildSocialLinks(BuildContext context) {
    final iconMap = <String, IconData>{
      'github': Icons.code,
      'linkedin': Icons.work_outline,
      'instagram': Icons.camera_alt_outlined,
      'twitter': Icons.alternate_email,
      'website': Icons.language,
      'youtube': Icons.play_circle_outline,
      'discord': Icons.chat_bubble_outline,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Connect With Us', GdgColors.green),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: data.socialLinks.entries
                .where((e) => e.key.trim().isNotEmpty)
                .map((entry) {
                  final color = swatch(entry.key.length);
                  return InkWell(
                    onTap: () => open(context, entry.value),
                    borderRadius: BorderRadius.circular(radius),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(radius),
                        border: Border.all(color: color.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            iconMap[entry.key.toLowerCase()] ?? Icons.link,
                            size: 18,
                            color: color,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              entry.key,
                              style: TextStyle(
                                color: ink(color),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                })
                .toList(),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════
  Widget _sectionTitle(String title, Color accentColor) {
    return Row(
      children: [
        Container(width: 4, height: 20, color: tone(accentColor)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: palette.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  bool validLink(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty;
  }

  Future<void> open(BuildContext context, String value) async {
    try {
      if (validLink(value) &&
          await launchUrl(
            Uri.parse(value),
            mode: LaunchMode.externalApplication,
          )) {
        return;
      }
    } catch (_) {}
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this link.')),
      );
    }
  }
}

// ═════════════════════════════════════════════════════════════════
// Pixel-art sparkle custom painter (small cross / plus shape)
// ═════════════════════════════════════════════════════════════════
class _PixelCrossPainter extends CustomPainter {
  const _PixelCrossPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.35);
    final unit = size.width / 3;

    // Vertical bar
    canvas.drawRect(Rect.fromLTWH(unit, 0, unit, size.height), paint);
    // Horizontal bar
    canvas.drawRect(Rect.fromLTWH(0, unit, size.width, unit), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
