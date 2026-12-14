# OTLOB: دراسة حالة

تطبيق لطلب القهوة والطعام، أُعيد بناؤه من ملف Figma مجتمعي إلى تطبيق Flutter حقيقي، ثم وُصل بـ Firebase. الكود منشور في هذا المستودع، فما تقرأه هنا هو ما يعمل فعلاً.

[**الديمو**](https://mostafa-ghonime.github.io/flutter-otlob-app/) · [**Firebase Hosting**](https://otlob-app-eg.web.app) · [**ملف Figma**](https://www.figma.com/design/bMsbBO4IuHUvK7tiOjUDnM/OTLOB-App)

![Flutter](https://img.shields.io/badge/Flutter-Dart-FF6B3D?style=flat-square)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%C2%B7%20Firestore%20%C2%B7%20FCM-FFC24B?style=flat-square)
![Figma](https://img.shields.io/badge/Figma-to%20Flutter-111827?style=flat-square)
![Tests](https://img.shields.io/badge/tests-46%20passing-2E7D32?style=flat-square)

<img src="docs/case-study/hero-3d.jpg" width="100%" alt="الشاشة الرئيسية على هاتف ثلاثي الأبعاد">

## ما هو التطبيق

- 12 شاشة: onboarding، تسجيل الدخول، إنشاء حساب، الرئيسية، استكشاف، تصفية، كل المطاعم، تفاصيل مطعم، تفاصيل منتج، السلة، الطلبات، الحساب. شاشة التصفية تخدم الـ brand والفئة، فالمسارات 13
- theme واحد، وmodel واحد للسلة، و34 widget مشتركة، و46 اختباراً
- catalog مدمج: 17 منتجاً و8 فئات و3 brands، مع 5 مطاعم وقوائمها، فيفتح التطبيق بمحتوى ولا يعرض صفحة فارغة
- Firebase Auth عبر GitHub، وFirestore خلف طبقة repository، وقواعد أمان لكل مستخدم، وقائمة إشعارات داخل التطبيق
- حركة مكتوبة يدوياً: دخول متتابع، وانتقالات fade-through، وhero على صورة المنتج، واستجابة للضغط، واحترام إعداد تقليل الحركة

## من Figma إلى Flutter

كل زوج أدناه هو إطار Figma على اليسار، مُلتقط من الملف بالحجم الذي صُمم عليه، والبناء العامل على اليمين، مُلتقط بدقة 390x844 @2x. الطول نفسه والترتيب نفسه والمسافات نفسها، فيمكن قراءة الجانبين مقابل بعضهما.

تسع شاشات من الشاشات الاثنتي عشرة موضوعة هنا بجانب إطاراتها. الشاشات الثلاث الباقية، onboarding وتفاصيل المطعم وتفاصيل المنتج، تُضاف في مرحلة التحقق البصري.

### تسجيل الدخول

![](docs/figma-to-flutter/login.png)

حقلان وصف "تذكرني" وثلاثة أزرار دخول. الإطار يعرض الحالة الساكنة، والبناء يتحقق من الحقلين ويُبقي الزر فوق لوحة المفاتيح عند فتحها. وزر «Forgot password» يرسل رابط إعادة تعيين كلمة السر عبر Firebase إلى البريد المكتوب في الحقل، ويقول ما حدث في الحالتين، فلا يبدو الزر كأنه لم يفعل شيئاً.

### إنشاء حساب

![](docs/figma-to-flutter/signup.png)

الاسم والبريد وحقلان لكلمة المرور. الإطار يتركها فارغة، والبناء يتحقق من قواعد كلمة المرور قبل السماح بالحساب.

### الرئيسية

![](docs/figma-to-flutter/home.png)

البانر والفئات والـ brands ثلاث شرائط تتحرك أفقياً كل واحدة بمفردها، والنقاط تتبع البانر أثناء حركته. الجرس يعد الإشعارات غير المقروءة للحساب المسجل.

### استكشاف

![](docs/figma-to-flutter/explore.png)

ثماني فئات وثلاث brands من قائمة واحدة، ولكل فئة أيقونتها الخاصة بدل تكرار أيقونة واحدة.

### تصفية حسب الـ brand

![](docs/figma-to-flutter/filter-brand.png)

الأزرار فوق الشبكة مرشحات حقيقية، والعدد والشبكة يقرآن من قائمة المنتجات نفسها.

### تصفية حسب الفئة

![](docs/figma-to-flutter/filter-category.png)

الفئة المختارة في شاشة الاستكشاف تنتقل إلى هذه الشاشة، فلا يمكن أن يختلف الشريط العلوي عن النتائج.

### كل المطاعم

![](docs/figma-to-flutter/restaurants.png)

الإطار يعرض ثلاث بطاقات ويطبع عبارة "124 CURATED SPOTS". البناء يطبع العدد الحقيقي: خمسة مطاعم دون تصفية، والرقم يتغير مع أزرار "Open now" و"Fast delivery" و"Offers" كلما ضيّقت القائمة.

### السلة

![](docs/figma-to-flutter/cart.png)

كل زيادة أو نقصان يعيد حساب المجموع الفرعي ورسوم التوصيل والإجمالي، والشارة على التبويب تعد القطع فلا تختلف مع الرأس.

### الطلبات

![](docs/figma-to-flutter/orders.png)

لكل طلب لون حالته، وللشاشة حالة لليوم الذي لم يُطلب فيه بعد. وعند وجود حساب مسجل تأتي القائمة من Firestore، وتذكر الشاشة مصدرها.

### الحساب

![](docs/figma-to-flutter/profile.png)

صفوف القائمة وبطاقة العنوان وتسجيل الخروج. الرأس يقرأ الحساب الذي سجّل الدخول عبر Firebase، ويعود إلى الملف الشخصي المدمج عند عدم وجود حساب.

<img src="docs/case-study/ring-3d.jpg" width="100%" alt="شاشات التطبيق في حلقة ثلاثية الأبعاد">

## الحركة

الحركة نظام صغير، لا زخرفة موزعة على الشاشات.

- `lib/motion/app_motion.dart` يجمع كل المدد والمنحنيات في مكان واحد: 130 مللي ثانية لاستجابة الضغط، و240 لدخول عناصر القائمة، و360 لوصول الشاشة، و55 بين عنصرين في قائمة متتابعة، و380 لانتقال صورة المنتج بين شاشتين
- `AppMotion.staggerAt(index)` توزع أقسام الرئيسية: الرأس أولاً، ثم البحث، ثم البانر، ثم كل صف
- `fadeThroughRoute` هو انتقال الصفحة الوحيد، وصورة المنتج تحمل hero بين البطاقة وشاشة التفاصيل
- شارة السلة وعدادات الكمية تنتقل إلى القيمة الجديدة بدل القفز إليها
- كل حركة تتحقق من إعداد تقليل الحركة في النظام وتعرض الحالة النهائية دون حركة

## Firebase

طبقة Firebase كود حقيقي على مشروع حقيقي. وهذا بالضبط ما يعمل وما لا يعمل:

| الجزء | الحالة |
| --- | --- |
| مشروع Firebase | يعمل: `otlob-app-eg` (OTLOB App)، خطة Spark، دون فاتورة، Firestore في `eur3` |
| تسجيل الدخول عبر GitHub | مُفعّل على المشروع، مع GitHub OAuth app مسجل على auth handler |
| قواعد Firestore | منشورة، ومتحقق منها بطلبات حقيقية: مستند مستخدم آخر يعيد 403، ومستند catalog غير موجود يعيد 404، والكتابة في catalog تعيد 403، والكتابة في ملف شخصي آخر تعيد 403 |
| مستندات الـ catalog | غير محمّلة. `tool/seed_catalog.mjs` موجود في المستودع، وإلى أن يعمل يقرأ التطبيق الـ catalog المدمج |
| Hosting | منشور: بناء الويب يعمل على `otlob-app-eg` عبر https://otlob-app-eg.web.app و https://otlob-app-eg.firebaseapp.com |
| إرسال الإشعارات | `workers/fcm-sender` عامل Cloudflare جاهز للنشر، وغير منشور. الإشعارات داخل التطبيق تعمل دونه |
| الإشعارات داخل التطبيق | كود يعمل: الجرس يعد المستندات غير المقروءة في `users/{uid}/notifications` |

كيف جُمعت الطبقة:

- `lib/services/app_services.dart` يشغّل Firebase مرة واحدة عند الإقلاع. وإذا تعذّر ذلك تبقى كل الخدمات null، وتعود الشاشات إلى الـ catalog المدمج، وتقول الواجهة إنها تعمل دون اتصال بدل الادعاء بغيره
- `auth_service.dart` يغلّف `FirebaseAuth` ويعرض الحساب كـ model بسيط، فلا تستورد الشاشات أي حزمة Firebase
- `order_repository.dart` يحوّل مستندات `users/{uid}/orders` إلى model الطلب الخاص بالتطبيق، فتقف أنواع Firestore عند حدود الـ repository
- `notification_repository.dart` يراقب قائمة الإشعارات ويعلّم السطر كمقروء
- عند الدفع يُكتب مستند الطلب، وتعرض شاشة الطلبات طلبات الحساب وتقول بصراحة هل تعرض Firestore أم طلبات الجلسة الحالية أم طلبات التصميم

```
firestore.rules
catalog/{docId}                read: anyone    write: nobody
users/{uid}                    read/write: that account only
users/{uid}/orders/{orderId}   read: that account; create: that account, validated
users/{uid}/notifications/{id} read: that account; write: nobody
```

## البنية

```
lib/
  app.dart          الـ MaterialApp: الـ theme والمسارات والشاشة الأولى
  main.dart         نقطة الدخول، والمكان الوحيد الذي ينتظر Firebase
  routes.dart       كل أسماء المسارات، والانتقال المشترك
  models/           بيانات بسيطة: product وrestaurant وcategory وسطر سلة وorder وapp user
  data/             catalog.dart، المصدر الوحيد للـ catalog المدمج
  state/            cart_model.dart، الحالة المتغيرة الوحيدة
  services/         Firebase خلف ثلاث واجهات صغيرة: auth وorders وnotifications
  motion/           المدد والمنحنيات واحترام تقليل الحركة
  screens/          12 شاشة، مجلد لكل جزء
  widgets/          34 widget مشتركة: بطاقات وشرائح وstepper وshimmer وحالة فراغ
  theme/            الألوان وأنماط النص والـ ThemeData التي ترثها كل شاشة
test/               13 ملفات، 46 اختباراً
tool/               seed_catalog.mjs، سكربت رفع الـ catalog
workers/fcm-sender/ عامل Cloudflare الذي يرسل الإشعارات
docs/               صور المقارنة في هذه الصفحة
```

**مسار الحالة.** الـ `Catalog` بيانات للقراءة فقط ولا تتغير أثناء التشغيل. والـ `CartModel`، وهو `ChangeNotifier` متاح فوق الـ shell، هو الحالة المتغيرة الوحيدة: الشاشات تضيف إليه وتستمع منه. والإجماليات وعدد القطع وشارة التبويب كلها getters على الكائن نفسه، فلا يمكن أن يعرض الرأس والشارة وزر الدفع أرقاماً مختلفة. وبيانات الخادم تصل عبر الخدمات الثلاث ولا تمس السلة.

## الجودة

- `flutter analyze` يعرض 69 ملاحظة، كلها التحذير نفسه من Flutter SDK بشأن `package:flutter/material.dart`، وبناء الويب release نظيف
- 46 اختباراً: حساب السلة ودمج السطور، وإجماليات شاشة السلة وحالة الفراغ، وهيكل التحميل في الرئيسية والبحث، ومسار الـ onboarding، وخيارات المنتج وتغير السعر، والتحقق في تسجيل الدخول، وفك ترميز الأصول، وتنسيق العملة والتاريخ
- الشاشات تعود إلى البيانات المدمجة وتقول ذلك، فلا تفشل شاشة إلى صفحة فارغة

## الحالة بصراحة

- مسار تسجيل الدخول عبر GitHub يعمل: مُهيّأ في المشروع، والتسجيل اتكمّل من متصفح عادي على الديمو المستضاف
- الـ catalog مدمج وغير محمّل: Firestore فارغ إلى أن يعمل `tool/seed_catalog.mjs` بـ service account
- Hosting وعامل الإشعارات مُهيّآن وجاهزان، وغير منشورين
- الدفع نقداً عند الاستلام، وصف البطاقة في التصميم placeholder ويبقى كذلك
- كل شيء على خطة Firebase المجانية، ولا يحتاج أي جزء هنا إلى فاتورة
- عنوان شاشة الدخول هو التصحيح الوحيد المتعمد للتصميم: الإطار يكتب "Hi, Wecome Back!"، وهو هنا "Hi, Welcome Back!"، لأن دراسة الحالة العامة تُقرأ ككتابة صاحبها

## نسبة التصميم

الواجهة من تصميم Kemo Tamer، منشورة في ملف Figma المجتمعي [OTLOB App](https://www.figma.com/design/bMsbBO4IuHUvK7tiOjUDnM/OTLOB-App). والتنفيذ وطبقة Firebase ونظام الحركة في هذا المستودع من عملي. والواجهة منقولة بأمانة، باستثناء واحد متعمد: عنوان شاشة الدخول مكتوب في الإطار بخطأ إملائي ("Wecome Back") وصُحّح هنا. وكل نص آخر يتبع الإطار، حتى حيث يختلف إطاران.

## التواصل

مصطفى غنيم · [GitHub](https://github.com/mostafa-ghonime) · [LinkedIn](https://www.linkedin.com/in/mostafaghonime10) · mostafaghonime1@gmail.com
