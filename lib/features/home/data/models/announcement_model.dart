class AnnouncementModel {
  final String id;
  final String title;
  final String message;
  final String priority;
  final bool isPublished;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.message,
    required this.priority,
    required this.isPublished,
    this.createdAt,
    this.updatedAt,
  });

  factory AnnouncementModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return AnnouncementModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      priority:
      json['priority']?.toString() ?? 'normal',
      isPublished:
      json['isPublished'] == true,
      createdAt:
      json['createdAt'] != null
          ? DateTime.tryParse(
        json['createdAt'].toString(),
      )
          : null,
      updatedAt:
      json['updatedAt'] != null
          ? DateTime.tryParse(
        json['updatedAt'].toString(),
      )
          : null,
    );
  }
}