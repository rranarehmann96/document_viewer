class DocumentModel {
  final String name;
  final String path;
  final String type;
  final int size;
  final DateTime date;

  DocumentModel({
    required this.name,
    required this.path,
    required this.type,
    required this.size,
    required this.date,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      name: json['name'] ?? '',
      path: json['path'] ?? '',
      type: json['type'] ?? '',
      size: json['size'] ?? 0,
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'path': path,
      'type': type,
      'size': size,
      'date': date.toIso8601String(),
    };
  }
}

