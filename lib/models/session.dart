class Session {
  final String id;
  final String skillId; // NEW: Links session to a specific skill
  final DateTime date;
  final double durationHours;
  final String notes;

  Session({
    required this.id,
    required this.skillId,
    required this.date,
    required this.durationHours,
    required this.notes,
  });

  // Factory constructor to create a Session from a JSON map (for loading)
  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id'],
      skillId: json['skillId'] ?? '', // Backward compatibility with old data
      date: DateTime.parse(json['date']),
      durationHours: json['durationHours'].toDouble(),
      notes: json['notes'],
    );
  }

  // Method to convert a Session to a JSON map (for saving)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'skillId': skillId,
      'date': date.toIso8601String(),
      'durationHours': durationHours,
      'notes': notes,
    };
  }

  // Helper to format duration display
  String get formattedDuration {
    final hours = durationHours.floor();
    final minutes = ((durationHours - hours) * 60).round();
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }
}