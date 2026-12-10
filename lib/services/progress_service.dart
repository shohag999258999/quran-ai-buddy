import 'storage_service.dart';

/// The learning level path: হরফ → শব্দ → ছোট সূরা → জুজ → পুরো কুরআন.
///
/// Levels come from real progress only (qaida lessons + khatma days),
/// never from guesses. The level is shown on the home dashboard with
/// a progress bar to the next level.
class LevelInfo {
  /// 0..4 (হরফ=0, শব্দ=1, ছোট সূরা=2, জুজ=3, পুরো কুরআন=4).
  final int index;
  final String name;

  /// 0.0..1.0 — progress toward the next level (1.0 at the top level).
  final double progress;

  /// Name of the next level, or null at the top.
  final String? nextName;

  const LevelInfo({
    required this.index,
    required this.name,
    required this.progress,
    this.nextName,
  });
}

class ProgressService {
  static const List<String> levelNames = [
    'হরফ',
    'শব্দ',
    'ছোট সূরা',
    'জুজ',
    'পুরো কুরআন',
  ];

  static LevelInfo currentLevel() {
    final qaidaDone = StorageService.qaidaDoneLessons().length;
    final khatmaDays = StorageService.khatmaDoneDays().length;

    if (khatmaDays >= 30) {
      return const LevelInfo(
        index: 4,
        name: 'পুরো কুরআন',
        progress: 1.0,
      );
    }
    if (khatmaDays >= 7) {
      return LevelInfo(
        index: 3,
        name: 'জুজ',
        progress: khatmaDays / 30,
        nextName: 'পুরো কুরআন',
      );
    }
    if (qaidaDone >= 8) {
      return LevelInfo(
        index: 2,
        name: 'ছোট সূরা',
        progress: khatmaDays / 7,
        nextName: 'জুজ',
      );
    }
    if (qaidaDone >= 3) {
      return LevelInfo(
        index: 1,
        name: 'শব্দ',
        progress: qaidaDone / 8,
        nextName: 'ছোট সূরা',
      );
    }
    return LevelInfo(
      index: 0,
      name: 'হরফ',
      progress: qaidaDone / 3,
      nextName: 'শব্দ',
    );
  }
}
