# تشغيل «أثر طيب»

1. ثبّت Flutter 3.50.4 وJDK 21، ثم: `flutter create --org com.example athar`
2. انسخ مجلدات `lib` و`android` و`ios` من هنا فوق المشروع الجديد.
3. داخل المشروع: `flutter pub add home_widget:0.11.0 image_picker:1.2.4`

## أندرويد
- انسخ محتوى `android/manifest-receivers.xml` داخل `<application>` في `android/app/src/main/AndroidManifest.xml`.
- `flutter run`، ثم اضغط مطولاً على الشاشة الرئيسية > الأدوات (Widgets).

## آيفون (يحتاج جهاز Mac و Xcode، و iOS 17 أو أحدث)
- افتح `ios/Runner.xcworkspace`.
- File > New > Target > Widget Extension باسم `AtharWidgets`، بدون Live Activity أو Configuration Intent.
- احذف ملفات Swift التي أنشأها Xcode وأضف `AtharWidgets.swift` إلى الهدف.
- أضف App Group باسم `group.com.example.athar` للهدفين Runner و AtharWidgets.
- اجعل Minimum Deployment للـ extension هو 17.0.
- في `Runner/Info.plist` أضف `NSPhotoLibraryUsageDescription` مع سبب مثل «لاختيار صورة المتوفى».

## قبل النشر
- راجع الآيات على المصحف وراجع الأدعية والأذكار.
- غيّر `com.example` إلى معرّفك في كل الملفات.
