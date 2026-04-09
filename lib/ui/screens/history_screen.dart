import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/download_item.dart';
import '../../providers/history_provider.dart';
import '../../providers/language_provider.dart';
import 'package:share_plus/share_plus.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoryProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(AppStrings.historyLocalized),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () => _showClearHistoryDialog(),
          ),
        ],
      ),
      body: Consumer<HistoryProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.downloadHistory.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadHistory(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.downloadHistory.length,
              itemBuilder: (context, index) {
                final download = provider.downloadHistory[index];
                return _buildHistoryItem(download);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 100,
            color: AppColors.textSecondary.withOpacity(0.3),
          ),
          const SizedBox(height: 24),
          Text(
            AppStrings.noDownloadsYetLocalized,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.startDownloadingLocalized,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(DownloadItem download) {
    return Dismissible(
      key: Key(download.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
          size: 30,
        ),
      ),
      confirmDismiss: (direction) async {
        return await _showDeleteConfirmation();
      },
      onDismissed: (direction) {
        context.read<HistoryProvider>().deleteFromHistory(download.id);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _showDownloadDetails(download),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  _buildThumbnail(download),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDownloadInfo(download),
                  ),
                  _buildStatusIndicator(download),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(DownloadItem download) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: download.thumbnail.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: download.thumbnail,
              width: 80,
              height: 60,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 80,
                height: 60,
                color: AppColors.surface,
                child: const Icon(Icons.video_library),
              ),
              errorWidget: (context, url, error) => Container(
                width: 80,
                height: 60,
                color: AppColors.surface,
                child: const Icon(Icons.video_library),
              ),
            )
          : Container(
              width: 80,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.video_library),
            ),
    );
  }

  Widget _buildDownloadInfo(DownloadItem download) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          download.title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(
              download.type == DownloadType.video 
                  ? Icons.videocam 
                  : Icons.audiotrack,
              size: 14,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              download.typeText,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              download.quality,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _formatDate(download.createdAt),
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusIndicator(DownloadItem download) {
    IconData icon;
    Color color;

    switch (download.status) {
      case DownloadStatus.completed:
        icon = Icons.check_circle;
        color = AppColors.success;
        break;
      case DownloadStatus.failed:
        icon = Icons.error;
        color = AppColors.error;
        break;
      case DownloadStatus.downloading:
        icon = Icons.downloading;
        color = AppColors.accent;
        break;
      case DownloadStatus.cancelled:
        icon = Icons.cancel;
        color = AppColors.warning;
        break;
      default:
        icon = Icons.pending;
        color = AppColors.textSecondary;
    }

    return IconButton(
      icon: Icon(icon, color: color),
      onPressed: () {
        if (download.status == DownloadStatus.completed) {
          _shareDownload(download);
        }
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m ago';
    }
    return 'Just now';
  }

  void _showDownloadDetails(DownloadItem download) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                download.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildDetailRow('Platform', download.platform),
              _buildDetailRow('Type', download.typeText),
              _buildDetailRow('Quality', download.quality),
              _buildDetailRow('Status', download.statusText),
              _buildDetailRow('Downloaded', download.downloadedFormatted),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _shareDownload(download);
                      },
                      icon: const Icon(Icons.share),
                      label: Text(AppStrings.shareItemLocalized),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _deleteDownload(download);
                      },
                      icon: const Icon(Icons.delete),
                      label: Text(AppStrings.deleteItemLocalized),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  void _shareDownload(DownloadItem download) {
    if (download.filePath.isNotEmpty) {
      Share.shareXFiles([XFile(download.filePath)], text: download.title);
    } else {
      Share.share(download.url, subject: download.title);
    }
  }

  void _deleteDownload(DownloadItem download) {
    context.read<HistoryProvider>().deleteFromHistory(download.id);
  }

  Future<bool> _showDeleteConfirmation() async {
    return await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(AppStrings.confirmDeleteLocalized),
          content: Text(AppStrings.confirmDeleteMessageLocalized),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppStrings.cancelLocalized),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                AppStrings.deleteItemLocalized,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    ) ?? false;
  }

  void _showClearHistoryDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(AppStrings.clearHistoryLocalized),
          content: const Text('Are you sure you want to clear all history?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.cancelLocalized),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<HistoryProvider>().clearHistory();
              },
              child: const Text(
                'Clear',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }
}
