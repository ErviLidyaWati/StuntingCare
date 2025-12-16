class EducationArticleModel {
  final String id;
  final String? categoryId;
  final String title;
  final String content;
  final String? thumbnail;
  final String? author;
  final int? readTime;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool? isBookmarked;
  final String? categoryName;

  EducationArticleModel({
    required this.id,
    this.categoryId,
    required this.title,
    required this.content,
    this.thumbnail,
    this.author,
    this.readTime,
    required this.createdAt,
    required this.updatedAt,
    this.isBookmarked,
    this.categoryName,
  });

  factory EducationArticleModel.fromJson(Map<String, dynamic> json) {
    return EducationArticleModel(
      id: json['id'],
      categoryId: json['category_id'],
      title: json['title'],
      content: json['content'],
      thumbnail: json['thumbnail'],
      author: json['author'],
      readTime: json['read_time'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      isBookmarked: json['is_bookmarked'],
      categoryName: json['category_name'],
    );
  }
}