import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../data/local/database_helper.dart';

class LanguageProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  
  Locale _locale = const Locale('ar');
  bool _isInitialized = false;

  Locale get locale => _locale;
  bool get isInitialized => _isInitialized;
  bool get isArabic => _locale.languageCode == 'ar';
  bool get isEnglish => _locale.languageCode == 'en';

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      final savedLanguage = await _dbHelper.getSetting('language');
      if (savedLanguage != null) {
        _locale = Locale(savedLanguage);
      }
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      _locale = const Locale('ar');
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    
    _locale = locale;
    await _dbHelper.setSetting('language', locale.languageCode);
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    final newLocale = isArabic ? const Locale('en') : const Locale('ar');
    await setLocale(newLocale);
  }

  String get currentLanguageName => isArabic ? 'العربية' : 'English';
}

class AppStrings {
  static const appName = 'Video Downloader';
  static const appDescription = 'Download videos from YouTube, TikTok, Instagram';
  
  static const home = 'Home';
  static const downloads = 'Downloads';
  static const history = 'History';
  static const settings = 'Settings';
  
  static const pasteUrl = 'Paste video URL here';
  static const analyze = 'Analyze';
  static const analyzeVideo = 'Analyze Video';
  static const analyzing = 'Analyzing...';
  
  static const downloadVideo = 'Download Video';
  static const downloadAudio = 'Download Audio';
  static const download = 'Download';
  static const downloading = 'Downloading...';
  static const downloadComplete = 'Download Complete';
  static const downloadFailed = 'Download Failed';
  
  static const quality = 'Quality';
  static const selectQuality = 'Select Quality';
  
  static const noHistory = 'No download history';
  static const clearHistory = 'Clear History';
  static const deleteItem = 'Delete';
  static const shareItem = 'Share';
  
  static const language = 'Language';
  static const english = 'English';
  static const arabic = 'العربية';
  
  static const error = 'Error';
  static const success = 'Success';
  static const cancel = 'Cancel';
  static const ok = 'OK';
  static const retry = 'Retry';
  
  static const invalidUrl = 'Invalid URL';
  static const networkError = 'Network error occurred';
  static const unknownError = 'An unexpected error occurred';
  static const videoNotFound = 'Video not found';
  static const unsupportedPlatform = 'This platform is not supported';
  
  static const supportedPlatforms = 'Supported Platforms';
  static const youtube = 'YouTube';
  static const tiktok = 'TikTok';
  static const instagram = 'Instagram';
  
  static const version = 'Version';
  static const about = 'About';
  
  static const noDownloadsYet = 'No downloads yet';
  static const startDownloading = 'Start downloading your favorite videos!';
  
  static const permissionDenied = 'Permission denied';
  static const storagePermissionRequired = 'Storage permission is required';
  static const grantPermission = 'Grant Permission';
  
  static const videoTitle = 'Video Title';
  static const duration = 'Duration';
  static const channel = 'Channel';
  
  static const processing = 'Processing...';
  static const fetchingInfo = 'Fetching video info...';
  
  static const confirmDelete = 'Confirm Delete';
  static const confirmDeleteMessage = 'Are you sure you want to delete?';
  
  static const copied = 'Copied';
  
  static const downloadingVideo = 'Downloading video';
  static const downloadingAudio = 'Downloading audio';
  static const downloadProgress = 'Download Progress';

  static String get appNameLocalized => isArabic ? 'مُنزِّل الفيديو' : appName;
  static String get homeLocalized => isArabic ? 'الرئيسية' : home;
  static String get downloadsLocalized => isArabic ? 'التحميلات' : downloads;
  static String get historyLocalized => isArabic ? 'السجل' : history;
  static String get settingsLocalized => isArabic ? 'الإعدادات' : settings;
  
  static String get pasteUrlLocalized => isArabic ? 'الصق رابط الفيديو هنا' : pasteUrl;
  static String get analyzeLocalized => isArabic ? 'تحليل' : analyze;
  static String get analyzingLocalized => isArabic ? 'جاري التحليل...' : analyzing;
  
  static String get downloadVideoLocalized => isArabic ? 'تحميل الفيديو' : downloadVideo;
  static String get downloadAudioLocalized => isArabic ? 'تحميل الصوت' : downloadAudio;
  static String get downloadLocalized => isArabic ? 'تحميل' : download;
  static String get downloadingLocalized => isArabic ? 'جاري التحميل...' : downloading;
  
  static String get qualityLocalized => isArabic ? 'الجودة' : quality;
  static String get selectQualityLocalized => isArabic ? 'اختر الجودة' : selectQuality;
  
  static String get noHistoryLocalized => isArabic ? 'لا يوجد سجل تحميلات' : noHistory;
  static String get clearHistoryLocalized => isArabic ? 'مسح السجل' : clearHistory;
  static String get deleteItemLocalized => isArabic ? 'حذف' : deleteItem;
  static String get shareItemLocalized => isArabic ? 'مشاركة' : shareItem;
  
  static String get languageLocalized => isArabic ? 'اللغة' : language;
  static String get englishLocalized => english;
  static String get arabicLocalized => arabic;
  
  static String get errorLocalized => isArabic ? 'خطأ' : error;
  static String get successLocalized => isArabic ? 'نجاح' : success;
  static String get cancelLocalized => isArabic ? 'إلغاء' : cancel;
  static String get okLocalized => isArabic ? 'موافق' : ok;
  static String get retryLocalized => isArabic ? 'إعادة المحاولة' : retry;
  
  static String get invalidUrlLocalized => isArabic ? 'الرابط غير صالح' : invalidUrl;
  static String get networkErrorLocalized => isArabic ? 'خطأ في الاتصال' : networkError;
  static String get unknownErrorLocalized => isArabic ? 'حدث خطأ غير متوقع' : unknownError;
  static String get videoNotFoundLocalized => isArabic ? 'الفيديو غير موجود' : videoNotFound;
  static String get unsupportedPlatformLocalized => isArabic ? 'هذه المنصة غير مدعومة' : unsupportedPlatform;
  
  static String get supportedPlatformsLocalized => isArabic ? 'المنصات المدعومة' : supportedPlatforms;
  static String get youtubeLocalized => isArabic ? 'يوتيوب' : youtube;
  static String get tiktokLocalized => isArabic ? 'تيك توك' : tiktok;
  static String get instagramLocalized => isArabic ? 'إنستغرام' : instagram;
  
  static String get noDownloadsYetLocalized => isArabic ? 'لا توجد تحميلات' : noDownloadsYet;
  static String get startDownloadingLocalized => isArabic ? 'ابدأ بتحميل فيديوهاتك!' : startDownloading;
  
  static String get confirmDeleteLocalized => isArabic ? 'تأكيد الحذف' : confirmDelete;
  static String get confirmDeleteMessageLocalized => isArabic ? 'هل أنت متأكد من الحذف؟' : confirmDeleteMessage;
  
  static String get downloadingVideoLocalized => isArabic ? 'جاري تحميل الفيديو' : downloadingVideo;
  static String get downloadingAudioLocalized => isArabic ? 'جاري تحميل الصوت' : downloadingAudio;
  static String get downloadProgressLocalized => isArabic ? 'تقدم التحميل' : downloadProgress;
}

bool isArabic = true;
