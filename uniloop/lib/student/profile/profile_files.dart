import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/data/student_files.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.files, required this.size});
  final StudentFiles? files;
  final double size;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: files ?? const AlwaysStoppedAnimation(0),
    builder: (context, _) {
      final photo = files?.photo;
      final url = files?.googleUrl;
      final fallback = Icon(Icons.person_outline, size: size / 2);
      return CircleAvatar(
        radius: size / 2,
        child: ClipOval(
          child: SizedBox.square(
            dimension: size,
            child: photo != null
                ? Image.memory(
                    photo,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => fallback,
                  )
                : url != null
                ? Image.network(
                    url,
                    fit: BoxFit.cover,
                    webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                    errorBuilder: (_, _, _) => fallback,
                  )
                : fallback,
          ),
        ),
      );
    },
  );
}

class ProfileFiles extends StatelessWidget {
  const ProfileFiles({
    super.key,
    required this.files,
    this.resume = false,
    this.reference,
  });
  final StudentFiles files;
  final bool resume;
  final String? reference;

  Future<void> run(BuildContext context, Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is FormatException
                ? error.message
                : 'Could not complete the file action. Please try again.',
          ),
        ),
      );
    }
  }

  Future<void> openResume(BuildContext context) async {
    final url = await files.resumes.createSignedUrl(files.pdfPath, 120);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Your résumé'),
        content: const Text('This private link expires in two minutes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final opened = await launchUrl(
                Uri.parse(url),
                mode: LaunchMode.externalApplication,
              );
              if (dialog.mounted) Navigator.pop(dialog);
              if (!opened && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Unable to open PDF.')),
                );
              }
            },
            child: const Text('Open PDF'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: files,
    builder: (context, _) {
      final locked = files.busy || files.loading;
      final upload = TextButton.icon(
        icon: Icon(resume ? Icons.upload_file : Icons.photo_camera_outlined),
        label: Text(
          resume
              ? (files.hasResume ? 'Replace PDF' : 'Upload PDF')
              : 'Change photo',
        ),
        onPressed: locked
            ? null
            : () => run(context, () async {
                final saved = await files.pickAndUpload(pdf: resume);
                if (saved && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        resume ? 'Résumé saved.' : 'Photo updated.',
                      ),
                    ),
                  );
                }
              }),
      );
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            if (resume) ...[
              Text(
                files.hasResume
                    ? 'resume.pdf · Private'
                    : 'Private PDF · Up to 10 MB',
              ),
              if (!files.hasResume &&
                  reference != null &&
                  reference!.isNotEmpty)
                Text('Previous reference: $reference'),
            ],
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                upload,
                if (resume && files.hasResume)
                  TextButton.icon(
                    onPressed: locked
                        ? null
                        : () => run(context, () => openResume(context)),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('View PDF'),
                  ),
                if (!resume && files.photo != null)
                  TextButton(
                    onPressed: locked
                        ? null
                        : () => run(context, files.restoreGoogle),
                    child: Text(
                      files.googleUrl == null
                          ? 'Remove photo'
                          : 'Use Google photo',
                    ),
                  ),
              ],
            ),
            if (locked) const LinearProgressIndicator(),
            if (files.failed)
              TextButton(
                onPressed: locked ? null : files.refresh,
                child: const Text('Could not load files. Retry'),
              ),
          ],
        ),
      );
    },
  );
}
