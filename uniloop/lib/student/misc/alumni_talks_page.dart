import 'package:flutter/material.dart';
import 'student_opportunities_page.dart';

class AlumniTalksPage extends StatelessWidget {
  const AlumniTalksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const StudentOpportunitiesPage(
      kind: 'Alumni talk',
      title: 'Alumni Talks',
      subtitle: 'Learn from people a few steps ahead',
      heroTitle: 'Borrow perspective, build confidence.',
      heroIcon: Icons.mic_none_outlined,
    );
  }
}
