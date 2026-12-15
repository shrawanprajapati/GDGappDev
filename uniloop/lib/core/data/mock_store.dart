import 'package:flutter/foundation.dart';

class MockStore extends ChangeNotifier {
  MockStore._();
  static MockStore _instance = MockStore._();
  static MockStore get instance => _instance;

  // Isolate local workspace state and never use the demo student's profile
  // for a connected account.
  Future<void> Function(Map<String, dynamic>)? _persist;

  static void beginStudentSession(
    String id,
    String name,
    String email, {
    Map<String, dynamic> details = const {},
    Future<void> Function(Map<String, dynamic>)? persist,
  }) {
    if (_instance.currentUserId == id) return;
    _instance = MockStore._()..currentUserId = id;
    _instance._persist = persist;
    _instance.users.insert(0, {
      'id': id,
      'name': name,
      'email': email,
      'role': 'Student',
      'bio': 'IIT Indore',
      'github': '',
      'linkedin': '',
      'skills': <String>[],
      'clubs': <String>[],
      'projects': <Map<String, dynamic>>[],
      ...details,
    });
  }

  static void endStudentSession(String id) {
    if (_instance.currentUserId == id) _instance = MockStore._();
  }

  // A local session is created only after a demo user or a connected account
  // explicitly enters the student area. There is no pre-seeded user.
  String? currentUserId;

  // 👈 Getter: Jo bhi logged in hai, uska data fetch karega
  Map<String, dynamic>? get currentUser {
    if (currentUserId == null) return null;
    try {
      return users.firstWhere((u) => u['id'] == currentUserId);
    } catch (e) {
      return null;
    }
  }

  final users = <Map<String, dynamic>>[];
  final projects = <Map<String, dynamic>>[];
  final teams = <Map<String, dynamic>>[];

  final applications = <Map<String, dynamic>>[];
  final tasks = <Map<String, dynamic>>[];
  final milestones = <Map<String, dynamic>>[];
  final notifications = <Map<String, dynamic>>[];
  final reports = <Map<String, dynamic>>[];
  final reminders = <Map<String, dynamic>>[];

  Future<void> updateCurrentUser(Map<String, dynamic> updatedData) async {
    if (currentUserId == null || this != instance) {
      throw StateError('Session changed');
    }
    await _persist?.call(updatedData);
    if (this != instance) throw StateError('Session changed');
    final index = users.indexWhere((u) => u['id'] == currentUserId);
    if (index != -1) {
      users[index].addAll(updatedData);
      notifyListeners();
    }
  }

  void addNotification({
    required String userId,
    required String type,
    required String text,
    String? route,
  }) {
    notifications.insert(0, {
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'userId': userId,
      'type': type,
      'text': text,
      'route': route,
      'read': false,
    });
    notifyListeners();
  }

  int unreadCount(String userId) => notifications
      .where((item) => item['userId'] == userId && item['read'] == false)
      .length;

  void markAllRead(String userId) {
    for (final item in notifications.where(
      (item) => item['userId'] == userId,
    )) {
      item['read'] = true;
    }
    notifyListeners();
  }

  void addProject(Map<String, dynamic> project) {
    projects.insert(0, project);
    notifyListeners();
  }

  void addReport(Map<String, dynamic> report) {
    reports.add(report);
    notifyListeners();
  }

  void addApplication(Map<String, dynamic> application) {
    applications.add(application);
    notifyListeners();
  }

  void addTask(Map<String, dynamic> task) {
    tasks.add(task);
    notifyListeners();
  }

  void addMilestone(Map<String, dynamic> milestone) {
    milestones.add(milestone);
    notifyListeners();
  }

  void addReminder(Map<String, dynamic> reminder) {
    reminders.insert(0, reminder);
    notifyListeners();
  }
}
