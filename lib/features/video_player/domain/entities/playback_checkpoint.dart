class PlaybackCheckpoint {
  final String lessonId;
  final int positionSeconds;
  final int totalDurationSeconds;
  final DateTime updatedAt;

  const PlaybackCheckpoint({
    required this.lessonId,
    required this.positionSeconds,
    required this.totalDurationSeconds,
    required this.updatedAt,
  });

  /// Checkpoint is considered valid if:
  /// 1. Position is at least 5 seconds into the video.
  /// 2. Total duration is valid (> 0).
  /// 3. Position has at least 10 seconds remaining before the video ends.
  /// 4. Position has not reached 95% of total duration (considered finished).
  bool get hasValidCheckpoint {
    if (positionSeconds < 5) return false;
    if (totalDurationSeconds <= 0) return false;
    if (positionSeconds >= totalDurationSeconds - 10) return false;
    if (positionSeconds / totalDurationSeconds >= 0.95) return false;
    return true;
  }

  String get formattedPosition => _formatDuration(positionSeconds);
  String get formattedTotalDuration => _formatDuration(totalDurationSeconds);

  static String _formatDuration(int seconds) {
    final d = Duration(seconds: seconds);
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (d.inHours > 0) {
      final h = d.inHours.toString();
      return '$h:$m:$s';
    }
    return '$m:$s';
  }

  Map<String, dynamic> toJson() => {
    'lesson_id': lessonId,
    'position_seconds': positionSeconds,
    'total_duration_seconds': totalDurationSeconds,
    'updated_at': updatedAt.toIso8601String(),
  };

  factory PlaybackCheckpoint.fromJson(Map<String, dynamic> json) =>
      PlaybackCheckpoint(
        lessonId: json['lesson_id'] as String? ?? '',
        positionSeconds: (json['position_seconds'] as num?)?.toInt() ?? 0,
        totalDurationSeconds:
            (json['total_duration_seconds'] as num?)?.toInt() ?? 0,
        updatedAt:
            DateTime.tryParse(json['updated_at'] as String? ?? '') ??
            DateTime.now(),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaybackCheckpoint &&
          runtimeType == other.runtimeType &&
          lessonId == other.lessonId &&
          positionSeconds == other.positionSeconds &&
          totalDurationSeconds == other.totalDurationSeconds;

  @override
  int get hashCode =>
      lessonId.hashCode ^
      positionSeconds.hashCode ^
      totalDurationSeconds.hashCode;
}
