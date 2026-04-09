enum DownloadStatus {
  pending,
  downloading,
  paused,
  completed,
  failed,
  cancelled,
}

enum DownloadType {
  video,
  audio,
}

class DownloadItem {
  final String id;
  final String url;
  final String title;
  final String thumbnail;
  final Duration duration;
  final String platform;
  final DownloadType type;
  final DownloadStatus status;
  final String quality;
  final double progress;
  final int downloadedBytes;
  final int totalBytes;
  final String filePath;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? errorMessage;

  DownloadItem({
    required this.id,
    required this.url,
    required this.title,
    required this.thumbnail,
    required this.duration,
    required this.platform,
    required this.type,
    required this.status,
    required this.quality,
    this.progress = 0.0,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.filePath = '',
    DateTime? createdAt,
    this.completedAt,
    this.errorMessage,
  }) : createdAt = createdAt ?? DateTime.now();

  factory DownloadItem.fromVideoInfo(VideoInfo videoInfo, DownloadType type, String quality) {
    return DownloadItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      url: videoInfo.url,
      title: videoInfo.title,
      thumbnail: videoInfo.thumbnail,
      duration: videoInfo.duration,
      platform: videoInfo.platformName,
      type: type,
      status: DownloadStatus.pending,
      quality: quality,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'url': url,
      'title': title,
      'thumbnail': thumbnail,
      'duration': duration.inSeconds,
      'platform': platform,
      'type': type.index,
      'status': status.index,
      'quality': quality,
      'progress': progress,
      'downloadedBytes': downloadedBytes,
      'totalBytes': totalBytes,
      'filePath': filePath,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'errorMessage': errorMessage,
    };
  }

  factory DownloadItem.fromMap(Map<String, dynamic> map) {
    return DownloadItem(
      id: map['id'] ?? '',
      url: map['url'] ?? '',
      title: map['title'] ?? 'Unknown',
      thumbnail: map['thumbnail'] ?? '',
      duration: Duration(seconds: map['duration'] ?? 0),
      platform: map['platform'] ?? 'Unknown',
      type: DownloadType.values[map['type'] ?? 0],
      status: DownloadStatus.values[map['status'] ?? 0],
      quality: map['quality'] ?? '',
      progress: (map['progress'] ?? 0.0).toDouble(),
      downloadedBytes: map['downloadedBytes'] ?? 0,
      totalBytes: map['totalBytes'] ?? 0,
      filePath: map['filePath'] ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      completedAt: map['completedAt'] != null 
          ? DateTime.tryParse(map['completedAt']) 
          : null,
      errorMessage: map['errorMessage'],
    );
  }

  DownloadItem copyWith({
    String? id,
    String? url,
    String? title,
    String? thumbnail,
    Duration? duration,
    String? platform,
    DownloadType? type,
    DownloadStatus? status,
    String? quality,
    double? progress,
    int? downloadedBytes,
    int? totalBytes,
    String? filePath,
    DateTime? createdAt,
    DateTime? completedAt,
    String? errorMessage,
  }) {
    return DownloadItem(
      id: id ?? this.id,
      url: url ?? this.url,
      title: title ?? this.title,
      thumbnail: thumbnail ?? this.thumbnail,
      duration: duration ?? this.duration,
      platform: platform ?? this.platform,
      type: type ?? this.type,
      status: status ?? this.status,
      quality: quality ?? this.quality,
      progress: progress ?? this.progress,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      filePath: filePath ?? this.filePath,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  String get progressFormatted => '${(progress * 100).toStringAsFixed(1)}%';

  String get downloadedFormatted => _formatBytes(downloadedBytes);
  String get totalFormatted => _formatBytes(totalBytes);

  String _formatBytes(int bytes) {
    if (bytes >= 1073741824) {
      return '${(bytes / 1073741824).toStringAsFixed(2)} GB';
    } else if (bytes >= 1048576) {
      return '${(bytes / 1048576).toStringAsFixed(2)} MB';
    } else if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    }
    return '$bytes B';
  }

  String get statusText {
    switch (status) {
      case DownloadStatus.pending:
        return 'Pending';
      case DownloadStatus.downloading:
        return 'Downloading';
      case DownloadStatus.paused:
        return 'Paused';
      case DownloadStatus.completed:
        return 'Completed';
      case DownloadStatus.failed:
        return 'Failed';
      case DownloadStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get typeText => type == DownloadType.video ? 'Video' : 'Audio';

  String get durationFormatted {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
