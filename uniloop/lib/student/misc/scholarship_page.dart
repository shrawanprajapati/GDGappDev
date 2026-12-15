import 'package:flutter/material.dart';
import 'student_opportunities_page.dart';

class ScholarshipPage extends StatelessWidget {
  const ScholarshipPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const StudentOpportunitiesPage(
      kind: 'Scholarship',
      title: 'Scholarships',
      subtitle: 'Funding for your next chapter',
      heroTitle: 'Let your work open doors.',
      heroIcon: Icons.school_outlined,
    );
  }
}
