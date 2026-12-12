/// Passwala – User Activity Log Model
///
/// Encapsulates audit log metadata for user account security (Screen 102).
/// Strictly non-sensitive; no raw credential storage.
class UserActivityModel {
  final String id;
  final String title;
  final String description;
  final String type; // 'Login Activity', 'Profile Changes', 'Security Activity'
  final DateTime dateTime;
  final String? deviceInfo;
  final String? location;

  const UserActivityModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.dateTime,
    this.deviceInfo,
    this.location,
  });
}

/// In-memory session store for user security activity logs.
/// Strictly empty by default to preserve zero-fake-data policy.
class UserActivitySession {
  static final List<UserActivityModel> logs = [];
}
