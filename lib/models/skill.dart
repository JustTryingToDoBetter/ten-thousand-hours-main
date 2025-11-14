class Skill {
  final String id;
  final String name;
  final String category; // e.g., "Music", "Language", "Sports", "Coding"
  final DateTime createdAt;
  final double totalHours;
  final String? emoji; // Optional emoji icon
  final int colorValue; // For unique color per skill

  Skill({
    required this.id,
    required this.name,
    required this.category,
    required this.createdAt,
    this.totalHours = 0.0,
    this.emoji,
    this.colorValue = 0xFF9A4CFF, // Default neon purple
  });

  // Factory constructor from JSON
  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      totalHours: (json['totalHours'] as num?)?.toDouble() ?? 0.0,
      emoji: json['emoji'] as String?,
      colorValue: json['colorValue'] as int? ?? 0xFF9A4CFF,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'totalHours': totalHours,
      'emoji': emoji,
      'colorValue': colorValue,
    };
  }

  // Copy with method for immutable updates
  Skill copyWith({
    String? id,
    String? name,
    String? category,
    DateTime? createdAt,
    double? totalHours,
    String? emoji,
    int? colorValue,
  }) {
    return Skill(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      totalHours: totalHours ?? this.totalHours,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  // Helper to get progress percentage (towards 10,000 hours)
  double get progressPercentage => (totalHours / 10000.0).clamp(0.0, 1.0);

  // Helper to format hours display
  String get formattedHours {
    if (totalHours < 1) {
      return '${(totalHours * 60).round()}m';
    } else if (totalHours < 100) {
      return '${totalHours.toStringAsFixed(1)}h';
    } else {
      return '${totalHours.toStringAsFixed(0)}h';
    }
  }
}
