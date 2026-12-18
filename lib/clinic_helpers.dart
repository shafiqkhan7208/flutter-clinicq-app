import 'package:cloud_firestore/cloud_firestore.dart';

// Chhote shared kaam jo kai screens use karti hain.

String clinicQDateKey([DateTime? date]) {
  final d = date ?? DateTime.now();
  final month = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$month-$day';
}

/// Doctor ki asal (effective) halat is waqt.
/// available = mareez dekh raha hai, break = waqfa, leave = chutti,
/// off = duty par nahi / timetable ke waqt se bahar.
enum DoctorDuty { available, brk, leave, off }

const List<String> clinicQDayKeys = <String>[
  'mon',
  'tue',
  'wed',
  'thu',
  'fri',
  'sat',
  'sun',
];

String clinicQDayKey(DateTime date) => clinicQDayKeys[date.weekday - 1];

/// Naye doctor ke liye default timetable: Peer se Hafta, subah 9 se dopahar 2.
/// Itwaar band.
Map<String, dynamic> clinicQDefaultSchedule() {
  final schedule = <String, dynamic>{};
  for (final day in clinicQDayKeys) {
    schedule[day] = <String, dynamic>{
      'enabled': day != 'sun',
      'start': '09:00',
      'end': '14:00',
    };
  }
  return schedule;
}

/// '09:00' ko minutes mein badalta hai. Ghalat value par null.
int? clinicQTimeToMinutes(Object? value) {
  if (value is! String) return null;
  final parts = value.split(':');
  if (parts.length != 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return null;
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return hour * 60 + minute;
}

/// '09:00' ko '9:00 AM' banata hai.
String clinicQFormatTime(Object? value) {
  final minutes = clinicQTimeToMinutes(value);
  if (minutes == null) return '';
  return clinicQFormatMinutes(minutes);
}

String clinicQFormatMinutes(int minutes) {
  var hour = minutes ~/ 60;
  final minute = minutes % 60;
  final suffix = hour >= 12 ? 'PM' : 'AM';
  hour = hour % 12;
  if (hour == 0) hour = 12;
  return '$hour:${minute.toString().padLeft(2, '0')} $suffix';
}

String clinicQFormatDateTime(DateTime date) {
  return clinicQFormatMinutes(date.hour * 60 + date.minute);
}

/// Ek din ka schedule hissa, ya null agar schedule set hi nahi hai.
Map<String, dynamic>? clinicQDaySchedule(
  Map<String, dynamic> doctor,
  DateTime date,
) {
  final schedule = doctor['schedule'];
  if (schedule is! Map) return null;
  final day = schedule[clinicQDayKey(date)];
  if (day is Map) {
    return day.map((key, value) => MapEntry(key.toString(), value));
  }
  return null;
}

/// Doctor ka schedule hai ya nahi. Purane doctors ke paas schedule nahi
/// hota, un par waqt ki koi pabandi nahi lagti.
bool clinicQHasSchedule(Map<String, dynamic> doctor) {
  final schedule = doctor['schedule'];
  return schedule is Map && schedule.isNotEmpty;
}

/// Aaj ka timing text, masalan '9:00 AM – 2:00 PM'.
/// Schedule na ho ya aaj band ho to khaali string.
String clinicQTodayTiming(Map<String, dynamic> doctor, [DateTime? now]) {
  final day = clinicQDaySchedule(doctor, now ?? DateTime.now());
  if (day == null || day['enabled'] != true) return '';
  final start = clinicQFormatTime(day['start']);
  final end = clinicQFormatTime(day['end']);
  if (start.isEmpty || end.isEmpty) return '';
  return '$start – $end';
}

/// Doctor ki asal halat is waqt, saare rules mila kar:
/// 1. leaveUntil aaj ya aagay ki tareekh hai to chutti.
/// 2. breakUntil abhi aana hai to break.
/// 3. dutyStatus 'off' hai, ya purana isAvailable false hai, to off.
/// 4. Schedule hai aur aaj band din hai ya waqt se bahar hai to off.
/// 5. Warna available.
DoctorDuty clinicQEffectiveDuty(
  Map<String, dynamic> doctor, [
  DateTime? now,
]) {
  final current = now ?? DateTime.now();
  final manual = (doctor['dutyStatus'] ?? '').toString();

  final leaveUntil = (doctor['leaveUntil'] ?? '').toString();
  if (leaveUntil.isNotEmpty &&
      leaveUntil.compareTo(clinicQDateKey(current)) >= 0) {
    return DoctorDuty.leave;
  }
  if (manual == 'leave' && leaveUntil.isEmpty) return DoctorDuty.leave;

  final breakUntil = doctor['breakUntil'];
  if (breakUntil is Timestamp && breakUntil.toDate().isAfter(current)) {
    return DoctorDuty.brk;
  }
  if (manual == 'break' && breakUntil == null) return DoctorDuty.brk;

  if (manual == 'off') return DoctorDuty.off;
  if (manual.isEmpty && doctor['isAvailable'] == false) {
    return DoctorDuty.off;
  }

  if (clinicQHasSchedule(doctor)) {
    final day = clinicQDaySchedule(doctor, current);
    if (day == null || day['enabled'] != true) return DoctorDuty.off;
    final start = clinicQTimeToMinutes(day['start']);
    final end = clinicQTimeToMinutes(day['end']);
    if (start != null && end != null) {
      final nowMinutes = current.hour * 60 + current.minute;
      if (nowMinutes < start || nowMinutes >= end) return DoctorDuty.off;
    }
  }

  return DoctorDuty.available;
}

bool clinicQDoctorAvailable(Map<String, dynamic> doctor, [DateTime? now]) {
  return clinicQEffectiveDuty(doctor, now) == DoctorDuty.available;
}

/// Break se wapas aane ka waqt, agar break chal raha hai.
DateTime? clinicQBreakReturn(Map<String, dynamic> doctor) {
  final breakUntil = doctor['breakUntil'];
  if (breakUntil is Timestamp) return breakUntil.toDate();
  return null;
}

/// Chutti ke baad wapas aane ki tareekh (leaveUntil ke agle din).
/// leaveUntil chutti ka aakhri din hai.
String clinicQLeaveReturnKey(Map<String, dynamic> doctor) {
  final leaveUntil = (doctor['leaveUntil'] ?? '').toString();
  final parsed = DateTime.tryParse(leaveUntil);
  if (parsed == null) return '';
  return clinicQDateKey(parsed.add(const Duration(days: 1)));
}
