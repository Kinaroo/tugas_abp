import 'package:intl/intl.dart';

String formatTime(DateTime dt) => DateFormat.Hm().format(dt);
String formatDate(DateTime dt) => DateFormat.yMMMd().format(dt);
String formatDateTime(DateTime dt) => DateFormat.yMMMd().add_Hm().format(dt);
String formatDayLabel(DateTime dt) => DateFormat('EEEE, d MMM').format(dt);

DateTime startOfDay(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
DateTime endOfDay(DateTime dt) =>
    DateTime(dt.year, dt.month, dt.day, 23, 59, 59, 999);
