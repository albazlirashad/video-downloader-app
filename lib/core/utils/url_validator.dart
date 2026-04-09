class UrlValidator {
  static bool isValidUrl(String url) {
    if (url.isEmpty) return false;
    
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

  static bool isYouTubeUrl(String url) {
    final lowerUrl = url.toLowerCase();
    return lowerUrl.contains('youtube.com') ||
           lowerUrl.contains('youtu.be') ||
           lowerUrl.contains('youtube');
  }

  static bool isTikTokUrl(String url) {
    final lowerUrl = url.toLowerCase();
    return lowerUrl.contains('tiktok.com') ||
           lowerUrl.contains('vm.tiktok') ||
           lowerUrl.contains('vt.tiktok');
  }

  static bool isInstagramUrl(String url) {
    final lowerUrl = url.toLowerCase();
    return lowerUrl.contains('instagram.com') ||
           lowerUrl.contains('instagr.am');
  }

  static bool isFacebookUrl(String url) {
    final lowerUrl = url.toLowerCase();
    return lowerUrl.contains('facebook.com') ||
           lowerUrl.contains('fb.watch');
  }

  static bool isTwitterUrl(String url) {
    final lowerUrl = url.toLowerCase();
    return lowerUrl.contains('twitter.com') ||
           lowerUrl.contains('x.com');
  }

  static String? extractYouTubeId(String url) {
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

  static String? extractTikTokId(String url) {
    try {
      final regex = RegExp(r'/video/(\d+)');
      final match = regex.firstMatch(url);
      return match?.group(1);
    } catch (e) {
      return null;
    }
  }

  static String? extractInstagramId(String url) {
    try {
      final regex = RegExp(r'/p/([A-Za-z0-9_-]+)');
      final match = regex.firstMatch(url);
      return match?.group(1);
    } catch (e) {
      return null;
    }
  }

  static String getCleanUrl(String url) {
    String cleanUrl = url.trim();
    
    if (cleanUrl.contains('&feature=')) {
      cleanUrl = cleanUrl.split('&feature=')[0];
    }
    
    if (cleanUrl.contains('?feature=')) {
      cleanUrl = cleanUrl.split('?feature=')[0];
    }

    return cleanUrl;
  }
}
