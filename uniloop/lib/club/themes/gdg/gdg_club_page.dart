import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../club_theme_config.dart';
import 'gdg_colors.dart';

class GdgClubPage extends StatelessWidget {
  const GdgClubPage({
    super.key,
    required this.data,
    this.onEdit,
    this.onRefresh,
    this.preview = false,
  });
  final ClubPageData data;
  final VoidCallback? onEdit;
  final VoidCallback? onRefresh;
  final bool preview;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 820;
    final events = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(context, 'Events', GdgColors.blue),
        if (data.events.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'No upcoming events yet. Check back for the next workshop.',
            ),
          ),
        for (final event in data.events) eventCard(context, event),
        if (data.pastHighlights.isNotEmpty) ...[
          heading(context, 'Highlights', GdgColors.yellow),
          for (final highlight in data.pastHighlights)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.auto_awesome_outlined),
              title: Text(highlight),
            ),
        ],
      ],
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(context, 'About GDG', GdgColors.green),
        SelectableText(
          data.description,
          style: const TextStyle(fontSize: 16, height: 1.6),
        ),
        if (data.socialLinks.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final link in data.socialLinks.entries)
                OutlinedButton.icon(
                  onPressed: () => open(context, link.value),
                  icon: const Icon(Icons.north_east, size: 16),
                  label: Text(link.key),
                ),
            ],
          ),
        ],
        if (data.team.isNotEmpty) ...[
          heading(context, 'Our team', GdgColors.red),
          for (final (i, member) in data.team.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: GdgColors.googleColors[i % 4].withValues(
                  alpha: .2,
                ),
                child: Text(
                  member.name.isEmpty
                      ? '?'
                      : member.name.characters.first.toUpperCase(),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              title: Text(member.name),
              subtitle: Text(
                [
                  member.role,
                  member.department,
                ].where((v) => v.isNotEmpty).join(' · '),
              ),
            ),
        ],
      ],
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(preview ? 'Page preview' : 'GDG'),
        actions: [
          if (onRefresh != null)
            IconButton(
              tooltip: 'Refresh',
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
            ),
          if (onEdit != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Tooltip(
                message: 'Edit GDG',
                child: FilledButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Edit'),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  wide ? 32 : 16,
                  16,
                  wide ? 32 : 16,
                  56,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: const Color(0xff142c59),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Stack(
                        fit: StackFit.passthrough,
                        children: [
                          Positioned.fill(
                            child: Opacity(
                              opacity: wide ? 1 : .22,
                              child: CustomPaint(painter: _ClubArtwork()),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(wide ? 44 : 24),
                            child: FractionallySizedBox(
                              widthFactor: wide ? 0.66 : 0.88,
                              alignment: Alignment.centerLeft,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data.instituteName.toUpperCase(),
                                    style: const TextStyle(
                                      color: Color(0xffbddeff),
                                      letterSpacing: 2.2,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  Text(
                                    data.clubName,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      height: 1.08,
                                      letterSpacing: -1,
                                      fontSize: wide ? 48 : 32,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Row(
                                    children: [
                                      for (final color
                                          in GdgColors.googleColors)
                                        Container(
                                          width: 24,
                                          height: 5,
                                          margin: const EdgeInsets.only(
                                            right: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: color,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: events),
                          const SizedBox(width: 48),
                          Expanded(flex: 5, child: details),
                        ],
                      )
                    else ...[
                      if (data.events.isEmpty) details,
                      events,
                      if (data.events.isNotEmpty) details,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget heading(BuildContext context, String title, Color color) => Padding(
    padding: const EdgeInsets.only(top: 30, bottom: 14),
    child: Row(
      children: [
        Container(
          width: 5,
          height: 23,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );

  Widget eventCard(BuildContext context, ClubEvent event) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(
        color: Theme.of(context).dividerColor.withValues(alpha: .2),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            event.category.toUpperCase(),
            style: TextStyle(
              letterSpacing: 1.4,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            event.title,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (event.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                event.description,
                style: const TextStyle(height: 1.5),
              ),
            ),
          const SizedBox(height: 10),
          for (final line in [
            (Icons.calendar_today_outlined, event.date),
            (Icons.schedule, event.time),
            (Icons.place_outlined, event.venue),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(line.$1, size: 17),
                  const SizedBox(width: 10),
                  Expanded(child: Text(line.$2)),
                ],
              ),
            ),
          if (validLink(event.registrationUrl))
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: FilledButton.icon(
                onPressed: () => open(context, event.registrationUrl),
                icon: const Icon(Icons.north_east, size: 17),
                label: const Text('Register Now'),
              ),
            ),
        ],
      ),
    ),
  );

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

class _ClubArtwork extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final narrow = size.width < 650;
    final unit = (size.width * .36).clamp(160.0, 400.0);
    canvas.translate(size.width - (narrow ? 0 : unit * .48), size.height * .5);
    canvas.scale(unit / 320);
    final pen = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 30;
    for (var i = -9; i <= 9; i++) {
      for (var j = -8; j <= 8; j++) {
        canvas.drawCircle(
          Offset(i * 22.0, j * 22.0),
          1.4,
          Paint()..color = Colors.white24,
        );
      }
    }
    canvas.drawCircle(
      Offset.zero,
      126,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white24,
    );
    canvas.drawCircle(
      const Offset(95, -82),
      9,
      Paint()..color = GdgColors.yellow,
    );
    canvas.drawCircle(
      const Offset(-105, 70),
      7,
      Paint()..color = GdgColors.red,
    );
    for (final (i, x) in [-1.0, 1.0].indexed) {
      for (final (j, y) in [-1.0, 1.0].indexed) {
        pen.color = GdgColors.googleColors[i * 2 + j];
        canvas.drawLine(Offset(x * 32, y * 45), Offset(x * 94, 0), pen);
      }
    }
  }

  @override
  bool shouldRepaint(_ClubArtwork oldDelegate) => false;
}
