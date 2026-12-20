import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/learner_progress.dart';

class StorageService {
  static const _key = 'isla_kwento_progress';

  Future<LearnerProgress> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return LearnerProgress();
    try {
      return LearnerProgress.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return LearnerProgress();
    }
  }

  Future<void> saveProgress(LearnerProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(progress.toJson()));
  }

  Future<void> clearProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
