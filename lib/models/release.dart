class Release {
  final String title;
  final DateTime releaseDate;
  final String coverUrl;
  final String? description;
  final String? publisher;
  bool isRead;
  bool isOwned;
  bool isOrdered;
  DateTime? dateRead;

  Release({
    required this.title,
    required this.releaseDate,
    required this.coverUrl,
    this.description,
    this.publisher,
    this.isRead = false,
    this.isOwned = false,
    this.isOrdered = false,
    this.dateRead
  });

  factory Release.fromJson(Map<String, dynamic> json) {
    return Release(
      title: json['title'],
      releaseDate: DateTime.parse(json['releaseDate']),
      coverUrl: json['coverUrl'],
      description: json['description'],
      publisher: json['publisher'],
      isRead: json['read'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'releaseDate': releaseDate.toIso8601String(),
      'coverUrl': coverUrl,
      'publisher': publisher,
      'description': description,
      'isRead': isRead,
    };
  }
}
