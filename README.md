# سكينة (Sakeena)

تطبيق أندرويد خفيف وهادئ للأذكار والتسبيح اليومي، مصمم بواجهة عربية بسيطة (RTL) ويعمل بالكامل دون اتصال بالإنترنت، ودون حسابات مستخدمين أو إعلانات.

## المميزات الرئيسية

- **عداد تسبيح هادئ**: حلقة تقدم دائرية سلسة، مع توقف تلقائي عند بلوغ الهدف المحدد.
- **إعادة تعيين آمنة**: حوار تأكيد قبل إعادة العداد إلى الصفر، مع الحفاظ على الذكر والهدف والإعدادات.
- **مجموعة أذكار مدمجة**: أكثر من 25 ذكراً مأثوراً جاهزاً للاستخدام مع وصف مختصر.
- **أذكار مخصصة**: إمكانية إضافة وتعديل وحذف الأذكار المخصصة، مع حماية الأذكار الأساسية من الحذف.
- **أهداف مرنة**: أهداف جاهزة (`33`, `99`, `100`, `500`, `1000`) مع إمكانية إدخال هدف رقمي مخصص والتحقق من صحته.
- **المظهر**: دعم الوضع الداكن (افتراضي)، والوضع الفاتح، ومظهر النظام.
- **التجربة اليومية**: التحكم في الاهتزاز، وخيار إبقاء الشاشة مضاءة أثناء التسبيح.
- **حفظ تلقائي محلي**: حفظ العداد والذكر المختار والهدف والأذكار المخصصة والإعدادات محلياً عبر `SharedPreferences`.

## لقطات الشاشة

> أضف صور واجهة التطبيق هنا بعد البناء والتجربة على الجهاز.

## التقنيات المستخدمة

- **Flutter & Dart** (Null Safety)
- **Material 3** مع دعم كامل للغة العربية واتجاه `RTL` عبر `flutter_localizations`
- **SharedPreferences** (`shared_preferences`) للحفظ المحلي الخفيف
- **URL Launcher** (`url_launcher`) لفتح رابط تيليجرام المباشر مع البديل التلقائي
- **Share Plus** (`share_plus`) لمشاركة التطبيق عبر نافذة المشاركة الأصلية في أندرويد
- **Wakelock Plus** (`wakelock_plus`) لإبقاء الشاشة مضاءة

## المعمارية وإدارة الحالة

يعتمد التطبيق على معمارية طبقية نظيفة تفصل بين الواجهة، ومنطق الحالة، وطبقة البيانات:

- `core/`: الثوابت، نظام الألوان الدلالي (`AppColors`)، السمات (`AppTheme`)، والخدمات المغلفة (`HapticService`, `WakelockService`, `ShareService`, `UrlLauncherService`).
- `data/`: النماذج (`Dhikr`, `AppSettings`)، قائمة الأذكار المدمجة (`DefaultAdhkar`)، خدمة التخزين المحلي (`LocalStorageService`)، والمستودع (`SakeenaRepository`).
- `features/`: شاشات التطبيق المنفصلة (`home`, `adhkar`, `settings`, `contact`, `about`, `shell`) ومتحكم الحالة (`CounterController`).

**لماذا `ChangeNotifier` + `ListenableBuilder`؟**
تم اختيار `ChangeNotifier` المدمج في Flutter مع `ListenableBuilder` بدلاً من مكتبات إدارة الحالة الثقيلة للحفاظ على خفة التطبيق وسرعة بنائه دون تعقيد أو تعارضات، مع إبقاء طبقة `SakeenaRepository` منفصلة لتسهيل إضافة ميزات مستقبلية مثل الإحصائيات أو السجل التاريخي دون إعادة كتابة الواجهات.

## المتطلبات

- Flutter SDK (الإصدار المستقر `>= 3.24.0`)
- Dart SDK (`>= 3.4.0`)
- Java 17 (لتشغيل Gradle وبناء Android)
- Android SDK (الحد الأدنى `minSdk = 24` — Android 7.0)

## التثبيت والتشغيل

```bash
flutter pub get
flutter run
```

## فحص الجودة والاختبارات

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

## بناء ملف APK شامل (Universal APK)

```bash
flutter build apk --release
```

سيتم إنتاج الملف في المسار:
`build/app/outputs/flutter-apk/app-release.apk`

## إعداد توقيع الإصدار (Release Signing)

> **تنبيه مهم**: لا ترفع ملف المفتاح (`.keystore` أو `.jks`) أو ملف `android/key.properties` إلى مستودع عام أبداً. احتفظ بنسخة احتياطية آمنة من ملف المفتاح وكلمات المرور؛ ففقدان مفتاح التوقيع يمنعك من إصدار تحديثات مستقبلية للتطبيق بنفس الهوية.

### 1. إنشاء مفتاح التوقيع محلياً

```bash
keytool -genkey -v -keystore release.keystore -alias sakeena -keyalg RSA -keysize 2048 -validity 10000
```

### 2. التوقيع المحلي

1. ضع ملف `release.keystore` داخل مجلد `android/app/`.
2. انسخ `android/key.properties.example` إلى `android/key.properties` وأدخل القيم الحقيقية.
3. شغّل `flutter build apk --release`.

### 3. إعداد GitHub Actions Secrets للبناء السحابي

لإصدار نسخة موقّعة تلقائياً عبر GitHub Actions، حوّل ملف المفتاح إلى Base64:

- **macOS / Linux**:
  ```bash
  base64 -w 0 release.keystore
  ```
- **Windows (PowerShell)**:
  ```powershell
  [Convert]::ToBase64String([IO.File]::ReadAllBytes("release.keystore"))
  ```

ثم أضف المتغيرات التالية في إعدادات المستودع (`Settings > Secrets and variables > Actions`):

- `ANDROID_KEYSTORE_BASE64`: النص الناتج عن تحويل المفتاح إلى Base64.
- `ANDROID_KEYSTORE_PASSWORD`: كلمة مرور ملف المفتاح.
- `ANDROID_KEY_ALIAS`: الاسم المستعار للمفتاح (مثلاً `sakeena`).
- `ANDROID_KEY_PASSWORD`: كلمة مرور الاسم المستعار.

في حال عدم توفر الأسرار، سيقوم سير العمل ببناء نسخة اختبارية (`sakeena-test-debug-apk`) وتسميتها بوضوح كنسخة اختبار/تصحيح وليس كإصدار نهائي.

### 4. تنزيل ملف APK من GitHub Actions

1. افتح تبويب **Actions** في مستودعك على GitHub.
2. اختر آخر تشغيل مكتمل لسير العمل **Android Build & Test**.
3. من قسم **Artifacts** في الأسفل، نزّل `sakeena-release-universal-apk` (أو `sakeena-test-debug-apk` في حال عدم ضبط التوقيع).

## هيكل المشروع

```text
sakeena/
├── .github/workflows/android-build.yml
├── android/
├── assets/icons/sakeena_icon.png
├── lib/
│   ├── app.dart
│   ├── main.dart
│   ├── core/
│   ├── data/
│   └── features/
├── scripts/generate_icons.py
├── test/
├── analysis_options.yaml
├── pubspec.yaml
└── README.md
```

## التواصل مع المطور

- Telegram: `@U_S5S` ([https://t.me/U_S5S](https://t.me/U_S5S))
- قناة التطبيق: [https://t.me/+S2Z-R-55BwQ5NmU8](https://t.me/+S2Z-R-55BwQ5NmU8)
