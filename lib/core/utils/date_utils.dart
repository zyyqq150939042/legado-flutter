import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static String formatRelativeTime(int millis) {
    if (millis <= 0) return '尚未阅读';
    final dt = DateTime.fromMillisecondsSinceEpoch(millis);
    final diff = DateTime.now().difference(dt);

    if (diff.inSeconds < 60) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    return DateFormat('yyyy-MM-dd').format(dt);
  }

  static String formatClockNow() {
    return DateFormat('HH:mm').format(DateTime.now());
  }

  static String formatDuration(int totalSeconds) {
    if (totalSeconds < 60) return '$totalSeconds秒';
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    if (hours == 0) return '$minutes分钟';
    return '$hours小时$minutes分钟';
  }
}
