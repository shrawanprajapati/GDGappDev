const _branches = {
  'ce': 'Civil Engineering',
  'cse': 'Computer Science and Engineering',
  'che': 'Chemical Engineering',
  'mc': 'Mathematics and Computing',
  'ee': 'Electrical Engineering',
  'me': 'Mechanical Engineering',
  'mems': 'Metallurgical Engineering and Materials Science',
  'sse': 'Space Sciences and Engineering',
  'ep': 'Engineering Physics',
  'bdes': 'Design',
};

Map<String, String>? academicDetails(String email) {
  final match = RegExp(
    r'^([a-z]+)([0-9]{9})@iiti\.ac\.in$',
  ).firstMatch(email.toLowerCase());
  final branch = _branches[match?.group(1)];
  if (branch == null || match == null) return null;
  final roll = match.group(2)!;
  return {
    'branch': branch,
    'rollNumber': roll,
    'batch': '20${roll.substring(0, 2)}',
  };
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
