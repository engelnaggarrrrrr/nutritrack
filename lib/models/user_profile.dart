class UserProfile {
  final String uid;
  final String name;
  final String email;
  final int dailyCalorieGoal;
  final String? photoUrl;

  UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.dailyCalorieGoal = 2000,
    this.photoUrl,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map, String uid) {
    return UserProfile(
      uid: uid,
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      dailyCalorieGoal: (map['dailyCalorieGoal'] as num?)?.toInt() ?? 2000,
      photoUrl: map['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'dailyCalorieGoal': dailyCalorieGoal,
      'photoUrl': photoUrl,
    };
  }

  UserProfile copyWith({
    String? name,
    int? dailyCalorieGoal,
    String? photoUrl,
  }) {
    return UserProfile(
      uid: uid,
      name: name ?? this.name,
      email: email,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
