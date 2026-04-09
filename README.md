# Video Downloader App - مُنزِّل الفيديو 🎬

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

**تطبيق Flutter لتحميل الفيديوهات من يوتيوب، تيك توك، إنستغرام والمزيد**

[الوصف](#-المميزات) • 
[التثبيت](#-التثبيت) • 
[البناء](#-البناء-التلقائي-github-actions) • 
[الاستخدام](#-الاستخدام)

</div>

---

## 🎯 المميزات

### الميزات الرئيسية
- ✅ تحميل فيديوهات يوتيوب
- ✅ تحميل فيديوهات تيك توك  
- ✅ تحميل فيديوهات إنستغرام
- ✅ تحميل الصوت فقط (MP3)
- ✅ اختيار جودة الفيديو (360p, 480p, 720p, 1080p)
- ✅ سجل التحميلات
- ✅ مشاركة الملفات
- ✅ معاينة الفيديو قبل التحميل

### الميزات التقنية
- 🌐 دعم اللغتين العربية والإنجليزية
- 🎨 تصميم عصري متدرج
- 🌙 وضع داكن
- 💾 حفظ سجل التحميلات
- 📱 متوافق مع Android

---

## 📥 التثبيت

### بدون Flutter (بناء تلقائي)

1. **أنشئ حساب GitHub**: https://github.com

2. **ارفع المشروع**:
   ```bash
   # من GitHub Desktop (أسهل)
   # أو من terminal:
   git init
   git add .
   git commit -m "Initial commit"
   git remote add origin https://github.com/USERNAME/video-downloader-app.git
   git push -u origin main
   ```

3. **البناء التلقائي يبدأ!** 
   - اذهب إلى `Actions` tab في repository
   - شاهد الـ workflow يشتغل
   - حمّل الـ APK من `Artifacts`

### مع Flutter (تطوير محلي)

```bash
# 1. استنساخ المشروع
git clone https://github.com/USERNAME/video-downloader-app.git
cd video-downloader-app

# 2. تثبيت الحزم
flutter pub get

# 3. تشغيل التطبيق
flutter run

# 4. بناء APK
flutter build apk --debug    # Debug
flutter build apk --release  # Release
```

---

## 🔄 البناء التلقائي (GitHub Actions)

<div align="center">

### ✅ مجاني 100% - بدون أي تكلفة!

</div>

### كيف يعمل؟

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Push to   │ ──► │   GitHub    │ ──► │  Download   │
│   GitHub    │     │   Actions   │     │     APK      │
└─────────────┘     └─────────────┘     └─────────────┘
      │                    │                    │
      │                    ▼                    │
      │              ┌─────────────┐          │
      └───────────►  │   Flutter   │ ◄─────────┘
                     │   Build     │
                     └─────────────┘
```

### الخطوات:

1. **ارفع المشروع على GitHub**
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   git branch -M main
   git remote add origin https://github.com/YOUR_USERNAME/video-downloader-app.git
   git push -u origin main
   ```

2. **اذهب إلى GitHub Actions**
   - افتح repository على GitHub
   - اضغط على تبويب **Actions**
   - ستجد workflow يبدأ تلقائياً

3. **انتظر البناء**
   - ~10-15 دقيقة للبناء الأول
   - ستجد Progress bar
   - أي أخطاء ستظهر هنا

4. **حمّل الـ APK**
   - اضغط على اسم الـ workflow
   - اضغط على **Artifacts**
   - اختر:
     - `release-apk` - للبناء النهائي (للنشر)
     - `debug-apk` - للاختبار

### 🎉 مبروك! APK جاهز!

---

## 📱 الاستخدام

### 1. تحليل الفيديو
```
1. الصق رابط الفيديو في الحقل
2. اضغط "تحليل"
3. انتظر تحميل معلومات الفيديو
```

### 2. تحميل الفيديو
```
1. اختر جودة الفيديو
2. اضغط "تحميل الفيديو"
3. انتظر اكتمال التحميل
```

### 3. تحميل الصوت
```
1. اختر "MP3"
2. اضغط "تحميل الصوت"
3. انتظر اكتمال التحميل
```

### 4. عرض السجل
```
1. اذهب إلى تبويب "السجل"
2. شاهد جميع التحميلات السابقة
3. شارك أو احذف أي تحميل
```

---

## 📁 هيكل المشروع

```
video-downloader-app/
├── .github/
│   └── workflows/
│       ├── build.yml          # بناء APK
│       └── build_ios.yml      # بناء iOS (اختياري)
│
├── lib/
│   ├── main.dart              # نقطة البداية
│   │
│   ├── core/
│   │   ├── constants/         # الألوان والنصوص
│   │   │   ├── app_colors.dart
│   │   │   ├── app_strings_ar.dart
│   │   │   └── app_strings_en.dart
│   │   │
│   │   ├── theme/             # ثيم التطبيق
│   │   │   └── app_theme.dart
│   │   │
│   │   └── utils/             # أدوات مساعدة
│   │       ├── url_validator.dart
│   │       └── file_utils.dart
│   │
│   ├── data/
│   │   ├── models/            # نماذج البيانات
│   │   │   ├── video_info.dart
│   │   │   └── download_item.dart
│   │   │
│   │   └── local/             # قاعدة البيانات
│   │       └── database_helper.dart
│   │
│   ├── services/              # خدمات التحميل
│   │   └── download_service.dart
│   │
│   ├── providers/             # إدارة الحالة
│   │   ├── download_provider.dart
│   │   ├── history_provider.dart
│   │   └── language_provider.dart
│   │
│   └── ui/
│       ├── screens/           # الشاشات
│       │   ├── home_screen.dart
│       │   ├── history_screen.dart
│       │   └── settings_screen.dart
│       │
│       └── widgets/           # المكونات
│           ├── gradient_button.dart
│           ├── url_input_field.dart
│           └── video_preview_card.dart
│
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml
│       └── res/xml/file_paths.xml
│
├── pubspec.yaml               # الحزم
└── README.md                   # هذا الملف
```

---

## 🎨 التصميم

### الألوان

| العنصر | اللون | الكود |
|--------|-------|-------|
| Primary Gradient Start | بنفسجي فاتح | `#667EEA` |
| Primary Gradient End | بنفسجي داكن | `#764BA2` |
| Background | كحلي داكن | `#1A1A2E` |
| Surface | رمادي داكن | `#16213E` |
| Card Background | أزرق داكن | `#0F3460` |
| Accent | سماوي | `#00D9FF` |

### الخطوط
- Arabic: Noto Sans Arabic (Google Fonts)
- English: Roboto (Material Design default)

---

## 📦 الحزم المستخدمة

| الحزمة | الوظيفة |
|--------|---------|
| `provider` | إدارة الحالة |
| `dio` | HTTP client |
| `sqflite` | قاعدة بيانات محلية |
| `path_provider` | الوصول للمجلدات |
| `permission_handler` | الصلاحيات |
| `youtube_explode_dart` | تحميل يوتيوب |
| `video_player` | تشغيل الفيديو |
| `share_plus` | مشاركة الملفات |
| `cached_network_image` | تخزين الصور |

---

## ⚠️ ملاحظات مهمة

1. **حقوق الملكية الفكرية**
   - هذا التطبيق للأغراض التعليمية فقط
   - يرجى احترام حقوق الملكية الفكرية
   - تأكد من أن لديك صلاحيات تحميل المحتوى

2. **المنصات المدعومة**
   - ✅ YouTube
   - ✅ TikTok
   - ✅ Instagram
   - ⚠️ Facebook (قريباً)
   - ⚠️ Twitter/X (قريباً)

3. **القيود**
   - لا يدعم تحميل الفيديوهات الخاصة
   - قد لا يعمل مع بعض الفيديوهات المحمية

---

## 🤝 المساهمة

نرحب بمساهماتكم! 

1. Fork المشروع
2. أنشئ branch جديد (`git checkout -b feature/AmazingFeature`)
3. Commit التغييرات (`git commit -m 'Add AmazingFeature'`)
4. Push إلى Branch (`git push origin feature/AmazingFeature`)
5. افتح Pull Request

---

## 📄 الرخصة

هذا المشروع مرخص تحت MIT License - راجع ملف [LICENSE](LICENSE) للتفاصيل.

---

## 👨‍💻 المطور

<div align="center">

صُنع بـ ❤️ باستخدام Flutter

**Version:** 1.0.0

**Flutter:** 3.16.0

**Dart:** 3.2.0

---

⭐ من فضلك! إذا أعجبك المشروع!

</div>
