class SchemeModel {
  final String id;
  final String? title;
  final String? description;
  final String? eligibility;
  final String? benefits;
  final String? howToApply;
  final String? websiteUrl;
  final DateTime? publishedAt;
  final String? category;

  SchemeModel({
    required this.id,
    this.title,
    this.description,
    this.eligibility,
    this.benefits,
    this.howToApply,
    this.websiteUrl,
    this.publishedAt,
    this.category,
  });

  factory SchemeModel.fromJson(Map<String, dynamic> json) {
    return SchemeModel(
      id: json['id']?.toString() ?? '',
      title: json['title'],
      description: json['description'],
      eligibility: json['eligibility'],
      benefits: json['benefits'],
      howToApply: json['howToApply'],
      websiteUrl: json['websiteUrl'],
      publishedAt: json['publishedAt'] != null 
          ? DateTime.tryParse(json['publishedAt']) ?? DateTime(2000)
          : null,
      category: json['category'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'eligibility': eligibility,
      'benefits': benefits,
      'howToApply': howToApply,
      'websiteUrl': websiteUrl,
      'publishedAt': publishedAt?.toIso8601String(),
      'category': category,
    };
  }

  // Helper method to check if scheme is recent (published within last 30 days)
  bool get isRecent {
    if (publishedAt == null) return false;
    return DateTime.now().difference(publishedAt!).inDays <= 30;
  }

  // Helper method to get formatted published date
  String get formattedDate {
    if (publishedAt == null) return 'Date not available';
    return '${publishedAt!.day}/${publishedAt!.month}/${publishedAt!.year}';
  }
}