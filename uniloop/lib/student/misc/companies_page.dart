import 'package:flutter/material.dart';
import 'student_opportunities_page.dart';

class CompaniesPage extends StatelessWidget {
  const CompaniesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const StudentOpportunitiesPage(
      kind: 'Company',
      title: 'Companies',
      subtitle: 'Discover teams building the future',
      heroTitle: 'Meet your next opportunity.',
      heroIcon: Icons.business_center_outlined,
    );
  }
}
