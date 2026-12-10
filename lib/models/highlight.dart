import 'package:material_ui/material_ui.dart';

/// One highlighted ayah with an optional short note.
/// Stored in SharedPreferences as JSON: {"s":2,"a":255,"c":"yellow","n":"..."}.
class AyahHighlight {
  final int surah;
  final int ayah;

  /// Colour id: 'yellow' | 'green' | 'pink' | 'blue'.
  final String color;

  /// The user's own short note (may be empty).
  final String note;

  const AyahHighlight({
    required this.surah,
    required this.ayah,
    required this.color,
    this.note = '',
  });

  Map<String, dynamic> toJson() =>
      {'s': surah, 'a': ayah, 'c': color, 'n': note};

  factory AyahHighlight.fromJson(Map<String, dynamic> j) => AyahHighlight(
        surah: (j['s'] as num).toInt(),
        ayah: (j['a'] as num).toInt(),
        color: j['c'] as String,
        note: j['n'] as String? ?? '',
      );
}

/// Highlight colours (id -> fill colour, shown lightly on the ayah card).
const Map<String, Color> kHighlightColors = {
  'yellow': Color(0xFFFFF176),
  'green': Color(0xFFA5D6A7),
  'pink': Color(0xFFF48FB1),
  'blue': Color(0xFF90CAF9),
};

const Map<String, String> kHighlightColorNames = {
  'yellow': 'হলুদ',
  'green': 'সবুজ',
  'pink': 'গোলাপি',
  'blue': 'নীল',
};
