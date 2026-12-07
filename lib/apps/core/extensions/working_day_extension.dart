import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../data/models/doctor/working_days.dart';

extension WorkingDayLocalizationX on WorkingDay {
  String localizedName(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return DateFormat('EEEE', locale).format(DateTime(2024, 1, weekday));
  }
}
