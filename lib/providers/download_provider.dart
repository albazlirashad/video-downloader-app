import 'package:flutter/foundation.dart';
import '../data/models/video_info.dart';
import '../data/models/download_item.dart';
import '../data/local/database_helper.dart';
import '../services/download_service.dart';

class DownloadProvider extends ChangeNotifier {
  final DownloadService _downloadService = DownloadService.instance;
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  VideoInfo? _currentVideoInfo;
  bool _isLoading = false;
  String? _error;
  String _currentUrl = '';
  
  final List<DownloadItem> _activeDownloads = [];
  final Map<String, CancelToken> _cancelTokens = {};

  VideoInfo? get currentVideoInfo => _currentVideoInfo;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentUrl => _currentUrl;
  List<DownloadItem> get activeDownloads => List.unmodifiable(_activeDownloads);

  Future<void> analyzeUrl(String url) async {
    _currentUrl = url;
    _isLoading = true;
    _error = null;
    _currentVideoInfo = null;
    notifyListeners();

    try {
      _currentVideoInfo = await _downloadService.getVideoInfo(url);
      
      if (_currentVideoInfo == null) {
        _error = 'Failed to analyze video. Please check the URL.';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<DownloadItem?> startDownload({
    required VideoInfo videoInfo,
    required DownloadType type,
    required String quality,
  }) async {
    final download = DownloadItem.fromVideoInfo(videoInfo, type, quality);
    
    _activeDownloads.add(download);
    _updateDownloadStatus(download.id, DownloadStatus.downloading);
    notifyListeners();

    try {
      await _downloadService.downloadVideo(
        videoInfo: videoInfo,
        quality: quality,
        onProgress: (progress, downloaded, total) {
          _updateDownloadProgress(download.id, progress, downloaded, total);
        },
        onComplete: (filePath) {
          _updateDownloadStatus(download.id, DownloadStatus.completed);
          _updateDownloadFilePath(download.id, filePath);
          _saveDownloadToHistory(download.copyWith(
            status: DownloadStatus.completed,
            filePath: filePath,
            completedAt: DateTime.now(),
          ));
        },
        onError: (error) {
          _updateDownloadStatus(download.id, DownloadStatus.failed, error);
        },
      );

      _activeDownloads.removeWhere((d) => d.id == download.id);
      notifyListeners();
      
      return download;
    } catch (e) {
      _updateDownloadStatus(download.id, DownloadStatus.failed, e.toString());
      _activeDownloads.removeWhere((d) => d.id == download.id);
      notifyListeners();
      return null;
    }
  }

  void _updateDownloadStatus(String id, DownloadStatus status, [String? error]) {
    final index = _activeDownloads.indexWhere((d) => d.id == id);
    if (index != -1) {
      _activeDownloads[index] = _activeDownloads[index].copyWith(
        status: status,
        errorMessage: error,
      );
      notifyListeners();
    }
  }

  void _updateDownloadProgress(String id, double progress, int downloaded, int total) {
    final index = _activeDownloads.indexWhere((d) => d.id == id);
    if (index != -1) {
      _activeDownloads[index] = _activeDownloads[index].copyWith(
        progress: progress,
        downloadedBytes: downloaded,
        totalBytes: total,
      );
      notifyListeners();
    }
  }

  void _updateDownloadFilePath(String id, String filePath) {
    final index = _activeDownloads.indexWhere((d) => d.id == id);
    if (index != -1) {
      _activeDownloads[index] = _activeDownloads[index].copyWith(
        filePath: filePath,
      );
      notifyListeners();
    }
  }

  Future<void> _saveDownloadToHistory(DownloadItem download) async {
    await _dbHelper.insertDownload(download);
  }

  void cancelDownload(String id) {
    _cancelTokens[id]?.cancel();
    _activeDownloads.removeWhere((d) => d.id == id);
    _updateDownloadStatus(id, DownloadStatus.cancelled);
    notifyListeners();
  }

  void pauseDownload(String id) {
    _updateDownloadStatus(id, DownloadStatus.paused);
  }

  void resumeDownload(String id) {
    _updateDownloadStatus(id, DownloadStatus.downloading);
  }

  void clearCurrentVideo() {
    _currentVideoInfo = null;
    _currentUrl = '';
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _downloadService.dispose();
    super.dispose();
  }
}
