import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../club/themes/club_style.dart';
import 'portfolio.dart';

class SharedPortfolioPage extends StatefulWidget {
  const SharedPortfolioPage({
    super.key,
    required this.client,
    required this.handle,
  });
  final SupabaseClient client;
  final String handle;
  @override
  State<SharedPortfolioPage> createState() => _SharedPortfolioPageState();
}

class _SharedPortfolioPageState extends State<SharedPortfolioPage> {
  Future<Map<String, dynamic>?> load() async {
    final result = await widget.client.rpc(
      'read_portfolio',
      params: {'p_handle': widget.handle},
    );
    return result as Map<String, dynamic>?;
  }

  late Future<Map<String, dynamic>?> page = load();
  void refresh() => setState(() => page = load());
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('UniLoop'),
      leading: Navigator.canPop(context)
          ? null
          : IconButton(
              tooltip: 'UniLoop home',
              onPressed: () => Navigator.pushReplacementNamed(context, '/'),
              icon: const Icon(Icons.home_outlined),
            ),
      actions: [
        IconButton(
          tooltip: 'Refresh profile',
          onPressed: refresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: SafeArea(
      child: FutureBuilder(
        key: ObjectKey(page),
        future: page,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: refresh,
                child: const Text('Could not load profile · Retry'),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data == null) {
            return const Center(child: Text('This profile is unavailable.'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: PortfolioView(data: snapshot.data!),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class PortfolioView extends StatelessWidget {
  const PortfolioView({super.key, required this.data});
  final Map<String, dynamic> data;

  Future<void> open(BuildContext context, Uri link) async {
    try {
      if (await launchUrl(link, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = ClubStyle.resolve(data['theme']);
    final accent = style.accent(context);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final fields = data['fields'] as Map;
    final shown = <String>{};
    final blocks = <Widget>[];

    void section(String key) {
      if (key == 'readme' ||
          !portfolioSections.containsKey(key) ||
          !shown.add(key)) {
        return;
      }
      final raw = fields[key];
      if (raw == null ||
          (raw is String && raw.trim().isEmpty) ||
          (raw is List && raw.isEmpty)) {
        return;
      }
      final name = portfolioSections[key]!;
      Widget body;
      if (raw is List && key == 'projects') {
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            for (final project in raw.whereType<Map>())
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project['title']?.toString() ?? '',
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if ((project['desc'] ?? '') != '')
                    Text(project['desc'].toString()),
                  if ((project['tech'] ?? '') != '')
                    Text(
                      project['tech'].toString(),
                      style: text.labelLarge?.copyWith(color: accent),
                    ),
                ],
              ),
          ],
        );
      } else if (raw is List) {
        body = Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final value in raw.whereType<String>())
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  value,
                  style: text.labelLarge?.copyWith(color: accent),
                ),
              ),
          ],
        );
      } else if (key == 'branch' || key == 'batch') {
        body = Text(raw.toString(), style: text.titleMedium);
      } else {
        final link = portfolioLink(key, raw.toString());
        if (link == null) return;
        final coding = key == 'leetcode' || key == 'codeforces';
        body = Wrap(
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: () => open(context, link),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text(
                coding ? '@$raw' : 'Open $name',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (coding) Text('Self-reported', style: text.bodySmall),
          ],
        );
      }
      blocks.add(
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent.withValues(alpha: .18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: text.titleSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              body,
            ],
          ),
        ),
      );
    }

    // Only render plain text and known blocks from the already filtered response.
    final token = RegExp(r'^\{\{([a-z]+)\}\}$');
    for (final line
        in (fields['readme'] as String? ?? '')
            .split('\n')
            .map((l) => l.trim())
            .where((l) => l.isNotEmpty)) {
      final match = token.firstMatch(line);
      if (match != null) {
        section(match[1]!);
        continue;
      }
      final heading = line.startsWith('# ') || line.startsWith('## ');
      final bullet = line.startsWith('- ');
      blocks.add(
        Text(
          heading
              ? line.substring(line.indexOf(' ') + 1)
              : bullet
              ? '•  ${line.substring(2)}'
              : line,
          style: heading
              ? (line.startsWith('## ') ? text.titleMedium : text.titleLarge)
                    ?.copyWith(fontWeight: FontWeight.w800)
              : text.bodyLarge?.copyWith(height: 1.45),
        ),
      );
    }
    for (final key in portfolioSections.keys) {
      section(key);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        ClubBanner(
          style: style,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 22),
            child: FractionallySizedBox(
              widthFactor: .78,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '@${data['handle']}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    data['name'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    data['college'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ...blocks,
      ],
    );
  }
}
