class VideoBookmark {
  // Position in seconds
  final int timestamp;
  final String name;
  final DateTime createdAt;
  final int sortOrder;

  VideoBookmark({
    required this.timestamp,
    this.name = '',
    DateTime? createdAt,
    int? sortOrder,
  })  : createdAt = createdAt ?? DateTime.now(),
        sortOrder = sortOrder ?? timestamp;

  // Format timestamp as HH:MM:SS or MM:SS
  String get formattedTimestamp {
    final hours = timestamp ~/ 3600;
    final minutes = (timestamp % 3600) ~/ 60;
    final seconds = timestamp % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'sortOrder': sortOrder,
    };
  }

  factory VideoBookmark.fromJson(Map<String, dynamic> json) {
    return VideoBookmark(
      timestamp: json['timestamp'] as int,
      name: json['name'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      sortOrder: json['sortOrder'] as int? ?? json['timestamp'] as int,
    );
  }

  VideoBookmark copyWith({
    int? timestamp,
    String? name,
    DateTime? createdAt,
    int? sortOrder,
  }) {
    return VideoBookmark(
      timestamp: timestamp ?? this.timestamp,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  String toString() {
    return 'VideoBookmark(timestamp: $timestamp, name: $name, formattedTime: $formattedTimestamp)';
  }
}
