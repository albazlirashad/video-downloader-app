import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/video_info.dart';

class VideoPreviewCard extends StatelessWidget {
  final VideoInfo videoInfo;
  final VoidCallback? onDownloadVideo;
  final VoidCallback? onDownloadAudio;

  const VideoPreviewCard({
    super.key,
    required this.videoInfo,
    this.onDownloadVideo,
    this.onDownloadAudio,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.gradientStart.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildThumbnail(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitle(),
                const SizedBox(height: 12),
                _buildMetadata(),
                const SizedBox(height: 16),
                _buildActionButtons(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnail() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: videoInfo.thumbnail.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: videoInfo.thumbnail,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 200,
                    color: AppColors.surface,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 200,
                    color: AppColors.surface,
                    child: const Icon(
                      Icons.video_library,
                      size: 64,
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              : Container(
                  height: 200,
                  color: AppColors.surface,
                  child: const Center(
                    child: Icon(
                      Icons.video_library,
                      size: 64,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
        ),
        Positioned(
          bottom: 8,
          right: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.8),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              videoInfo.durationFormatted,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Positioned(
          top: 8,
          left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getPlatformColor(),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              videoInfo.platformName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _getPlatformColor() {
    switch (videoInfo.platform) {
      case VideoPlatform.youtube:
        return AppColors.youtubeRed;
      case VideoPlatform.tiktok:
        return AppColors.tiktokPink;
      case VideoPlatform.instagram:
        return AppColors.instagramGradient3;
      default:
        return AppColors.accent;
    }
  }

  Widget _buildTitle() {
    return Text(
      videoInfo.title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildMetadata() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildMetadataChip(
          icon: Icons.person,
          label: videoInfo.author,
        ),
        _buildMetadataChip(
          icon: Icons.visibility,
          label: videoInfo.viewCountFormatted,
        ),
        _buildMetadataChip(
          icon: Icons.high_quality,
          label: '${videoInfo.availableQualities.length} qualities',
        ),
      ],
    );
  }

  Widget _buildMetadataChip({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onDownloadVideo,
            icon: const Icon(Icons.videocam),
            label: const Text('Video'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: AppColors.gradientStart,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onDownloadAudio,
            icon: const Icon(Icons.audiotrack),
            label: const Text('Audio'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: AppColors.gradientEnd,
            ),
          ),
        ),
      ],
    );
  }
}
