import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final _dateFormat = DateFormat('yyyy/MM/dd');

  static String formatDate(DateTime date) => _dateFormat.format(date);

  static String formatCycleDays(int days) {
    if (days == 1) return '1日ごと';
    if (days == 3) return '3日ごと';
    if (days == 7) return '1週間ごと';
    if (days == 14) return '2週間ごと';
    if (days == 30) return '1ヶ月ごと';
    if (days == 60) return '2ヶ月ごと';
    if (days == 90) return '3ヶ月ごと';
    if (days == 180) return '6ヶ月ごと';
    if (days == 365) return '1年ごと';
    if (days == 730) return '2年ごと';
    return '$days日ごと';
  }

  static String cycleDaysLabel(int days) {
    if (days == 3) return '3日';
    if (days == 7) return '1週間';
    if (days == 14) return '2週間';
    if (days == 30) return '1ヶ月';
    if (days == 90) return '3ヶ月';
    if (days == 180) return '6ヶ月';
    if (days == 365) return '1年';
    if (days == 730) return '2年';
    return '$days日';
  }

  static String overdueLabel(int daysOverdue) {
    if (daysOverdue > 0) return '$daysOverdue日経過';
    if (daysOverdue == 0) return '今日';
    return 'あと${-daysOverdue}日';
  }
}
