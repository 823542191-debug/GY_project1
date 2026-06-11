import 'package:usage_stats/usage_stats.dart';

class UsageMonitorService {
  Future<bool> isActiveForLastThirtyMinutes() async {
    final granted = await UsageStats.checkUsagePermission() ?? false;
    if (!granted) {
      return false;
    }

    final end = DateTime.now();
    final start = end.subtract(const Duration(minutes: 30));
    final stats = await UsageStats.queryUsageStats(start, end);
    final activeMs = stats.fold<int>(0, (sum, item) {
      return sum + (int.tryParse(item.totalTimeInForeground ?? '0') ?? 0);
    });

    return activeMs >= const Duration(minutes: 25).inMilliseconds;
  }

  Future<void> openUsagePermissionSettings() {
    return UsageStats.grantUsagePermission();
  }
}
