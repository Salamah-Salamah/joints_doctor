import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class UserModel {
  @HiveField(0)
  final String gender;
  
  @HiveField(1)
  final bool isMarried;
  
  @HiveField(2)
  final int? childrenCount;
  
  @HiveField(3)
  final DateTime birthDate;
  
  @HiveField(4)
  final String fullName; // replaced phoneNumber -> fullName
  
  @HiveField(5)
  final int age; // kept for backward-compatibility with Hive storage

  UserModel({
    required this.gender,
    required this.isMarried,
    this.childrenCount,
    required this.birthDate,
    required this.fullName,
    required this.age,
  });

  // Calculate age from birth date (used when saving initially or if needed)
  static int calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month || 
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  // Computed getter — always returns up-to-date age based on birthDate
  int get calculatedAge => calculateAge(birthDate);

  UserModel copyWith({
    String? gender,
    bool? isMarried,
    int? childrenCount,
    DateTime? birthDate,
    String? fullName,
    int? age,
  }) {
    return UserModel(
      gender: gender ?? this.gender,
      isMarried: isMarried ?? this.isMarried,
      childrenCount: childrenCount ?? this.childrenCount,
      birthDate: birthDate ?? this.birthDate,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
    );
  }
}
