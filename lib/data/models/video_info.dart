enum VideoPlatform {
  youtube,
  tiktok,
  instagram,
  facebook,
  twitter,
  unknown,
}

class VideoInfo {
  final String url;
  final String id;
  final String title;
  final String thumbnail;
  final Duration duration;
  final VideoPlatform platform;
  final String author;
  final String channelId;
  final int viewCount;
  final List<VideoQuality> availableQualities;
  final DateTime fetchedAt;

  VideoInfo({
    required this.url,
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.duration,
    required this.platform,
    required this.author,
    required this.channelId,
    required this.viewCount,
    required this.availableQualities,
    DateTime? fetchedAt,
  }) : fetchedAt = fetchedAt ?? DateTime.now();

  factory VideoInfo.fromYoutube(Map<String, dynamic> data) {
    return VideoInfo(
      url: data['url'] ?? '',
      id: data['id'] ?? '',
      title: data['title'] ?? 'Unknown Title',
      thumbnail: data['thumbnail'] ?? '',
      duration: Duration(seconds: data['duration'] ?? 0),
      platform: VideoPlatform.youtube,
      author: data['author'] ?? 'Unknown Author',
      channelId: data['channelId'] ?? '',
      viewCount: data['viewCount'] ?? 0,
      availableQualities: _parseQualities(data['qualities']),
    );
  }

  static List<VideoQuality> _parseQualities(List<dynamic>? qualities) {
    if (qualities == null) {
      return [
        VideoQuality(label: '1080p', resolution: '1080', bitrate: 5000),
        VideoQuality(label: '720p', resolution: '720', bitrate: 2500),
        VideoQuality(label: '480p', resolution: '480', bitrate: 1000),
        VideoQuality(label: '360p', resolution: '360', bitrate: 500),
      ];
    }
    
    return qualities.map((q) => VideoQuality(
      label: q['label'] ?? 'Unknown',
      resolution: q['resolution'] ?? '0',
      bitrate: q['bitrate'] ?? 0,
    )).toList();
  }

  String get durationFormatted {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get viewCountFormatted {
    if (viewCount >= 1000000000) {
      return '${(viewCount / 1000000000).toStringAsFixed(1)}B';
    } else if (viewCount >= 1000000) {
      return '${(viewCount / 1000000).toStringAsFixed(1)}M';
    } else if (viewCount >= 1000) {
      return '${(viewCount / 1000).toStringAsFixed(1)}K';
    }
    return viewCount.toString();
  }

  String get platformName {
    switch (platform) {
      case VideoPlatform.youtube:
        return 'YouTube';
      case VideoPlatform.tiktok:
        return 'TikTok';
      case VideoPlatform.instagram:
        return 'Instagram';
      case VideoPlatform.facebook:
        return 'Facebook';
      case VideoPlatform.twitter:
        return 'Twitter';
      case VideoPlatform.unknown:
        return 'Unknown';
    }
  }
}

class VideoQuality {
  final String label;
  final String resolution;
  final int bitrate;

  VideoQuality({
    required this.label,
    required this.resolution,
    required this.bitrate,
  });

  String get displayLabel => label;
  
  int get height => int.tryParse(resolution) ?? 0;
}
