import '../../domain/entities/user_profile.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.id,
    required super.gender,
    required super.age,
    required super.heightCm,
    required super.weightKg,
    required super.createdAt,
  });

  factory UserProfileModel.fromMap(Map<String, Object?> map) {
    return UserProfileModel(
      id: map['id'] as int,
      gender: Gender.values.byName(map['gender'] as String),
      age: map['age'] as int,
      heightCm: (map['height_cm'] as num).toDouble(),
      weightKg: (map['weight_kg'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  factory UserProfileModel.fromEntity(UserProfile profile) {
    return UserProfileModel(
      id: profile.id,
      gender: profile.gender,
      age: profile.age,
      heightCm: profile.heightCm,
      weightKg: profile.weightKg,
      createdAt: profile.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'gender': gender.name,
      'age': age,
      'height_cm': heightCm,
      'weight_kg': weightKg,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
