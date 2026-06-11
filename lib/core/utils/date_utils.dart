import 'package:intl/intl.dart';

class AppDateUtils {
  static DateTime startOfDay(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static DateTime endOfDay(DateTime value) {
    return DateTime(value.year, value.month, value.day, 23, 59, 59, 999);
  }

  static String monthDay(DateTime value) {
    return DateFormat('M月d日', 'zh_CN').format(value);
  }

  static String shortDate(DateTime value) {
    return DateFormat('yyyy-MM-dd', 'zh_CN').format(value);
  }

  static String time(DateTime value) {
    return DateFormat('HH:mm', 'zh_CN').format(value);
  }
}
