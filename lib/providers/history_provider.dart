import 'package:flutter/foundation.dart';
import '../data/models/download_item.dart';
import '../data/local/database_helper.dart';

class HistoryProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<DownloadItem> _downloadHistory = [];
  bool _isLoading = false;
  String? _error;

  List<DownloadItem> get downloadHistory => List.unmodifiable(_downloadHistory);
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  int get totalDownloads => _downloadHistory.length;
  int get completedDownloads => 
      _downloadHistory.where((d) => d.status == DownloadStatus.completed).length;
  int get failedDownloads => 
      _downloadHistory.where((d) => d.status == DownloadStatus.failed).length;

  Future<void> loadHistory() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _downloadHistory = await _dbHelper.getAllDownloads();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addToHistory(DownloadItem download) async {
    try {
      await _dbHelper.insertDownload(download);
      _downloadHistory.insert(0, download);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateDownload(DownloadItem download) async {
    try {
      await _dbHelper.updateDownload(download);
      final index = _downloadHistory.indexWhere((d) => d.id == download.id);
      if (index != -1) {
        _downloadHistory[index] = download;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteFromHistory(String id) async {
    try {
      await _dbHelper.deleteDownload(id);
      _downloadHistory.removeWhere((d) => d.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> clearHistory() async {
    try {
      await _dbHelper.clearHistory();
      _downloadHistory.clear();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> clearCompleted() async {
    try {
      await _dbHelper.clearCompletedDownloads();
      _downloadHistory.removeWhere((d) => d.status == DownloadStatus.completed);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  List<DownloadItem> getDownloadsByStatus(DownloadStatus status) {
    return _downloadHistory.where((d) => d.status == status).toList();
  }

  List<DownloadItem> searchHistory(String query) {
    final lowerQuery = query.toLowerCase();
    return _downloadHistory.where((d) {
      return d.title.toLowerCase().contains(lowerQuery) ||
             d.platform.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
