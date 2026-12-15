import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/data/student_profile.dart';

class ResumeLink extends StatefulWidget {
  const ResumeLink({super.key, required this.reference, required this.onSave});
  final String reference;
  final Future<void> Function(String) onSave;

  @override
  State<ResumeLink> createState() => _ResumeLinkState();
}

class _ResumeLinkState extends State<ResumeLink> {
  final input = TextEditingController();
  bool editing = false;
  bool saving = false;
  String? error;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> save({bool remove = false}) async {
    if (saving) return;
    final link = resumeLink(input.text);
    if (!remove && link == null) {
      setState(
        () => error = 'Paste a Google Drive file or Google Docs share link.',
      );
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await widget.onSave(remove ? '' : link.toString());
      if (!mounted) return;
      setState(() => editing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(remove ? 'Resume link removed.' : 'Resume link saved.'),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Could not save. Check your connection and retry.',
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> open(Uri link) async {
    try {
      if (await launchUrl(link, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (mounted) {
      setState(
        () => error = 'Unable to open the link. Check it in Google Drive.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final link = resumeLink(widget.reference);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withValues(alpha: .22)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.link, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Google Drive',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Only the link is saved. Give intended readers Viewer access in Drive.',
            ),
            const SizedBox(height: 10),
            if (editing)
              TextField(
                autofocus: true,
                controller: input,
                enabled: !saving,
                keyboardType: TextInputType.url,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: 'Resume link',
                  hintText: 'https://drive.google.com/file/d/…',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => save(),
              ),
            if (error != null)
              Text(error!, style: TextStyle(color: theme.colorScheme.error)),
            if (saving) const LinearProgressIndicator(),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (editing) ...[
                  FilledButton(
                    onPressed: saving ? null : save,
                    child: const Text('Save link'),
                  ),
                  TextButton(
                    onPressed: saving
                        ? null
                        : () => setState(() {
                            editing = false;
                            error = null;
                          }),
                    child: const Text('Cancel'),
                  ),
                ] else ...[
                  if (link != null)
                    FilledButton.icon(
                      onPressed: saving ? null : () => open(link),
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('Open resume'),
                    ),
                  OutlinedButton(
                    onPressed: saving
                        ? null
                        : () => setState(() {
                            input.text = link?.toString() ?? '';
                            error = null;
                            editing = true;
                          }),
                    child: Text(link == null ? 'Add Drive link' : 'Edit link'),
                  ),
                  if (widget.reference.isNotEmpty)
                    TextButton(
                      onPressed: saving ? null : () => save(remove: true),
                      child: const Text('Remove link'),
                    ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
