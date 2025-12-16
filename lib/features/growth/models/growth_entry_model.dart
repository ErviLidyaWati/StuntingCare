class GrowthEntryModel {
  final String id;
  final String childId;
  final DateTime measurementDate;
  final int ageMonths;
  final double weightKg;
  final double heightCm;
  final double? headCircumferenceCm;
  final double? zScoreWfa;
  final double? zScoreLhfa;
  final double? zScoreWfl;
  final double? zScoreBmi;
  final String? statusGizi;
  final List<String>? recommendations;
  final Map<String, dynamic>? classification;
  final DateTime createdAt;
  final DateTime updatedAt;

  GrowthEntryModel({
    required this.id,
    required this.childId,
    required this.measurementDate,
    required this.ageMonths,
    required this.weightKg,
    required this.heightCm,
    this.headCircumferenceCm,
    this.zScoreWfa,
    this.zScoreLhfa,
    this.zScoreWfl,
    this.zScoreBmi,
    this.statusGizi,
    this.recommendations,
    this.classification,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GrowthEntryModel.fromJson(Map<String, dynamic> json) {
    return GrowthEntryModel(
      id: json['id'],
      childId: json['child_id'],
      measurementDate: DateTime.parse(json['measurement_date']),
      ageMonths: json['age_months'] is int
          ? json['age_months']
          : int.parse(json['age_months'].toString()),
      weightKg: _parseDouble(json['weight_kg']) ?? 0.0,
      heightCm: _parseDouble(json['height_cm']) ?? 0.0,
      headCircumferenceCm: _parseDouble(json['head_circumference_cm']),
      zScoreWfa: _parseDouble(json['z_score_wfa']),
      zScoreLhfa: _parseDouble(json['z_score_lhfa']),
      zScoreWfl: _parseDouble(json['z_score_wfl']),
      zScoreBmi: _parseDouble(json['z_score_bmi']),
      statusGizi: json['status_gizi'],
      recommendations: json['recommendations'] != null
          ? List<String>.from(json['recommendations'])
          : null,
      classification: json['classification'],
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
      'child_id': childId,
      'measurement_date': measurementDate.toIso8601String().split('T')[0],
      'weight_kg': weightKg,
      'height_cm': heightCm,
      'head_circumference_cm': headCircumferenceCm,
    };
  }
}