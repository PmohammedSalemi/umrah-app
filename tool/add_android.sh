#!/usr/bin/env bash
# يضيف منصة Android ويبني APK. شغّله من جذر المشروع:  bash tool/add_android.sh
# على ويندوز شغّله من Git Bash.
set -euo pipefail

APP_ID="com.mohammedalsalmi.umrah"
APP_LABEL="تطبيق العمرة"
die() { echo; echo "توقف: $*"; exit 1; }

[ -f pubspec.yaml ] || die "شغّل السكربت من جذر المشروع (حيث pubspec.yaml)."
command -v flutter >/dev/null || die "أمر flutter غير موجود في PATH."
[ ! -e android ] || die "مجلد android موجود مسبقًا. لن أعدّله."
exec > >(tee android_setup.log) 2>&1

echo "== 1) الإصدار والفحص (قبل أي تعديل)"
flutter --version
flutter doctor || true
read -r -p "إن كان Android toolchain سليمًا [✓] اضغط Enter للمتابعة، أو Ctrl+C للإلغاء: " _ || true

BACKUP="../umrah_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP"
cp -R lib assets pubspec.yaml "$BACKUP/"
echo "النسخة الاحتياطية: $BACKUP"

echo "== 2) إضافة منصة Android"
NAME=$(awk '/^name:/ {print $2; exit}' pubspec.yaml | tr -d '\r')
snapshot() {
  local d
  for d in lib assets test; do
    if [ -d "$d" ]; then find "$d" -type f -exec cksum {} +; fi
  done | sort
  cksum pubspec.yaml
}
BEFORE=$(snapshot)
HAD_WIDGET_TEST=0; [ -f test/widget_test.dart ] && HAD_WIDGET_TEST=1
flutter create --platforms=android --project-name "$NAME" .
# flutter create يضيف اختبارًا افتراضيًا لا يخص هذا التطبيق
if [ "$HAD_WIDGET_TEST" = 0 ] && [ -f test/widget_test.dart ]; then
  rm test/widget_test.dart
  echo "حُذف test/widget_test.dart الذي أنشأه flutter create للتو."
fi
AFTER=$(snapshot)
if [ "$BEFORE" != "$AFTER" ]; then
  diff <(echo "$BEFORE") <(echo "$AFTER") || true
  die "تغيّر ملف في lib أو assets أو test أو pubspec.yaml. راجع الفرق أعلاه."
fi
echo "تأكيد: لم يتغيّر أي ملف في lib وassets وtest وpubspec.yaml."

MANIFEST=android/app/src/main/AndroidManifest.xml
GRADLE=android/app/build.gradle.kts
[ -f "$GRADLE" ] || GRADLE=android/app/build.gradle

echo "== 3 و5) الاسم والأذونات"
export APP_ID APP_LABEL
perl -0pi -e 's/android:label="[^"]*"/android:label="$ENV{APP_LABEL}"/' "$MANIFEST"
export PERMS='    <!-- INTERNET: الاتصال بالشبكة -->
    <uses-permission android:name="android.permission.INTERNET"/>
    <!-- RECORD_AUDIO: المساعد الصوتي -->
    <uses-permission android:name="android.permission.RECORD_AUDIO"/>
    <!-- الموقع: تنبيهات المواقيت والحرم والقبلة والصلاة -->
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <!-- POST_NOTIFICATIONS: إشعارات التنبيهات -->
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <!-- VIBRATE: الاهتزاز عند تأكيد الشوط -->
    <uses-permission android:name="android.permission.VIBRATE"/>'
perl -0pi -e 's/(<manifest\b[^>]*>)/$1\n$ENV{PERMS}/' "$MANIFEST"
grep -qF "android:label=\"$APP_LABEL\"" "$MANIFEST" || die "لم يُضبط اسم التطبيق."
[ "$(grep -c '<uses-permission' "$MANIFEST")" = 6 ] || die "عدد الأذونات ليس 6، راجع $MANIFEST"

echo "== 4) معرف الحزمة"
perl -pi -e 's/(applicationId\s*=?\s*)"[^"]*"/$1"$ENV{APP_ID}"/' "$GRADLE"
grep -qF "\"$APP_ID\"" "$GRADLE" || die "لم يُضبط applicationId في $GRADLE"
echo "applicationId = $APP_ID  (لا يمكن تغييره بعد النشر على المتجر)"

echo "== 6) minSdk (تُرك على قيمة Flutter الافتراضية)"
grep -n "minSdk" "$GRADLE" || true

echo "== 7) الأيقونة: تُركت الافتراضية (لا توجد في assets صورة مربعة مصممة كأيقونة)."

echo "== 10) .gitignore"
touch .gitignore
[ -z "$(tail -c1 .gitignore)" ] || echo >> .gitignore
for line in 'build/' '.dart_tool/' '.idea/' '*.iml' '*.log' '*.apk' \
    '.flutter-plugins' '.flutter-plugins-dependencies' '.packages' \
    'android/.gradle/' 'android/local.properties' \
    'android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java' \
    'android/key.properties' '*.jks' '*.keystore'; do
  grep -qxF "$line" .gitignore || echo "$line" >> .gitignore
done

echo "== 8) pub get و analyze"
flutter pub get
flutter analyze --no-fatal-infos --no-fatal-warnings \
  || die "flutter analyze وجد أخطاء. أرسل لي ملف android_setup.log"

echo "== 9) البناء"
MODE=release
if ! flutter build apk --release 2>&1 | tee build_release.log; then
  grep -qiE "signing|keystore" build_release.log \
    || die "فشل البناء لسبب غير التوقيع. أرسل لي ملف android_setup.log"
  MODE=debug
  flutter build apk --debug
fi
cp "build/app/outputs/flutter-apk/app-$MODE.apk" umrah-app.apk
echo
echo "تم ($MODE). الملف: $(pwd)/umrah-app.apk"
ls -lh umrah-app.apk | awk '{print "الحجم:", $5}'
