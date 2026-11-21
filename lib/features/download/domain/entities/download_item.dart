enum DownloadStatus {
  notDownloaded,
  downloading,
  completed,
  failed,
  paused,
}

class DownloadItem {
  final String lessonId;
  final String courseId;
  final String title;
  final String videoUrl;
  final String? localPath;
  final DownloadStatus status;
  final double progress; // Range: 0.0 to 1.0
  final int totalBytes;
  final int receivedBytes;
  final String? errorMessage;

  const DownloadItem({
    required this.lessonId,
    required this.courseId,
    required this.title,
    required this.videoUrl,
    this.localPath,
    this.status = DownloadStatus.notDownloaded,
    this.progress = 0.0,
    this.totalBytes = 0,
    this.receivedBytes = 0,
    this.errorMessage,
  });

  bool get isCompleted => status == DownloadStatus.completed;
  bool get isDownloading => status == DownloadStatus.downloading;
  bool get isFailed => status == DownloadStatus.failed;
  int get progressPercentage => (progress * 100).clamp(0, 100).toInt();

  DownloadItem copyWith({
    String? lessonId,
    String? courseId,
    String? title,
    String? videoUrl,
    String? localPath,
    DownloadStatus? status,
    double? progress,
    int? totalBytes,
    int? receivedBytes,
    String? errorMessage,
  }) {
    return DownloadItem(
      lessonId: lessonId ?? this.lessonId,
      courseId: courseId ?? this.courseId,
      title: title ?? this.title,
      videoUrl: videoUrl ?? this.videoUrl,
      localPath: localPath ?? this.localPath,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      totalBytes: totalBytes ?? this.totalBytes,
      receivedBytes: receivedBytes ?? this.receivedBytes,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lesson_id': lessonId,
      'course_id': courseId,
      'title': title,
      'video_url': videoUrl,
      'local_path': localPath,
      'status': status.name,
      'progress': progress,
      'total_bytes': totalBytes,
      'received_bytes': receivedBytes,
      'error_message': errorMessage,
    };
  }

  factory DownloadItem.fromJson(Map<String, dynamic> json) {
    return DownloadItem(
      lessonId: json['lesson_id'] as String? ?? '',
      courseId: json['course_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      videoUrl: json['video_url'] as String? ?? '',
      localPath: json['local_path'] as String?,
      status: DownloadStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => DownloadStatus.notDownloaded,
      ),
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      totalBytes: (json['total_bytes'] as num?)?.toInt() ?? 0,
      receivedBytes: (json['received_bytes'] as num?)?.toInt() ?? 0,
      errorMessage: json['error_message'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DownloadItem &&
          runtimeType == other.runtimeType &&
          lessonId == other.lessonId &&
          courseId == other.courseId &&
          title == other.title &&
          videoUrl == other.videoUrl &&
          localPath == other.localPath &&
          status == other.status &&
          progress == other.progress &&
          totalBytes == other.totalBytes &&
          receivedBytes == other.receivedBytes &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode =>
      lessonId.hashCode ^
      courseId.hashCode ^
      title.hashCode ^
      videoUrl.hashCode ^
      localPath.hashCode ^
      status.hashCode ^
      progress.hashCode ^
      totalBytes.hashCode ^
      receivedBytes.hashCode ^
      errorMessage.hashCode;
}
