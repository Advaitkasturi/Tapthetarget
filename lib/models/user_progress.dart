class UserProgress {
  final int highestClearedLevel;

  UserProgress({required this.highestClearedLevel});

  factory UserProgress.fromMap(Map<String, dynamic> data) {
    return UserProgress(
      highestClearedLevel: data['highestClearedLevel'] ?? 1,
    );
  }
}
