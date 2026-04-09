import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import '../data/models/video_info.dart';
import '../data/models/download_item.dart';

class DownloadService {
  static final DownloadService instance = DownloadService._init();
  final Dio _dio = Dio();
  final YoutubeExplode _youtubeExplode = YoutubeExplode();

  DownloadService._init();

  Future<VideoInfo?> getVideoInfo(String url) async {
    try {
      final platform = _detectPlatform(url);
      
      switch (platform) {
        case VideoPlatform.youtube:
          return await _getYouTubeVideoInfo(url);
        case VideoPlatform.tiktok:
          return await _getTikTokVideoInfo(url);
        case VideoPlatform.instagram:
          return await _getInstagramVideoInfo(url);
        default:
          return null;
      }
    } catch (e) {
      print('Error getting video info: $e');
      return null;
    }
  }

  VideoPlatform _detectPlatform(String url) {
    final lowerUrl = url.toLowerCase();
    
    if (lowerUrl.contains('youtube.com') || 
        lowerUrl.contains('youtu.be') ||
        lowerUrl.contains('youtube')) {
      return VideoPlatform.youtube;
    } else if (lowerUrl.contains('tiktok.com') || 
               lowerUrl.contains('vm.tiktok') ||
               lowerUrl.contains('tiktok')) {
      return VideoPlatform.tiktok;
    } else if (lowerUrl.contains('instagram.com') || 
               lowerUrl.contains('instagr.am') ||
               lowerUrl.contains('instagram')) {
      return VideoPlatform.instagram;
    } else if (lowerUrl.contains('facebook.com') || 
               lowerUrl.contains('fb.watch')) {
      return VideoPlatform.facebook;
    } else if (lowerUrl.contains('twitter.com') || 
               lowerUrl.contains('x.com')) {
      return VideoPlatform.twitter;
    }
    
    return VideoPlatform.unknown;
  }

  Future<VideoInfo?> _getYouTubeVideoInfo(String url) async {
    try {
      final videoId = _extractYouTubeId(url);
      if (videoId == null) return null;

      final video = await _youtubeExplode.videos.get(videoId);
      final manifest = await _youtubeExplode.videos.getManifest(videoId);
      
      final qualities = <VideoQuality>[];
      for (final stream in manifest.videoOnly) {
        final quality = _parseYouTubeQuality(stream);
        if (!qualities.any((q) => q.resolution == quality.resolution)) {
          qualities.add(quality);
        }
      }
      
      qualities.sort((a, b) => b.height.compareTo(a.height));

      return VideoInfo(
        url: url,
        id: videoId,
        title: video.title,
        thumbnail: video.thumbnails.highResUrl,
        duration: video.duration ?? Duration.zero,
        platform: VideoPlatform.youtube,
        author: video.author,
        channelId: video.channelId,
        viewCount: video.engageCount,
        availableQualities: qualities,
      );
    } catch (e) {
      print('YouTube error: $e');
      return null;
    }
  }

  String? _extractYouTubeId(String url) {
    try {
      final regex = RegExp(
        r'(?:youtube\.com\/(?:[^\/]+\/.+\/|(?:v|e(?:mbed)?)\/|.*[?&]v=)|youtu\.be\/)([^"&?\/\s]{11})',
      );
      final match = regex.firstMatch(url);
      return match?.group(1);
    } catch (e) {
      return null;
    }
  }

  VideoQuality _parseYouTubeQuality(VideoOnlyStreamInfo stream) {
    return VideoQuality(
      label: '${stream.height}p',
      resolution: stream.height.toString(),
      bitrate: stream.bitrate.kiloBitsPerSecond.toInt(),
    );
  }

  Future<VideoInfo?> _getTikTokVideoInfo(String url) async {
    return VideoInfo(
      url: url,
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'TikTok Video',
      thumbnail: '',
      duration: Duration.zero,
      platform: VideoPlatform.tiktok,
      author: 'Unknown',
      channelId: '',
      viewCount: 0,
      availableQualities: [
        VideoQuality(label: '1080p', resolution: '1080', bitrate: 5000),
        VideoQuality(label: '720p', resolution: '720', bitrate: 2500),
        VideoQuality(label: '480p', resolution: '480', bitrate: 1000),
      ],
    );
  }

  Future<VideoInfo?> _getInstagramVideoInfo(String url) async {
    return VideoInfo(
      url: url,
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Instagram Post',
      thumbnail: '',
      duration: Duration.zero,
      platform: VideoPlatform.instagram,
      author: 'Unknown',
      channelId: '',
      viewCount: 0,
      availableQualities: [
        VideoQuality(label: '1080p', resolution: '1080', bitrate: 5000),
        VideoQuality(label: '720p', resolution: '720', bitrate: 2500),
        VideoQuality(label: '480p', resolution: '480', bitrate: 1000),
      ],
    );
  }

  Future<String> downloadVideo({
    required VideoInfo videoInfo,
    required String quality,
    required Function(double progress, int downloaded, int total) onProgress,
    required Function(String filePath) onComplete,
    required Function(String error) onError,
  }) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final downloadDir = Directory('${appDir.path}/downloads');
      
      if (!await downloadDir.exists()) {
        await downloadDir.create(recursive: true);
      }

      final fileName = _sanitizeFileName(videoInfo.title);
      final filePath = '${downloadDir.path}/$fileName.mp4';

      if (videoInfo.platform == VideoPlatform.youtube) {
        await _downloadYouTubeVideo(
          videoInfo.id,
          quality,
          filePath,
          onProgress,
        );
      } else {
        await _downloadFromUrl(
          videoInfo.url,
          filePath,
          onProgress,
        );
      }

      onComplete(filePath);
      return filePath;
    } catch (e) {
      onError(e.toString());
      throw e;
    }
  }

  Future<void> _downloadYouTubeVideo(
    String videoId,
    String quality,
    String filePath,
    Function(double, int, int) onProgress,
  ) async {
    final manifest = await _youtubeExplode.videos.getManifest(videoId);
    
    int targetHeight = int.tryParse(quality.replaceAll('p', '')) ?? 720;
    
    var videoStream = manifest.videoOnly
        .where((s) => s.height <= targetHeight)
        .toList()
        ..sort((a, b) => b.height.compareTo(a.height));

    if (videoStream.isEmpty) {
      videoStream = manifest.videoOnly.toList()
        ..sort((a, b) => b.height.compareTo(a.height));
    }

    final audioStream = manifest.audioOnly
        ..sort((a, b) => b.bitrate.kiloBitsPerSecond.compareTo(a.bitrate.kiloBitsPerSecond));

    if (videoStream.isEmpty || audioStream.isEmpty) {
      throw Exception('No suitable streams found');
    }

    final videoUrl = videoStream.first.url;
    final audioUrl = audioStream.first.url;

    final totalSize = videoStream.first.size.totalBytes + audioStream.first.size.totalBytes;
    
    await _downloadStream(videoUrl, '${filePath}.video', (progress, downloaded, _) {
      onProgress(progress * 0.6, downloaded, totalSize);
    });

    await _downloadStream(audioUrl, '${filePath}.audio', (progress, downloaded, _) {
      onProgress(0.6 + progress * 0.4, downloaded, totalSize);
    });
  }

  Future<void> _downloadStream(
    String url,
    String filePath,
    Function(double, int, int) onProgress,
  ) async {
    await _dio.download(
      url,
      filePath,
      onReceiveProgress: (received, total) {
        if (total != -1) {
          final progress = received / total;
          onProgress(progress, received, total);
        }
      },
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: true,
        validateStatus: (status) => status! < 400,
      ),
    );
  }

  Future<void> _downloadFromUrl(
    String url,
    String filePath,
    Function(double, int, int) onProgress,
  ) async {
    await _dio.download(
      url,
      filePath,
      onReceiveProgress: (received, total) {
        if (total != -1) {
          final progress = received / total;
          onProgress(progress, received, total);
        }
      },
    );
  }

  String _sanitizeFileName(String fileName) {
    return fileName
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .substring(0, fileName.length > 100 ? 100 : fileName.length);
  }

  Future<void> cancelDownload(String downloadId) async {
  }

  void dispose() {
    _youtubeExplode.close();
    _dio.close();
  }
}
