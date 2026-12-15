import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'portfolio.dart';
import 'portfolio_view.dart';

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key, required this.student, required this.client});
  final Map<String, dynamic> student;
  final SupabaseClient client;
  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  late Future<PostgrestMap?> row = load();
  Future<PostgrestMap?> load() async => await widget.client
      .from('student_portfolios')
      .select('draft,revision,live_handle')
      .eq('user_id', widget.student['id'])
      .maybeSingle();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: row,
    builder: (context, result) {
      if (result.connectionState != ConnectionState.done || result.hasError) {
        return Scaffold(
          appBar: AppBar(title: const Text('Public profile')),
          body: Center(
            child: result.hasError
                ? TextButton(
                    onPressed: () => setState(() => row = load()),
                    child: const Text('Could not load profile · Retry'),
                  )
                : const CircularProgressIndicator(),
          ),
        );
      }
      return PortfolioEditor(
        student: widget.student,
        initial: result.data,
        save: (draft, action, revision) async {
          if (widget.client.auth.currentUser?.id != widget.student['id']) {
            throw StateError('Session changed');
          }
          final next = await widget.client.rpc(
            'save_portfolio',
            params: {
              'p_college': widget.student['collegeId'],
              'p_draft': draft,
              'p_action': action,
              'p_revision': revision,
            },
          );
          return next as int;
        },
      );
    },
  );
}

class PortfolioEditor extends StatefulWidget {
  const PortfolioEditor({
    super.key,
    required this.student,
    required this.initial,
    required this.save,
  });
  final Map<String, dynamic> student;
  final PostgrestMap? initial;
  final Future<int> Function(Map<String, dynamic>, String, int) save;
  @override
  State<PortfolioEditor> createState() => _PortfolioEditorState();
}

class _PortfolioEditorState extends State<PortfolioEditor> {
  late final draft = PortfolioDraft.from(widget.initial?['draft'] ?? {});
  late final intro = TextEditingController(text: draft.intro);
  late int revision = widget.initial?['revision'] ?? 0;
  late String? published = widget.initial?['live_handle'];
  bool company = true;
  bool busy = false;
  bool dirty = false;
  final form = GlobalKey<FormState>();
  final scroll = ScrollController();
  String? error;
  @override
  void dispose() {
    intro.dispose();
    scroll.dispose();
    super.dispose();
  }

  void change(VoidCallback action) => setState(() {
    dirty = true;
    error = null;
    action();
  });

  void insert(String section) {
    final t = intro.text;
    final token = '{{$section}}';
    if (t.split('\n').any((l) => l.trim() == token)) return;
    final next = '${t.trimRight()}\n$token\n'.trimLeft();
    if (next.length > 4000) return;
    intro.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    change(() => draft.intro = next);
  }

  Future<bool> confirm(String action) async {
    final hide = action == 'unpublish';
    final global = draft.audience == Audience.public;
    String labels(Audience audience) {
      final names = draft.visibility.entries
          .where(
            (e) =>
                e.value == audience ||
                (!global &&
                    audience == Audience.companies &&
                    e.value == Audience.public),
          )
          .map((e) => portfolioSections[e.key])
          .join(', ');
      return names.isEmpty ? 'None' : names;
    }

    final publicSummary = global
        ? 'Everyone · ${labels(Audience.public)}\n'
        : '';
    return await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: Text(
              hide ? 'Unpublish profile?' : 'Publish @${draft.handle}?',
            ),
            content: SingleChildScrollView(
              child: Text(
                hide
                    ? 'Your link will stop working for everyone. Your saved draft will remain available.'
                    : 'Your name and college will be visible to ${global ? "anyone with the link" : "verified companies only"}.\n\n'
                          '${publicSummary}Verified companies only · ${labels(Audience.companies)}\n\n'
                          'Publishing uses your latest saved profile data. Check both previews and any personal details you wrote in the introduction.',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: Text(hide ? 'Unpublish' : 'Publish now'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> submit(String action) async {
    if (busy) return;
    if (action != 'unpublish') {
      if (!form.currentState!.validate() ||
          (action == 'publish' && !validPortfolioHandle(draft.handle))) {
        setState(
          () => error =
              'Check the usernames. Publishing requires a 3–30 character profile handle.',
        );
        scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
        return;
      }
    }
    if (action != 'draft' && !await confirm(action)) return;
    if (!mounted) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final next = await widget.save(draft.toJson(), action, revision);
      if (!mounted) return;
      setState(() {
        revision = next;
        if (action != 'unpublish') dirty = false;
        if (action == 'publish') published = draft.handle;
        if (action == 'unpublish') published = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(switch (action) {
            'publish' => 'Profile published.',
            'unpublish' => 'Profile unpublished.',
            _ => 'Private draft saved. Your live page is unchanged.',
          }),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(
        () => error = switch (e) {
          PostgrestException(code: '23505') when revision == 0 =>
            'Handle unavailable or profile already created. Reopen the editor and try again.',
          PostgrestException(code: '23505') =>
            'That handle is taken. Choose another.',
          PostgrestException(code: '40001') =>
            'Your profile changed in another tab. Reopen before saving.',
          _ => 'Could not save. Check your connection and try again.',
        },
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget heading(String title) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
    ),
  );

  Widget audiencePicker(
    Audience audience,
    ValueChanged<Audience> select, {
    bool whole = false,
  }) => DropdownButtonHideUnderline(
    child: DropdownButton<Audience>(
      value: audience,
      isDense: true,
      items: [
        for (final value in Audience.values)
          if (!whole || value != Audience.private)
            DropdownMenuItem(
              value: value,
              child: Text(
                value.label,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
      ],
      onChanged: (value) {
        if (value != null) change(() => select(value));
      },
    ),
  );

  Widget audienceRow(String key) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: .12),
        ),
      ),
    ),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 6,
      children: [
        Text(
          portfolioSections[key]!,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Semantics(
          label: 'Who can see ${portfolioSections[key]}',
          child: audiencePicker(
            draft.visibility[key]!,
            (v) => draft.visibility[key] = v,
          ),
        ),
      ],
    ),
  );

  Widget coding(String key) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextFormField(
      initialValue: key == 'leetcode' ? draft.leet : draft.codeforces,
      autocorrect: false,
      enableSuggestions: false,
      maxLength: 160,
      decoration: InputDecoration(
        labelText: '${portfolioSections[key]} username or profile URL',
        prefixIcon: const Icon(Icons.code_rounded),
        counterText: '',
      ),
      validator: (v) => codingHandle(key, v ?? '') == null
          ? 'Enter a valid ${portfolioSections[key]} username or profile link.'
          : null,
      onChanged: (v) => change(() {
        if (key == 'leetcode') {
          draft.leet = v;
        } else {
          draft.codeforces = v;
        }
      }),
    ),
  );

  Widget editor() => Form(
    key: form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          initialValue: draft.handle,
          autocorrect: false,
          enableSuggestions: false,
          maxLength: 30,
          decoration: const InputDecoration(
            prefixText: '@',
            labelText: 'Profile handle',
            helperText: 'Lowercase letters, digits, underscores and hyphens',
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9_-]')),
            TextInputFormatter.withFunction(
              (old, next) => next.copyWith(text: next.text.toLowerCase()),
            ),
          ],
          validator: (v) =>
              v != null && v.isNotEmpty && !validPortfolioHandle(v)
              ? 'Start with a letter or number. Use at least 3 characters.'
              : null,
          onChanged: (v) => change(() => draft.handle = v),
        ),
        heading('Who can open the profile?'),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Icon(
              draft.audience == Audience.public
                  ? Icons.public
                  : Icons.business_outlined,
            ),
            audiencePicker(
              draft.audience,
              (v) => draft.audience = v,
              whole: true,
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (draft.audience == Audience.companies)
          const Text(
            'Only verified companies can open this page, even for sections set to Everyone.',
          ),
        Text(
          'Your name, handle and college appear when you publish. Your email and roll number are never added automatically.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        heading('Theme'),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final style in portfolioStyles)
              ChoiceChip(
                avatar: Icon(
                  style.icon,
                  color: style.accent(context),
                  size: 18,
                ),
                label: Text(style.label),
                showCheckmark: false,
                selectedColor: style.accent(context).withValues(alpha: .18),
                selected: style == draft.style,
                onSelected: (_) => change(() => draft.style = style),
              ),
          ],
        ),
        heading('Introduction'),
        TextFormField(
          controller: intro,
          minLines: 5,
          maxLines: 12,
          maxLength: 4000,
          onChanged: (v) => change(() => draft.intro = v),
          decoration: const InputDecoration(
            hintText: '# What I build\n- My latest project\n{{skills}}',
            alignLabelWithHint: true,
          ),
        ),
        const Text(
          'Use # or ## for headings and - for bullets. Insert a section below to change its order. Hidden sections stay hidden.',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final key in ['skills', 'projects', 'clubs', 'achievements'])
              ActionChip(label: Text('{{$key}}'), onPressed: () => insert(key)),
          ],
        ),
        audienceRow('readme'),
        const SizedBox(height: 6),
        Text(
          'Anything you type here follows the introduction setting, including pasted links.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        heading('Coding profiles'),
        const Text(
          'Add your public handles. These links are self-reported. Visibility settings only control what UniLoop shows.',
        ),
        for (final key in ['leetcode', 'codeforces']) ...[
          coding(key),
          audienceRow(key),
        ],
        heading('Other sections'),
        const Text(
          'These come from My Profile. Choose what to include, then publish.',
        ),
        for (final key in portfolioSections.keys)
          if (!['readme', 'leetcode', 'codeforces'].contains(key))
            audienceRow(key),
        const SizedBox(height: 14),
        const Text(
          'Verified companies means all approved recruiter accounts. Drive permissions still apply to your resume.',
        ),
      ],
    ),
  );

  Widget preview([StateSetter? redraw]) {
    final data = draft.preview(widget.student, company: company);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Preview as',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Public')),
            ButtonSegment(value: true, label: Text('Company')),
          ],
          selected: {company},
          onSelectionChanged: (values) {
            setState(() => company = values.single);
            redraw?.call(() {});
          },
        ),
        const SizedBox(height: 16),
        if (data == null)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: Column(
                children: [
                  Icon(Icons.lock_outline, size: 30),
                  SizedBox(height: 10),
                  Text(
                    'This profile is hidden from students and visitors.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          PortfolioView(data: data),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Public profile'),
      actions: [
        IconButton(
          tooltip: 'Preview profile',
          icon: const Icon(Icons.visibility_outlined),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            showDragHandle: true,
            builder: (_) => StatefulBuilder(
              builder: (context, redraw) => SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: preview(redraw),
              ),
            ),
          ),
        ),
      ],
    ),
    body: SafeArea(
      child: AbsorbPointer(
        absorbing: busy,
        child: SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (published == null)
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.lock_outline),
                      title: Text('Private draft'),
                      subtitle: Text(
                        'Only you can see this until you publish.',
                      ),
                    )
                  else
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Live · @$published',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (kIsWeb)
                          TextButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(
                                  text: '${Uri.base.origin}/#/@$published',
                                ),
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Profile link copied.'),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.link),
                            label: const Text('Copy link'),
                          ),
                        TextButton(
                          onPressed: () => submit('unpublish'),
                          child: const Text('Unpublish'),
                        ),
                      ],
                    ),
                  if (published != null)
                    const Text(
                      'Publish to apply any edits, including privacy changes. Unpublish to hide the live page immediately.',
                    ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, box) => box.maxWidth >= 860
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: editor()),
                              const SizedBox(width: 36),
                              Expanded(child: preview()),
                            ],
                          )
                        : Column(
                            children: [
                              editor(),
                              const SizedBox(height: 24),
                              preview(),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (busy) const LinearProgressIndicator(),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: busy || !dirty ? null : () => submit('draft'),
                  child: const Text('Save draft'),
                ),
                FilledButton(
                  onPressed: busy ? null : () => submit('publish'),
                  child: const Text('Publish'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
