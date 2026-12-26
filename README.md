# شد (Shidd)

تطبيق تمارين شخصي بمنبه قوي، مكتوب بـ Flutter. البداية على Android، والكود متوافق مع iOS.

الخطة والقرارات في [docs/PLAN.md](docs/PLAN.md).

## التشغيل على جهاز جديد

المطلوب: Docker وGit وVS Code مع إضافة Dev Containers. الباقي كله (Flutter وJava وAndroid SDK) بينزل لوحده جوه الحاوية.

1. اعمل clone للمشروع وافتحه في VS Code.
2. اختار **Dev Containers: Reopen in Container**. أول مرة بتنزل كام جيجا، وبعدها بيفتح بسرعة.

من غير VS Code:

```bash
docker compose -f .devcontainer/compose.yaml up -d --build
docker compose -f .devcontainer/compose.yaml exec dev bash
```

## الأوامر (جوه الحاوية، من `/workspace`)

| الأمر | الوظيفة |
|---|---|
| `bash scripts/check.sh` | فحص الكود وتشغيل الاختبارات |
| `bash scripts/apk.sh` | بناء `dist/workouts.apk` للموبايل |
| `bash scripts/phone.sh` (من Git Bash على ويندوز، مش الحاوية) | بناء وتثبيت وفتح التطبيق على الموبايل بالـ USB |
| `bash scripts/fonts.sh` | تنزيل خط التطبيق؛ بيشتغل لوحده مع الفحص والبناء |
| `cd app && flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8090` | معاينة في المتصفح على http://localhost:8090 |

## التجربة على الموبايل بالـ Wi-Fi

الموبايل والكمبيوتر على نفس الشبكة:

1. فعّل **Developer options** ثم **Wireless debugging** على الموبايل.
2. اختار **Pair device with pairing code**، ثم `adb pair IP:PAIRING_PORT` واكتب الكود.
3. `adb connect IP:PORT` بالعنوان الظاهر في شاشة Wireless debugging الرئيسية.
4. `cd app && flutter run`

## اللي مش موجود على GitHub

الأدوات والمكتبات والـ builds بتتخزن في Docker مش في المشروع. الإصدارات متثبتة في `.devcontainer/Dockerfile` و`app/pubspec.lock`، فأي جهاز بينزل نفس النسخ.

مفتاح توقيع الـ APK الحالي مؤقت وبيختلف من جهاز لجهاز، فـ APK مبني على جهاز تاني مش هيتسطب فوق القديم. لازم نعمل مفتاح ثابت قبل ما نسجل بيانات تمرين حقيقية.

## قواعد المشروع

- المنبه للموبايلات بس. أي كود منبه يعدي على `supportsAlarms` في `app/lib/core/device_features.dart`.
- أي قيمة ممكن المستخدم يحب يغيرها تبقى إعداد، مش رقم ثابت في الشاشة.
- العربي والإنجليزي مع بعض دايمًا: أي نص يتضاف في ملفين `app/lib/l10n/*.arb`، والاختبارات بتفشل لو ناقص في لغة.
- فولدر `references/` نسخة محلية فقط ومش موجود على Git. رسوماته مرجع شخصي وما تتنشرش مع التطبيق.
