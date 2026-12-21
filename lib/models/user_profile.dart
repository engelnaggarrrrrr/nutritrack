class UserProfile {
  final String uid;
  final String name;
  final String email;
  final int dailyCalorieGoal;

  UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.dailyCalorieGoal = 2000,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map, String uid) {
    return UserProfile(
      uid: uid,
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      dailyCalorieGoal: (map['dailyCalorieGoal'] as num?)?.toInt() ?? 2000,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'dailyCalorieGoal': dailyCalorieGoal,
    };
  }
}
