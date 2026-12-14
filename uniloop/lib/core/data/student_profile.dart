// The app currently ships one campus dashboard. Keep other colleges' data
// out of IIT Indore screens until their dashboards are available.
Map<String, dynamic>? campusDetails(List<dynamic> access, String slug) {
  for (final row in access.cast<Map<String, dynamic>>()) {
    if (row['slug'] != slug ||
        !const {
          'campus_email',
          'manual',
        }.contains(row['verification_method'])) {
      continue;
    }
    return {
      'collegeId': row['college_id'] as String,
      'collegeName': row['college_name'] as String,
      'verificationMethod': row['verification_method'],
      if (row['roll_number'] != null &&
          row['branch'] != null &&
          row['batch'] != null) ...{
        'branch': row['branch'],
        'rollNumber': row['roll_number'],
        'batch': row['batch'],
      },
    };
  }
  return null;
}

const profileColumns = {
  'name': 'display_name',
  'bio': 'bio',
  'about': 'about',
  'github': 'github',
  'linkedin': 'linkedin',
  'skills': 'skills',
  'interests': 'interests',
  'clubs': 'clubs',
  'achievements': 'achievements',
  'projects': 'projects',
  'resumeName': 'resume_reference',
};

Map<String, dynamic> profileChanges(Map<String, dynamic> edits) => {
  for (final field in profileColumns.entries)
    if (edits.containsKey(field.key)) field.value: edits[field.key],
};
