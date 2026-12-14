import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'gdg_live.dart' show gdgData;
import 'themes/gdg/gdg_club_page.dart';

enum GdgAddition { event, member }

class GdgEditor extends StatefulWidget {
  const GdgEditor({
    super.key,
    required this.client,
    required this.row,
    this.add,
  });
  final GdgAddition? add;
  final SupabaseClient client;
  final PostgrestMap row;
  @override
  State<GdgEditor> createState() => _GdgEditorState();
}

class _GdgEditorState extends State<GdgEditor> {
  final form = GlobalKey<FormState>();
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
      addItem(groups[addition == GdgAddition.event ? 'events' : 'team']!);
    }
  }

  void addItem(List<Map<String, String>> items) {
    final item = <String, String>{};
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
        builder: (_) => GdgClubPage(data: gdgData(changes), preview: true),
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
          .from('clubs')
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
        ).showSnackBar(const SnackBar(content: Text('GDG page published.')));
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
          const Text('The first event is featured on the GDG page.'),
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
      title: const Text(
        'Edit GDG',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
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
                              'Club profile',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Preview your changes with the eye icon. Publish updates the student page immediately. Only list team members with their consent.',
                          ),
                          const SizedBox(height: 20),
                          field('Club name', name, (v) => name = v, limit: 80),
                          field(
                            'About GDG',
                            description,
                            (v) => description = v,
                            limit: 3000,
                          ),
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
