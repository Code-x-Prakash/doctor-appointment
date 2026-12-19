import 'package:intl/intl.dart';
import '../models/doctor.dart';

int minutesOf(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

String hhmmOf(int minutes) {
  final h = (minutes ~/ 60).toString().padLeft(2, '0');
  final m = (minutes % 60).toString().padLeft(2, '0');
  return '$h:$m';
}

String dateKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

DateTime combineDateTime(DateTime date, String hhmm) {
  final m = minutesOf(hhmm);
  return DateTime(date.year, date.month, date.day, m ~/ 60, m % 60);
}

String display12(String hhmm) {
  return DateFormat('hh:mm a').format(combineDateTime(DateTime(2000, 1, 1), hhmm));
}

String displayDate(DateTime d) => DateFormat('EEE, dd MMM yyyy').format(d);

String displayDateTime(DateTime d) => DateFormat('dd MMM yyyy, hh:mm a').format(d);

const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

List<String> generateSlots(DaySchedule day, int slotMinutes) {
  if (!day.enabled || slotMinutes <= 0) return [];
  final startM = minutesOf(day.start);
  final endM = minutesOf(day.end);
  final out = <String>[];
  for (var m = startM; m + slotMinutes <= endM; m += slotMinutes) {
    out.add(hhmmOf(m));
  }
  return out;
}
