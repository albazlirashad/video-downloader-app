import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/video_info.dart';
import '../../data/models/download_item.dart';
import '../../providers/download_provider.dart';
import '../../providers/language_provider.dart';
import '../widgets/gradient_button.dart';
import '../widgets/url_input_field.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _urlController = TextEditingController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHomeTab(),
          const HistoryScreen(),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildHomeTab() {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: AppColors.background,
            title: ShaderMask(
              shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
              child: const Text(
                'Video Downloader',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            centerTitle: true,
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildSupportedPlatforms(),
                const SizedBox(height: 24),
                UrlInputField(controller: _urlController),
                const SizedBox(height: 16),
                _buildAnalyzeButton(),
                const SizedBox(height: 24),
                _buildVideoPreview(),
                const SizedBox(height: 24),
                _buildActiveDownloads(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportedPlatforms() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.supportedPlatformsLocalized,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPlatformIcon(
                icon: Icons.play_circle_filled,
                label: 'YouTube',
                color: AppColors.youtubeRed,
              ),
              _buildPlatformIcon(
                icon: Icons.music_note,
                label: 'TikTok',
                color: AppColors.tiktokPink,
              ),
              _buildPlatformIcon(
                icon: Icons.camera_alt,
                label: 'Instagram',
                color: AppColors.instagramGradient3,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformIcon({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 32),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyzeButton() {
    return Consumer<DownloadProvider>(
      builder: (context, provider, child) {
        return GradientButton(
          onPressed: provider.isLoading ? null : () => _analyzeUrl(),
          isLoading: provider.isLoading,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search, size: 24),
              const SizedBox(width: 8),
              Text(
                provider.isLoading 
                    ? AppStrings.analyzingLocalized
                    : AppStrings.analyzeLocalized,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVideoPreview() {
    return Consumer<DownloadProvider>(
      builder: (context, provider, child) {
        if (provider.error != null) {
          return _buildErrorCard(provider.error!);
        }

        final videoInfo = provider.currentVideoInfo;
        if (videoInfo == null) {
          return const SizedBox.shrink();
        }

        return _buildVideoPreviewCard(videoInfo);
      },
    );
  }

  Widget _buildErrorCard(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              error,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.error),
            onPressed: () {
              context.read<DownloadProvider>().clearError();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPreviewCard(VideoInfo videoInfo) {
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
          if (videoInfo.thumbnail.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: CachedNetworkImage(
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
                  child: const Icon(Icons.video_library, size: 64),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  videoInfo.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildInfoChip(
                      icon: Icons.access_time,
                      label: videoInfo.durationFormatted,
                    ),
                    const SizedBox(width: 8),
                    _buildInfoChip(
                      icon: Icons.visibility,
                      label: videoInfo.viewCountFormatted,
                    ),
                    const SizedBox(width: 8),
                    _buildInfoChip(
                      icon: Icons.person,
                      label: videoInfo.author,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildDownloadButton(
                        icon: Icons.videocam,
                        label: AppStrings.downloadVideoLocalized,
                        onPressed: () => _showQualitySelector(videoInfo, DownloadType.video),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDownloadButton(
                        icon: Icons.audiotrack,
                        label: AppStrings.downloadAudioLocalized,
                        onPressed: () => _showQualitySelector(videoInfo, DownloadType.audio),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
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

  Widget _buildDownloadButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        backgroundColor: AppColors.gradientStart,
      ),
    );
  }

  Widget _buildActiveDownloads() {
    return Consumer<DownloadProvider>(
      builder: (context, provider, child) {
        if (provider.activeDownloads.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.downloadProgressLocalized,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...provider.activeDownloads.map((download) => _buildDownloadTile(download)),
          ],
        );
      },
    );
  }

  Widget _buildDownloadTile(DownloadItem download) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.downloading, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  download.title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                download.progressFormatted,
                style: const TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: download.progress,
            backgroundColor: AppColors.cardBackground,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${download.downloadedFormatted} / ${download.totalFormatted}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              TextButton(
                onPressed: () {
                  context.read<DownloadProvider>().cancelDownload(download.id);
                },
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  void _analyzeUrl() {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.invalidUrlLocalized),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    context.read<DownloadProvider>().analyzeUrl(url);
  }

  void _showQualitySelector(VideoInfo videoInfo, DownloadType type) {
    final qualities = videoInfo.availableQualities
        .map((q) => q.label)
        .toList();

    if (type == DownloadType.audio) {
      qualities.insert(0, 'MP3');
    }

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
                AppStrings.selectQualityLocalized,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...qualities.map((quality) => ListTile(
                leading: const Icon(Icons.high_quality, color: AppColors.accent),
                title: Text(quality),
                onTap: () {
                  Navigator.pop(context);
                  _startDownload(videoInfo, type, quality);
                },
              )),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _startDownload(VideoInfo videoInfo, DownloadType type, String quality) {
    context.read<DownloadProvider>().startDownload(
      videoInfo: videoInfo,
      type: type,
      quality: quality,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          type == DownloadType.video 
              ? AppStrings.downloadingVideoLocalized
              : AppStrings.downloadingAudioLocalized,
        ),
        backgroundColor: AppColors.success,
      ),
    );
  }
}
