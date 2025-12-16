class EducationCategoryModel {
  final String id;
  final String name;
  final String? icon;
  final String? description;
  final DateTime createdAt;

  EducationCategoryModel({
    required this.id,
    required this.name,
    this.icon,
    this.description,
    required this.createdAt,
  });

  factory EducationCategoryModel.fromJson(Map<String, dynamic> json) {
    return EducationCategoryModel(
      id: json['id'],
      name: json['name'],
      icon: json['icon'],
      description: json['description'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}