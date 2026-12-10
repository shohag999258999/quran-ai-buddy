import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// আমাদের সম্পর্কে + গোপনীয়তা নীতি + শিক্ষকের পরিচয়।
///
/// সহজ বাংলায় লেখা। কোনো নাম, যোগ্যতা বা যোগাযোগের তথ্য বানানো
/// হয়নি — শুধু যাচাই করা তথ্য আছে; যা জানা নেই, তা লেখা হয়নি।
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('আমাদের সম্পর্কে')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle('অ্যাপ সম্পর্কে'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'কুরআন AI Buddy — কুরআন শেখার AI বন্ধু। সহজ বাংলায় তাজউইদ, '
                'তিলাওয়াত, কুইজ ও দৈনিক সবক। আসল কারির তিলাওয়াত শুনে শিখুন, '
                'নিজে পড়ুন, মুখস্থ করুন — ধাপে ধাপে, আলিফ-বা থেকে পুরো কুরআন পর্যন্ত।\n\n'
                'AI কখনো কুরআন পড়ে না — সব অডিও আসল কারির রেকর্ডিং।',
                style: TextStyle(fontSize: 19, height: 1.6),
              ),
            ),
          ),
          const SectionTitle('গোপনীয়তা নীতি'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'আমরা কী তথ্য নিই',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• আপনার নাম, ফোন নম্বর বা ঠিকানা — কিছুই নেওয়া হয় না।\n'
                    '• কোনো অ্যাকাউন্ট খুলতে হয় না, লগইন করতে হয় না।\n'
                    '• আপনার অগ্রগতি (বুকমার্ক, স্ট্রিক, হাইলাইট, নোট) শুধু '
                    'আপনার ফোনে সেভ থাকে — আমাদের কোনো সার্ভারে পাঠানো হয় না।\n'
                    '• শিশুদের কোনো তথ্য সংগ্রহ করা হয় না।',
                    style: TextStyle(fontSize: 18, height: 1.6),
                  ),
                  SizedBox(height: 14),
                  Text(
                    'ইন্টারনেট থেকে যা আনা হয়',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• সূরার লেখা, অনুবাদ ও তিলাওয়াতের অডিও AlQuran Cloud '
                    'সার্ভার থেকে আসে; নামাজের সময় ও হিজরি তারিখ Aladhan '
                    'সার্ভার থেকে আসে। এগুলো আনতে ইন্টারনেট লাগে।\n'
                    '• এই সার্ভারগুলো আপনার ফোনের সাধারণ তথ্য (যেমন IP ঠিকানা) '
                    'দেখতে পারে — সেটা তাদের নিজের নিয়মে চলে, আমাদের নিয়ন্ত্রণে নেই।',
                    style: TextStyle(fontSize: 18, height: 1.6),
                  ),
                  SizedBox(height: 14),
                  Text(
                    'বিজ্ঞাপন ও পেমেন্ট',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• পড়ার সময় কোনো বিজ্ঞাপন দেখানো হয় না।\n'
                    '• অ্যাপের ভেতরে কোনো পেমেন্ট নেওয়া হয় না।',
                    style: TextStyle(fontSize: 18, height: 1.6),
                  ),
                ],
              ),
            ),
          ),
          const SectionTitle('শিক্ষকের পরিচয়'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'শোহাগ শেখ',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'সোহাগ শেখ বাংলা কুরআন একাডেমি',
                    style: TextStyle(fontSize: 19),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'কুরআন ও আরবি শিক্ষক। অনলাইনে ও সরাসরি ক্লাস নেন। '
                    'প্রথম ট্রায়াল ক্লাস ফ্রি।',
                    style: TextStyle(fontSize: 18, height: 1.55),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'যোগাযোগ: শুধু Messenger, WhatsApp বা imo-তে।',
                    style: TextStyle(fontSize: 18, height: 1.55),
                  ),
                ],
              ),
            ),
          ),
          const SectionTitle('কনটেন্ট যাচাই'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'অ্যাপের সব কনটেন্ট (দোয়া, হাদিস, নাম, তাজউইদের নিয়ম) শিক্ষকের '
                'অনুমোদনের পর যোগ করা হয়। আলেম পর্যালোচনা বোর্ডের ব্যবস্থা '
                'করা হচ্ছে — ভবিষ্যতে আলেমরা যাচাই করবেন, ইনশাআল্লাহ।\n\n'
                'অ্যাপ কখনো ফতোয়া দেয় না, আলেম বলে দাবি করে না। কোনো বিষয়ে '
                'সন্দেহ হলে আপনার শিক্ষক বা আলেমের সাথে কথা বলুন।\n\n'
                'ভুল কিছু চোখে পড়লে শিক্ষককে জানান — ঠিক করে দেওয়া হবে, ইনশাআল্লাহ।',
                style: TextStyle(fontSize: 18, height: 1.6),
              ),
            ),
          ),
          const SectionTitle('অডিও কৃতজ্ঞতা'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'কায়দার ২৯ হরফের উচ্চারণ: Ruaa GHAREEB-এর রেকর্ডিং '
                '(উইকিমিডিয়া কমন্স, CC BY-SA 4.0)। আসল মানুষের কণ্ঠে '
                'হরফের নাম শোনা যায়।\n\n'
                'সূরার তিলাওয়াত: AlQuran Cloud-এর আসল কারিদের রেকর্ডিং।',
                style: TextStyle(fontSize: 18, height: 1.6),
              ),
            ),
          ),
          const SectionTitle('সংস্করণ'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'সংস্করণ: ১.০.০\nপ্যাকেজ: com.quranbuddy.app',
                style: TextStyle(fontSize: 18, height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
