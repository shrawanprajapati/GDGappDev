import 'package:flutter/material.dart';
import 'student_opportunities_page.dart';

class InternshipPage extends StatelessWidget {
  const InternshipPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const StudentOpportunitiesPage(
      kind: 'Internship',
      title: 'Internships',
      subtitle: 'Build experience before graduation',
      heroTitle: 'Find work that grows with you.',
      heroIcon: Icons.work_outline,
    );
  }
}
