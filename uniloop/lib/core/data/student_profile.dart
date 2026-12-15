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

Uri? resumeLink(String? value) {
  final text = value?.trim() ?? '';
  if (text.length > 2048 || RegExp(r'\s').hasMatch(text)) return null;
  final uri = Uri.tryParse(text);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.userInfo.isNotEmpty ||
      uri.hasPort ||
      !text.toLowerCase().startsWith('https://${uri.host}/')) {
    return null;
  }
  final drive = uri.host == 'drive.google.com';
  if (!drive && uri.host != 'docs.google.com') return null;
  if (drive && uri.path == '/open') {
    return RegExp(r'^id=[a-zA-Z0-9_-]+(&.*)?$').hasMatch(uri.query)
        ? uri
        : null;
  }
  final prefix = drive ? '/file/' : '/document/';
  if (!uri.path.startsWith(prefix)) return null;
  return RegExp(
        r'^(u/[0-9]+/)?d/[a-zA-Z0-9_-]+(/(view|preview|edit)?)?$',
      ).hasMatch(uri.path.substring(prefix.length))
      ? uri
      : null;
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
