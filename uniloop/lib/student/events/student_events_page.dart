import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../club/themes/club_theme_config.dart';
import 'campus_event_feed.dart';

class HomeEvents extends StatefulWidget {
  const HomeEvents({super.key, required this.client, required this.collegeId});
  final SupabaseClient client;
  final String collegeId;

  @override
  State<HomeEvents> createState() => _HomeEventsState();
}

class _HomeEventsState extends State<HomeEvents> {
  late final feed = CampusEventFeed.live(widget.client, widget.collegeId);

  @override
  void dispose() {
    feed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EventSection(feed: feed);
}

class EventSection extends StatelessWidget {
  const EventSection({super.key, required this.feed});
  final CampusEventFeed feed;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: feed,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Events',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (feed.events.isNotEmpty)
              TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StudentEventsPage(feed: feed),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                iconAlignment: IconAlignment.end,
                label: const Text('See all'),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (feed.loading || feed.failed || feed.events.isEmpty) _Status(feed),
        if (feed.events.isNotEmpty)
          LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth >= 1050
                  ? 3
                  : box.maxWidth >= 660
                  ? 2
                  : 1;
              return _EventPages(feed: feed, columns: columns);
            },
          ),
      ],
    ),
  );
}

class _EventPages extends StatefulWidget {
  const _EventPages({required this.feed, required this.columns});
  final CampusEventFeed feed;
  final int columns;
  @override
  State<_EventPages> createState() => _EventPagesState();
}

class _EventPagesState extends State<_EventPages> {
  int page = 0;
  @override
  Widget build(BuildContext context) {
    final columns = widget.columns;
    final size = columns == 1 ? 3 : columns;
    final events = widget.feed.events;
    if (events.isEmpty) return const SizedBox.shrink();
    final pages = (events.length / size).ceil();
    final current = page.clamp(0, pages - 1);
    final visible = events.skip(current * size).take(size).toList();
    return Column(
      children: [
        if (columns == 1)
          Column(
            spacing: 12,
            children: [
              for (final event in visible) _EventCard(widget.feed, event),
            ],
          )
        else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                for (final event in visible)
                  Expanded(child: _EventCard(widget.feed, event)),
              ],
            ),
          ),
        if (pages > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Previous events',
                onPressed: current > 0
                    ? () => setState(() => page = current - 1)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text('${current + 1} of $pages'),
              IconButton(
                tooltip: 'Next events',
                onPressed: current + 1 < pages
                    ? () => setState(() => page = current + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
      ],
    );
  }
}

class _Status extends StatelessWidget {
  const _Status(this.feed);
  final CampusEventFeed feed;
  @override
  Widget build(BuildContext context) {
    if (feed.failed) {
      return Center(
        child: TextButton.icon(
          onPressed: feed.reload,
          icon: const Icon(Icons.refresh),
          label: const Text('Events unavailable · Retry'),
        ),
      );
    }
    if (feed.loading) return const LinearProgressIndicator();
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(
              Icons.event_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'No upcoming events yet. Club and council events will appear here when published.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StudentEventsPage extends StatefulWidget {
  const StudentEventsPage({super.key, required this.feed});
  final CampusEventFeed feed;
  @override
  State<StudentEventsPage> createState() => _StudentEventsPageState();
}

class _StudentEventsPageState extends State<StudentEventsPage> {
  String? category;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Campus events')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListenableBuilder(
            listenable: widget.feed,
            builder: (context, _) {
              final feed = widget.feed;
              final categories =
                  feed.events
                      .map((e) => e.event.category)
                      .where((c) => c.isNotEmpty)
                      .toSet()
                      .toList()
                    ..sort();
              final selected = categories.contains(category) ? category : null;
              final list = feed.events
                  .where(
                    (e) => selected == null || e.event.category == selected,
                  )
                  .toList();
              return ListView.builder(
                padding: const EdgeInsets.all(18),
                itemCount: list.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (feed.loading || feed.failed || list.isEmpty)
                          _Status(feed),
                        if (categories.isNotEmpty)
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              for (final c in <String?>[null, ...categories])
                                ChoiceChip(
                                  label: Text(
                                    c ?? 'All',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  selected: c == selected,
                                  onSelected: (_) =>
                                      setState(() => category = c),
                                ),
                            ],
                          ),
                      ],
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: _EventCard(feed, list[i - 1]),
                  );
                },
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _EventCard extends StatelessWidget {
  const _EventCard(this.feed, this.item);
  final CampusEventFeed feed;
  final CampusEvent item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final event = item.event;
    final accent = item.style.accent(context);
    final day = event.day;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: accent.withValues(alpha: .22)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          useSafeArea: true,
          isScrollControlled: true,
          builder: (_) => _EventDetails(feed, item.key),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(item.style.icon, size: 18, color: accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.host,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_outward_rounded, size: 18, color: accent),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (day != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              color: accent,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            campusMonths[day.month - 1].toUpperCase(),
                            style: TextStyle(
                              color: accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                            if (day == null) event.date,
                            event.time,
                            event.venue,
                          ].where((v) => v.isNotEmpty).join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventDetails extends StatelessWidget {
  const _EventDetails(this.feed, this.eventKey);
  final CampusEventFeed feed;
  final Object eventKey;

  Future<void> _register(BuildContext context, Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open registration.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
      child: ListenableBuilder(
        listenable: feed,
        builder: (context, _) {
          final item = feed.events.where((e) => e.key == eventKey).firstOrNull;
          if (feed.failed || feed.loading) return _Status(feed);
          if (item == null) {
            return const Text('This event is no longer available.');
          }
          final event = item.event;
          final theme = Theme.of(context);
          final link = item.registration;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                [
                  item.host,
                  event.category,
                ].where((v) => v.isNotEmpty).join(' · '),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: item.style.accent(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                event.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              for (final (icon, text) in [
                (
                  Icons.calendar_today_outlined,
                  [
                    event.date,
                    event.time,
                  ].where((v) => v.isNotEmpty).join(' · '),
                ),
                (Icons.location_on_outlined, event.venue),
              ])
                if (text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Row(
                      children: [
                        Icon(icon, size: 20),
                        const SizedBox(width: 10),
                        Expanded(child: Text(text)),
                      ],
                    ),
                  ),
              if (event.description.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(event.description),
              ],
              if (link != null) ...[
                const SizedBox(height: 24),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: item.style.color,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _register(context, link),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Register now'),
                ),
                const SizedBox(height: 6),
                Text(
                  'Opens ${link.host}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          );
        },
      ),
    ),
  );
}
