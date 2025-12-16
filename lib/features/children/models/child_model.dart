class ChildModel {
  final String id;
  final String userId;
  final String name;
  final String gender;
  final DateTime dateOfBirth;
  final double? birthWeight;
  final double? birthLength;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChildModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.gender,
    required this.dateOfBirth,
    this.birthWeight,
    this.birthLength,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      gender: json['gender'],
      dateOfBirth: DateTime.parse(json['date_of_birth']),
      birthWeight: _parseDouble(json['birth_weight']),
      birthLength: _parseDouble(json['birth_length']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  // Helper method to safely parse double from dynamic value
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;

    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value);
    }

    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'gender': gender,
      'date_of_birth': dateOfBirth.toIso8601String().split('T')[0],
      'birth_weight': birthWeight,
      'birth_length': birthLength,
    };
  }

  int get ageInMonths {
    final now = DateTime.now();
    final years = now.year - dateOfBirth.year;
    final months = now.month - dateOfBirth.month;
    return years * 12 + months;
  }

  String get ageString {
    final months = ageInMonths;
    if (months < 12) {
      return '$months bulan';
    } else {
      final years = months ~/ 12;
      final remainingMonths = months % 12;
      if (remainingMonths == 0) {
        return '$years tahun';
      }
      return '$years tahun $remainingMonths bulan';
    }
  }
}