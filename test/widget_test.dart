// কুরআন AI Buddy — স্মোক টেস্ট: অ্যাপটি খুলে হোম স্ক্রিন দেখায় কিনা যাচাই করে।
//
// আগে এখানে Flutter-এর ডিফল্ট কাউন্টার-টেস্ট ছিল, যেটা ভুল ছিল:
// `material_ui` নামে কোনো প্যাকেজ এই প্রজেক্টে নেই, আর `MyApp` নামে
// কোনো ক্লাসও নেই — ফলে `flutter analyze` ধাপে বিল্ড ভেঙে যেত।

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran_ai_buddy/main.dart';
import 'package:quran_ai_buddy/services/storage_service.dart';

void main() {
  testWidgets('অ্যাপ খুলে হোম স্ক্রিন দেখায়', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_done': true});
    // হোম স্ক্রিন initState-এ StorageService ব্যবহার করে — main()-এর
    // init() ছাড়া টেস্টে সেটা আগে ডাকতে হয়।
    await StorageService.init();
    await tester.pumpWidget(const QuranAiBuddyApp());
    await tester.pumpAndSettle();
    expect(find.text('কুরআন AI Buddy'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
