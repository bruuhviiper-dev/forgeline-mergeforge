import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RateService {
  static const _keyCount  = 'positive_actions';
  static const _keyAsked  = 'review_asked';
  static const _threshold = 3;

  static Future<void> registerPositiveAction() async {
    final p = await SharedPreferences.getInstance();
    if (p.getBool(_keyAsked) == true) return;
    final count = (p.getInt(_keyCount) ?? 0) + 1;
    await p.setInt(_keyCount, count);
    if (count >= _threshold) {
      await _requestReview(p);
    }
  }

  static Future<void> _requestReview(SharedPreferences p) async {
    try {
      final review = InAppReview.instance;
      if (await review.isAvailable()) {
        await review.requestReview();
        await p.setBool(_keyAsked, true);
      }
    } catch (_) {}
  }
}
