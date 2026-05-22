import 'package:intl/intl.dart';

class DateTimeHelper {
  convertTimeToLocal(DateTime utcDateTime) {
    // Convert the DateTime to the local time zone
    DateTime localDateTime = utcToLocal(utcDateTime);

    // Format the local DateTime
    String formattedTime = formatLocalDateTime(localDateTime);

    return formattedTime;
  }

  DateTime utcToLocal(DateTime utcDateTime) {
    // Create a TZDateTime object using the UTC DateTime and the local time zone
    final local = utcDateTime.toLocal();
    return DateTime(local.year, local.month, local.day, local.hour,
        local.minute, local.second, local.millisecond, local.microsecond);
  }

  String formatLocalDateTime(DateTime localDateTime) {
    // Format the DateTime using the desired pattern
    final formatter = DateFormat('MM-dd-yyyy, hh:mm a');
    return formatter.format(localDateTime);
  }

  differenceLessThanTwoMinutes(DateTime utcDateTime1) {
    // Create two DateTime objects

    // Convert UTC DateTime to local DateTime
    // DateTime localDateTime1 = utcToLocal(utcDateTime1);
    DateTime localDateTime2 = DateTime.now();

    // Find the difference between the two DateTime objects
    Duration difference = localDateTime2.difference(utcDateTime1.toLocal());

    // Check if the difference is less than two minutes
    if (difference.inMinutes < 2) {
      return true;
    } else {
      return false;
    }
  }
}
