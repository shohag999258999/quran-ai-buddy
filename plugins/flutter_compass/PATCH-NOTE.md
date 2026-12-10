# flutter_compass — লোকাল প্যাচ করা কপি (2026-12-09)

**কেন:** pub.dev-এর flutter_compass 0.8.1-এর `android/build.gradle` অনেক
পুরনো (AGP 4.1.1, পুরনো DSL) — এই প্রজেক্টের AGP 9.3.1-এ বিল্ড ভেঙে
যায় (`compileReleaseJavaWithJavac`-এ `NoSuchElementException`)।

**কী বদলানো হয়েছে:** শুধু `android/build.gradle` আধুনিক করা হয়েছে
(geolocator_android-এর ধাঁচে) + `lib/flutter_compass.dart`-এ ৩টি
info-লেভেল lint ঠিক করা হয়েছে (`?? null` ও অপ্রয়োজনীয় `const`
সরানো — আচরণে কোনো বদল নেই)। Java প্লাগইন কোড, LICENSE (MIT) —
সব হুবহু আসল।

**পরে:** flutter_compass-এর নতুন ভার্সনে build.gradle ঠিক হলে এই
ফোল্ডার মুছে অ্যাপের `pubspec.yaml` থেকে `dependency_overrides`
সরিয়ে দিলেই হবে।
