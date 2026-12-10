import 'package:material_ui/material_ui.dart';

import '../data/islamic_topics.dart';
import '../services/sabaq_service.dart';
import '../theme.dart';

/// যাকাত হিসাব — শেখার জন্য। কোনো ব্যক্তিগত ফতোয়া দেওয়া হয় না।
///
/// নিসাব: সোনা প্রায় ৮৫ গ্রাম (২০ দিনার), রুপা প্রায় ৫৯৫ গ্রাম
/// (২০০ দিরহাম); হার ২.৫%। সোনা-রুপার দাম প্রতিদিন বদলায়, তাই
/// ব্যবহারকারী আজকের দাম নিজে লিখবেন — অ্যাপে কোনো নির্দিষ্ট
/// টাকার নিসাব লিখে রাখা হয়নি।
class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  ColorScheme get _cs => Theme.of(context).colorScheme;
  AppThemeColors get _tc => context.themeColors;
  final _goldGrams = TextEditingController();
  final _goldPrice = TextEditingController();
  final _silverGrams = TextEditingController();
  final _silverPrice = TextEditingController();
  final _cash = TextEditingController();

  double _goldZakat = 0;
  double _silverZakat = 0;
  double _cashZakat = 0;
  bool _calculated = false;

  /// নিসাব যাচাইয়ের ফল — নিচে দেখানো হয়।
  bool _belowNisab = false;
  bool _nisabChecked = false;
  double _totalValue = 0;
  double _nisabValue = 0;

  @override
  void dispose() {
    _goldGrams.dispose();
    _goldPrice.dispose();
    _silverGrams.dispose();
    _silverPrice.dispose();
    _cash.dispose();
    super.dispose();
  }

  double _num(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  void _calculate() {
    // নিসাব যাচাই: মোট সম্পদ নিসাবের নিচে থাকলে যাকাত আসে না —
    // তাই দাম না লিখে শুধু ওজন লিখলে ২.৫% বসিয়ে দেওয়া হয় না।
    // নিসাবের দাম: রুপার দাম দেওয়া থাকলে রুপার নিসাব (৫৯৫ গ্রাম),
    // নইলে সোনার নিসাব (৮৫ গ্রাম)। দুটো দামই না থাকলে নিসাব যাচাই
    // করা যায় না — তখন হিসাব দেখানো হয়, সাথে সতর্কবার্তা থাকে।
    final goldValue = _num(_goldGrams) * _num(_goldPrice);
    final silverValue = _num(_silverGrams) * _num(_silverPrice);
    final cashValue = _num(_cash);
    final totalValue = goldValue + silverValue + cashValue;
    double? nisabValue;
    if (_num(_silverPrice) > 0) {
      nisabValue = kZakatSilverNisabGrams * _num(_silverPrice);
    } else if (_num(_goldPrice) > 0) {
      nisabValue = kZakatGoldNisabGrams * _num(_goldPrice);
    }
    setState(() {
      _goldZakat = goldValue * kZakatRate;
      _silverZakat = silverValue * kZakatRate;
      _cashZakat = cashValue * kZakatRate;
      _totalValue = totalValue;
      _nisabValue = nisabValue ?? 0;
      _nisabChecked = nisabValue != null;
      _belowNisab = nisabValue != null && totalValue < nisabValue;
      _calculated = true;
    });
  }

  String _money(double value) {
    if (value <= 0) return '০ টাকা';
    final s = value.toStringAsFixed(0);
    return '${SabaqService.toBnDigitsStr(s)} টাকা';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('যাকাত হিসাব')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: _cs.primaryContainer,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'নিসাব ও হার',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'সোনার নিসাব: ২০ দিনার — প্রায় ৮৫ গ্রাম সোনা '
                    '(সুনান আবি দাউদ ১৫৭৩)।',
                    style: TextStyle(fontSize: 17, height: 1.5),
                  ),
                  Text(
                    'রুপার নিসাব: ২০০ দিরহাম — প্রায় ৫৯৫ গ্রাম রুপা '
                    '(সহিহ আল-বুখারি ১৪৫৪, ১৪৪৭)।',
                    style: TextStyle(fontSize: 17, height: 1.5),
                  ),
                  Text(
                    'হার: ২.৫% — চল্লিশ ভাগের এক ভাগ '
                    '(সহিহ আল-বুখারি ১৪৫৪)।',
                    style: TextStyle(fontSize: 17, height: 1.5),
                  ),
                  Text(
                    'হাওল: সম্পদের উপর এক চান্দ্র বছর পূর্ণ হতে হবে '
                    '(সুনান ইবনে মাজাহ ১৭৯২)।',
                    style: TextStyle(fontSize: 17, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SectionTitle('হিসাব করুন'),
          _MoneyField(
            controller: _goldGrams,
            label: 'সোনার ওজন (গ্রাম)',
            hint: 'যেমন: ১০০',
          ),
          _MoneyField(
            controller: _goldPrice,
            label: 'আজকের সোনার দাম (প্রতি গ্রাম, টাকা)',
            hint: 'আজকের বাজার দাম লিখুন',
          ),
          _MoneyField(
            controller: _silverGrams,
            label: 'রুপার ওজন (গ্রাম)',
            hint: 'যেমন: ৬০০',
          ),
          _MoneyField(
            controller: _silverPrice,
            label: 'আজকের রুপার দাম (প্রতি গ্রাম, টাকা)',
            hint: 'আজকের বাজার দাম লিখুন',
          ),
          _MoneyField(
            controller: _cash,
            label: 'নগদ টাকা / ব্যাংক জমা (টাকা)',
            hint: 'যেমন: ৫০০০০',
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _calculate,
              child: const Text('হিসাব করুন'),
            ),
          ),
          if (_calculated) ...[
            const SizedBox(height: 16),
            Card(
              color: _tc.accentLight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_belowNisab) ...[
                      const Text(
                        'মোট সম্পদ নিসাবের নিচে',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'আপনার মোট সম্পদ: ${_money(_totalValue)}\n'
                        'নিসাব: ${_money(_nisabValue)}\n\n'
                        'নিসাবের নিচে থাকায় এই হিসাবে যাকাত আসে না। '
                        'নিশ্চিত হতে আলেমের সাথে কথা বলুন।',
                        style: const TextStyle(fontSize: 19, height: 1.5),
                      ),
                    ] else ...[
                      const Text(
                        'যাকাত (২.৫% হারে)',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'সোনা: ${_money(_goldZakat)}',
                        style: const TextStyle(fontSize: 19),
                      ),
                      Text(
                        'রুপা: ${_money(_silverZakat)}',
                        style: const TextStyle(fontSize: 19),
                      ),
                      Text(
                        'নগদ টাকা: ${_money(_cashZakat)}',
                        style: const TextStyle(fontSize: 19),
                      ),
                      const Divider(height: 20),
                      Text(
                        'মোট: ${_money(_goldZakat + _silverZakat + _cashZakat)}',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (!_nisabChecked) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'নিসাব যাচাই করা যায়নি — সোনা বা রুপার আজকের দাম '
                          'লিখলে নিসাব যাচাই হবে। নিশ্চিত হতে আলেমের সাথে কথা বলুন।',
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SectionTitle('যাকাতের ৮টি খাত (কুরআন ৯:৬০)'),
          for (var i = 0; i < kZakatCategories.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _cs.primaryContainer,
                  child: Text(
                    SabaqService.toBnDigits(i + 1),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _cs.primary,
                    ),
                  ),
                ),
                title: Text(
                  kZakatCategories[i],
                  style: const TextStyle(fontSize: 19),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Card(
            color: _tc.accentLight,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'এই হিসাব শুধু শেখার জন্য। আপনার সম্পদে যাকাত ফরজ হয়েছে কি না, '
                'কত দিতে হবে — তা একজন আলেমের সাথে যাচাই করে নিন। '
                'কোন খাতে দেবেন, কাকে দেবেন — ব্যক্তিগত পরামর্শ এই অ্যাপ দেয় না।',
                style: TextStyle(fontSize: 17, height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _MoneyField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;

  const _MoneyField({
    required this.controller,
    required this.label,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(fontSize: 19),
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
  }
}
