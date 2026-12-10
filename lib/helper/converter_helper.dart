import 'package:material_ui/material_ui.dart';

extension TimeOfDayConverter on TimeOfDay {
  String to24hours() {
    final hour = this.hour.toString().padLeft(2, "0");
    final min = minute.toString().padLeft(2, "0");
    return "$hour:$min";
  }
}

List<TimeOfDay>? convertTimeRangeToTimeOfDay(String timeRange) {
  List<String> parts = timeRange.split('-');
  if (parts.length == 2) {
    TimeOfDay startTime = parseTimeOfDay(parts[0]);
    TimeOfDay endTime = parseTimeOfDay(parts[1]);

    return [startTime, endTime];
  } else {
    return null;
  }
}

TimeOfDay parseTimeOfDay(String timeString) {
  List<String> timeParts = timeString.split(':');
  int hour = int.parse(timeParts[0]);
  int minute = int.parse(timeParts[1]);
  return TimeOfDay(hour: hour, minute: minute);
}
