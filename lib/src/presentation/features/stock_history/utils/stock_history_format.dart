import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../core/extensions/app_localization.dart';

/// Date, time and quantity text shared by every stock history screen.
extension StockHistoryFormat on BuildContext {
  /// `Wed, 2 Dec 2026`.
  String stockDate(DateTime date) =>
      DateFormat('EEE, d MMM yyyy', languageCode).format(date);

  /// `2 Dec`.
  String stockShortDate(DateTime date) =>
      DateFormat('d MMM', languageCode).format(date);

  /// `10:05 PM`.
  String stockTime(DateTime time) =>
      DateFormat('h:mm a', languageCode).format(time);

  /// `15 Aug 2026`, for the range fields.
  String stockFieldDate(DateTime date) =>
      DateFormat('dd MMM yyyy', languageCode).format(date);

  String stockQty(int qty) => numbers.integer(qty);
}
