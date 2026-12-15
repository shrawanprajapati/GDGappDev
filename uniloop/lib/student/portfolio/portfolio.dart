import '../../club/themes/club_style.dart';
import '../../core/data/student_profile.dart';

enum Audience {
  private('Only me'),
  companies('Verified companies'),
  public('Everyone');

  const Audience(this.label);
  final String label;

  static Audience parse(Object? value) =>
      values.firstWhere((v) => v.name == value, orElse: () => private);
}

const portfolioSections = {
  'readme': 'Introduction',
  'skills': 'Skills',
  'projects': 'Projects',
  'clubs': 'Clubs & councils',
  'achievements': 'Achievements',
  'branch': 'Branch',
  'batch': 'Batch',
  'github': 'GitHub',
  'linkedin': 'LinkedIn',
  'leetcode': 'LeetCode',
  'codeforces': 'Codeforces',
  'resume': 'Resume',
};

const portfolioStyles = [
  ClubStyle.orbit,
  ClubStyle.terminal,
  ClubStyle.bloom,
  ClubStyle.stage,
];

bool validPortfolioHandle(String value) =>
    RegExp(r'^[a-z0-9][a-z0-9_-]{2,29}$').hasMatch(value);

String? profileRoute(String? route) {
  if (route == null || !route.startsWith('/@')) return null;
  final handle = route.substring(2);
  return validPortfolioHandle(handle) ? handle : null;
}

String? codingHandle(String platform, String input) {
  final text = input.trim();
  if (text.isEmpty) return '';
  final leet = platform == 'leetcode';
  final uri = Uri.tryParse(text);
  var value = text;
  if (uri != null && uri.hasScheme) {
    final host = leet ? 'leetcode.com' : 'codeforces.com';
    if (uri.scheme != 'https' ||
        ![host, 'www.$host'].contains(uri.host) ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort) {
      return null;
    }
    final parts = uri.pathSegments.where((p) => p.isNotEmpty).toList();
    if (parts.length != 2 || parts.first != (leet ? 'u' : 'profile')) {
      return null;
    }
    value = parts.last;
  }
  final pattern = leet ? r'^[A-Za-z0-9_-]{1,40}$' : r'^[A-Za-z0-9_.-]{1,40}$';
  if (value == '.' || value == '..' || !RegExp(pattern).hasMatch(value)) {
    return null;
  }
  return value;
}

Uri? portfolioLink(String key, String value) {
  if (key == 'resume') return resumeLink(value);
  if (key == 'leetcode' || key == 'codeforces') {
    final handle = codingHandle(key, value);
    if (handle == null || handle.isEmpty) return null;
    return key == 'leetcode'
        ? Uri.https('leetcode.com', '/u/$handle/')
        : Uri.https('codeforces.com', '/profile/$handle');
  }
  if (key != 'github' && key != 'linkedin') return null;
  final uri = Uri.tryParse(value);
  final host = key == 'github' ? 'github.com' : 'linkedin.com';
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.userInfo.isNotEmpty ||
      uri.hasPort ||
      ![host, 'www.$host'].contains(uri.host)) {
    return null;
  }
  return uri;
}

class PortfolioDraft {
  PortfolioDraft.from(Map data)
    : handle = data['handle'] ?? '',
      intro = data['readme'] ?? '',
      leet = data['leetcode'] ?? '',
      codeforces = data['codeforces'] ?? '',
      audience = data['audience'] == 'public'
          ? Audience.public
          : Audience.companies,
      style = portfolioStyles.firstWhere(
        (s) => s.name == data['theme'],
        orElse: () => ClubStyle.orbit,
      ),
      visibility = {
        for (final k in portfolioSections.keys)
          k: Audience.parse(data['visibility']?[k]),
      };

  String handle, intro, leet, codeforces;
  Audience audience;
  ClubStyle style;
  final Map<String, Audience> visibility;

  Map<String, dynamic> toJson() => {
    'handle': handle,
    'audience': audience.name,
    'theme': style.name,
    'readme': intro,
    'leetcode': codingHandle('leetcode', leet),
    'codeforces': codingHandle('codeforces', codeforces),
    'visibility': visibility.map((k, v) => MapEntry(k, v.name)),
  };

  Map<String, dynamic>? preview(Map student, {required bool company}) {
    if (!company && audience != Audience.public) return null;
    final values = <String, dynamic>{
      ...student.cast<String, dynamic>(),
      'readme': intro,
      'leetcode': codingHandle('leetcode', leet),
      'codeforces': codingHandle('codeforces', codeforces),
      'resume': student['resumeName'],
      'projects': [
        for (final project
            in (student['projects'] as List? ?? []).whereType<Map>())
          {
            for (final k in ['title', 'desc', 'tech']) k: project[k],
          },
      ],
    };
    return {
      'name': student['name'],
      'college': student['collegeName'],
      'handle': handle,
      'theme': style.name,
      'fields': {
        for (final k in portfolioSections.keys)
          if (visibility[k] == Audience.public ||
              (company && visibility[k] == Audience.companies))
            k: values[k],
      },
    };
  }
}
