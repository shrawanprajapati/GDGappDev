import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'themes/club_theme_config.dart';
import 'themes/club_style.dart';
import 'themes/club_page_factory.dart';

enum ClubAddition { event, member }

class ClubEditor extends StatefulWidget {
  const ClubEditor({
    super.key,
    required this.client,
    required this.row,
    this.add,
    this.kind = PageKind.club,
    this.campus = 'IIT Indore',
  });
  final ClubAddition? add;
  final SupabaseClient client;
  final PostgrestMap row;
  final PageKind kind;
  final String campus;
  @override
  State<ClubEditor> createState() => _ClubEditorState();
}

class _ClubEditorState extends State<ClubEditor> {
  final form = GlobalKey<FormState>();
  late String themeId = widget.row['theme_id'] ?? 'pixel';
  late Future<List<PostgrestMap>> catalog = loadThemes();
  Future<List<PostgrestMap>> loadThemes() async => await widget.client
      .from('club_themes')
      .select('id,name')
      .eq('is_free', true)
      .order('name');

  Widget themePicker() => FutureBuilder(
    future: catalog,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return TextButton.icon(
          onPressed: () => setState(() => catalog = loadThemes()),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry loading themes'),
        );
      }
      final choices = snapshot.data;
      if (choices == null) return const LinearProgressIndicator();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Page theme', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          const Text('Free themes · Preview before publishing'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final theme in choices)
                if (ClubStyle.values.any((s) => s.name == theme['id']))
                  ChoiceChip(
                    avatar: Icon(
                      ClubStyle.resolve(theme['id']).icon,
                      size: 18,
                      color: ClubStyle.resolve(theme['id']).accent(context),
                    ),
                    label: Text(theme['name']),
                    selected: themeId == theme['id'],
                    selectedColor: ClubStyle.resolve(
                      theme['id'],
                    ).accent(context).withValues(alpha: .2),
                    onSelected: (_) => setState(() => themeId = theme['id']),
                  ),
            ],
          ),
        ],
      );
    },
  );
  late String name = widget.row['name'];
  late String description = widget.row['description'];
  late final groups = <String, List<Map<String, String>>>{
    for (final key in ['events', 'team'])
      key: [for (final item in widget.row[key]) Map<String, String>.from(item)],
    'highlights': [
      for (final item in widget.row['highlights']) {'highlight': item},
    ],
    'links': [
      for (final entry in (widget.row['links'] as Map).entries)
        {'label': entry.key, 'url': entry.value},
    ],
  };
  bool saving = false;
  String? problem;
  final additionAnchor = GlobalKey();
  Map<String, String>? addedItem;

  @override
  void initState() {
    super.initState();
    final addition = widget.add;
    if (addition != null) {
      addItem(groups[addition == ClubAddition.event ? 'events' : 'team']!);
    }
  }

  void addItem(List<Map<String, String>> items) {
    final item = <String, String>{
      if (identical(items, groups['events']))
        'id': DateTime.now().microsecondsSinceEpoch.toString(),
    };
    items.add(item);
    addedItem = item;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = additionAnchor.currentContext;
      if (mounted && target != null) {
        Scrollable.ensureVisible(target, alignment: .15);
      }
    });
  }

  PostgrestMap? draft() {
    if (!form.currentState!.validate()) {
      setState(
        () => problem = 'Check the highlighted fields before continuing.',
      );
      return null;
    }
    final links = {
      for (final item in groups['links']!) item['label']!: item['url']!,
    };
    if (links.length != groups['links']!.length) {
      setState(() => problem = 'Each social link needs a different label.');
      return null;
    }
    return {
      'name': name.trim(),
      'theme_id': themeId,
      'description': description.trim(),
      'team': groups['team'],
      'events': groups['events'],
      'links': links,
      'highlights': [
        for (final item in groups['highlights']!) item['highlight'],
      ],
    };
  }

  void preview() {
    final changes = draft();
    if (changes == null) return;
    setState(() => problem = null);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ClubPageFactory.buildPage(
          data: clubDataFromRow({
            ...changes,
            'id': widget.row['id'],
          }, campus: widget.campus),
          preview: true,
        ),
      ),
    );
  }

  Future<void> publish() async {
    final changes = draft();
    if (changes == null) return;
    setState(() {
      saving = true;
      problem = null;
    });
    try {
      final result = await widget.client
          .from(widget.kind.table)
          .update(changes)
          .eq('id', widget.row['id'])
          .eq('revision', widget.row['revision'])
          .select('id')
          .maybeSingle();
      if (!mounted) return;
      if (result == null) {
        setState(
          () => problem =
              'The page changed or access was removed. Reopen the page before editing.',
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Page published.')));
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => problem =
              'Could not publish. Check your connection and permissions.',
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget field(
    String label,
    String value,
    ValueChanged<String> change, {
    int limit = 100,
    bool optional = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      initialValue: value,
      onChanged: (v) => change(v.trim()),
      maxLength: limit,
      maxLines: limit > 200 ? 4 : 1,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      validator: (v) {
        final text = v?.trim() ?? '';
        if (!optional && text.isEmpty) return 'Required';
        if (label.endsWith('URL') && text.isNotEmpty) {
          final uri = Uri.tryParse(text);
          if (uri == null ||
              uri.scheme != 'https' ||
              uri.host.isEmpty ||
              uri.userInfo.isNotEmpty) {
            return 'Enter an HTTPS link';
          }
        }
        return null;
      },
    ),
  );

  Widget scheduleField(Map<String, String> item, String key) {
    final date = key == 'date';
    final value = item[key] ?? '';
    final parsed = ClubEvent.fromRow(item);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        key: ValueKey((key, value)),
        readOnly: true,
        initialValue: date ? parsed.date : parsed.time,
        decoration: InputDecoration(
          labelText: date ? 'Date' : 'Time (IST)',
          suffixIcon: Icon(
            date ? Icons.calendar_month_outlined : Icons.schedule,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        validator: (_) => value.isEmpty ? 'Required' : null,
        onTap: () async {
          String? result;
          if (date) {
            final today = campusToday();
            final current = parsed.day;
            final chosen = await showDatePicker(
              context: context,
              initialDate: current ?? today,
              firstDate: current != null && current.isBefore(today)
                  ? current
                  : today,
              lastDate: DateTime(today.year + 10, 12, 31),
            );
            if (chosen != null) {
              result = chosen.toIso8601String().split('T').first;
            }
          } else {
            final chosen = await showTimePicker(
              context: context,
              initialTime: value.isEmpty
                  ? const TimeOfDay(hour: 18, minute: 0)
                  : TimeOfDay(
                      hour: parsed.minutes ~/ 60,
                      minute: parsed.minutes % 60,
                    ),
              helpText: 'Select time (IST)',
            );
            if (chosen != null) {
              result =
                  '${chosen.hour.toString().padLeft(2, '0')}:${chosen.minute.toString().padLeft(2, '0')}';
            }
          }
          if (mounted && result != null) setState(() => item[key] = result!);
        },
      ),
    );
  }

  Widget section(
    String key,
    String title,
    String itemLabel,
    Map<String, String> fields,
  ) {
    final items = groups[key]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 14),
        Text(
          '$title  ·  ${items.length}',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (key == 'events')
          const Text(
            'Publish to show events on the student home page through the event day (IST). The first upcoming event is featured here.',
          ),
        for (final item in items)
          Card(
            key: ObjectKey(item),
            elevation: 0,
            margin: const EdgeInsets.symmetric(vertical: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    key: identical(item, addedItem) ? additionAnchor : null,
                    children: [
                      if (key != 'events' || item == items.first)
                        Expanded(
                          child: Text(
                            key == 'events'
                                ? 'Featured event'
                                : '$title · ${items.indexOf(item) + 1}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      if (key == 'events' && item != items.first)
                        TextButton(
                          onPressed: () => setState(() {
                            items.remove(item);
                            items.insert(0, item);
                          }),
                          child: const Text('Feature event'),
                        ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Remove $itemLabel',
                        onPressed: () => setState(() => items.remove(item)),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                  for (final entry in fields.entries)
                    if (key == 'events' &&
                        (entry.key == 'date' || entry.key == 'time'))
                      scheduleField(item, entry.key)
                    else
                      field(
                        entry.value,
                        item[entry.key] ?? '',
                        (value) => item[entry.key] = value,
                        optional: [
                          'description',
                          if (key == 'events') 'url',
                          'department',
                        ].contains(entry.key),
                        limit: entry.key == 'description'
                            ? 800
                            : entry.key == 'url'
                            ? 500
                            : 100,
                      ),
                ],
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => setState(() => addItem(items)),
          icon: const Icon(Icons.add),
          label: Text('Add $itemLabel'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.kind == PageKind.council ? 'Edit council' : 'Edit club',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      titleSpacing: 0,
      actions: [
        IconButton(
          tooltip: 'Preview student page',
          onPressed: saving ? null : preview,
          icon: const Icon(Icons.visibility_outlined),
        ),
        FilledButton(
          onPressed: saving ? null : publish,
          child: Text(saving ? 'Publishing…' : 'Publish'),
        ),
        const SizedBox(width: 10),
      ],
    ),
    body: SafeArea(
      child: Column(
        children: [
          if (problem != null)
            Padding(padding: const EdgeInsets.all(12), child: Text(problem!)),
          Expanded(
            child: AbsorbPointer(
              absorbing: saving,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 660),
                    child: Form(
                      key: form,
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              widget.kind == PageKind.council
                                  ? 'Council profile'
                                  : 'Club profile',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Preview your changes with the eye icon. Publish updates the student page immediately. Only list team members with their consent.',
                          ),
                          const SizedBox(height: 20),
                          field(
                            widget.kind == PageKind.council
                                ? 'Council name'
                                : 'Club name',
                            name,
                            (v) => name = v,
                            limit: 80,
                          ),
                          field(
                            'About',
                            description,
                            (v) => description = v,
                            limit: 3000,
                          ),
                          if (widget.row['theme_id'] != null) themePicker(),
                          section('events', 'Events', 'event', {
                            'title': 'Event title',
                            'category': 'Category',
                            'date': 'Date',
                            'time': 'Time',
                            'venue': 'Venue',
                            'url': 'Registration URL',
                            'description': 'Description',
                          }),
                          section('team', 'Team', 'member', {
                            'name': 'Name',
                            'role': 'Role',
                            'department': 'Department',
                          }),
                          section('highlights', 'Highlights', 'highlight', {
                            'highlight': 'Highlight',
                          }),
                          section('links', 'Social links', 'link', {
                            'label': 'Label',
                            'url': 'URL',
                          }),
                        ],
                      ),
                    ),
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
