import 'package:cloud_firestore/cloud_firestore.dart';

class DaySchedule {
  final bool enabled;
  final String start;
  final String end;

  const DaySchedule({required this.enabled, required this.start, required this.end});

  DaySchedule copyWith({bool? enabled, String? start, String? end}) {
    return DaySchedule(
      enabled: enabled ?? this.enabled,
      start: start ?? this.start,
      end: end ?? this.end,
    );
  }

  Map<String, dynamic> toMap() => {'enabled': enabled, 'start': start, 'end': end};

  factory DaySchedule.fromMap(Map<String, dynamic> m) {
    return DaySchedule(
      enabled: (m['enabled'] ?? false) as bool,
      start: (m['start'] ?? '09:00') as String,
      end: (m['end'] ?? '17:00') as String,
    );
  }
}

class Doctor {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String specialty;
  final String qualification;
  final int experience;
  final double fee;
  final String bio;
  final String photo;
  final bool isActive;
  final bool acceptingAppointments;
  final int slotMinutes;
  final Map<String, DaySchedule> schedule;
  final DateTime createdAt;

  const Doctor({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.specialty,
    required this.qualification,
    required this.experience,
    required this.fee,
    required this.bio,
    required this.photo,
    required this.isActive,
    required this.acceptingAppointments,
    required this.slotMinutes,
    required this.schedule,
    required this.createdAt,
  });

  static Map<String, DaySchedule> defaultSchedule() {
    return {
      for (var d = 1; d <= 7; d++)
        '$d': DaySchedule(enabled: d <= 5, start: '09:00', end: '17:00'),
    };
  }

  static Map<String, dynamic> scheduleToMap(Map<String, DaySchedule> schedule) {
    return {for (final e in schedule.entries) e.key: e.value.toMap()};
  }

  factory Doctor.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? <String, dynamic>{};
    final schedule = defaultSchedule();
    final raw = (m['schedule'] as Map?) ?? const {};
    raw.forEach((k, v) {
      schedule[k.toString()] = DaySchedule.fromMap(Map<String, dynamic>.from(v as Map));
    });
    return Doctor(
      id: d.id,
      name: (m['name'] ?? '') as String,
      email: (m['email'] ?? '') as String,
      phone: (m['phone'] ?? '') as String,
      specialty: (m['specialty'] ?? '') as String,
      qualification: (m['qualification'] ?? '') as String,
      experience: (m['experience'] as num?)?.toInt() ?? 0,
      fee: (m['fee'] as num?)?.toDouble() ?? 0,
      bio: (m['bio'] ?? '') as String,
      photo: (m['photo'] ?? '') as String,
      isActive: (m['isActive'] ?? true) as bool,
      acceptingAppointments: (m['acceptingAppointments'] ?? true) as bool,
      slotMinutes: (m['slotMinutes'] as num?)?.toInt() ?? 30,
      schedule: schedule,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
