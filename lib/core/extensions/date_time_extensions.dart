import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

extension NoticeDateTimeExtensions on DateTime {
  String toRelativeLabel(BuildContext context) {
    final difference = DateTime.now().difference(toLocal());

    if (difference.isNegative || difference.inMinutes < 1) {
      return context.tr('time.justNow');
    }
    if (difference.inMinutes < 60) {
      return context.tr(
        'time.minutesAgo',
        namedArgs: {'count': '${difference.inMinutes}'},
      );
    }
    if (difference.inHours < 24) {
      return context.tr(
        'time.hoursAgo',
        namedArgs: {'count': '${difference.inHours}'},
      );
    }
    if (difference.inDays < 7) {
      return context.tr(
        'time.daysAgo',
        namedArgs: {'count': '${difference.inDays}'},
      );
    }

    final localeCode = Localizations.localeOf(context).languageCode;
    return DateFormat.yMMMd(localeCode).format(toLocal());
  }
}
