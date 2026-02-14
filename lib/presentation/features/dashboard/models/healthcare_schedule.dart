class HealthcareProScheduleModel {
  final int id;
  final int healthcareProfessionalProfileId;
  final int? clinicsId;
  final List<int> daysOfWeek;
  final String startTime;
  final String endTime;
  final String? consultationMode; // ✅ Changed from int? to String?
  final int? slotDuration;
  final DateTime createdOn;
  final bool isActive;

  HealthcareProScheduleModel({
    required this.id,
    required this.healthcareProfessionalProfileId,
    this.clinicsId,
    required this.daysOfWeek,
    required this.startTime,
    required this.endTime,
    this.consultationMode,
    this.slotDuration,
    required this.createdOn,
    required this.isActive,
  });

  // ✅ copyWith method
  HealthcareProScheduleModel copyWith({
    int? id,
    int? healthcareProfessionalProfileId,
    int? clinicsId,
    List<int>? daysOfWeek,
    String? startTime,
    String? endTime,
    String? consultationMode, // ✅ Changed from int? to String?
    int? slotDuration,
    DateTime? createdOn,
    bool? isActive,
  }) {
    return HealthcareProScheduleModel(
      id: id ?? this.id,
      healthcareProfessionalProfileId: healthcareProfessionalProfileId ??
          this.healthcareProfessionalProfileId,
      clinicsId: clinicsId ?? this.clinicsId,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      consultationMode: consultationMode ?? this.consultationMode,
      slotDuration: slotDuration ?? this.slotDuration,
      createdOn: createdOn ?? this.createdOn,
      isActive: isActive ?? this.isActive,
    );
  }

  // ─── fromJson ────────────────────────────────────────────────────────────────

  factory HealthcareProScheduleModel.fromJson(Map<String, dynamic> json) {
    return HealthcareProScheduleModel(
      id: _parseInt(json['id']) ?? 0,
      healthcareProfessionalProfileId:
          _parseInt(json['healthcareProfessionalProfileId']) ?? 0,
      clinicsId: _parseInt(json['clinicsId']),
      daysOfWeek: _parseDaysOfWeek(json['dayOfWeek']),
      startTime: json['startTime'] as String? ?? '',
      endTime: json['endTime'] as String? ?? '',
      consultationMode:
          json['consultationMode'] as String?, // ✅ Parse as String
      slotDuration: _parseInt(json['slotDuration']),
      createdOn: json['createdOn'] != null
          ? DateTime.parse(json['createdOn'])
          : DateTime.now(),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  /// Safely parses int from int, double, or String — never throws.
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  // ─── toJson ──────────────────────────────────────────────────────────────────

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'healthcareProfessionalProfileId': healthcareProfessionalProfileId,
      'clinicsId': clinicsId,
      'dayOfWeek': _formatDayOfWeekForApi(),
      'startTime': startTime,
      'endTime': endTime,
      'consultationMode': consultationMode, // ✅ Send as String
      'slotDuration': slotDuration,
      'createdOn': createdOn.toIso8601String(),
      'isActive': isActive,
    };
  }

  // ✅ Helper method to format days for API
  String _formatDayOfWeekForApi() {
    if (daysOfWeek.isEmpty) return '';

    const dayNames = [
      'Sunday', // 0
      'Monday', // 1
      'Tuesday', // 2
      'Wednesday', // 3
      'Thursday', // 4
      'Friday', // 5
      'Saturday', // 6
    ];

    final names = daysOfWeek.map((dayNum) {
      final index = dayNum % 7;
      return dayNames[index];
    }).toList();

    return names.join(', ');
  }

  // ─── Parser ──────────────────────────────────────────────────────────────────

  static List<int> _parseDaysOfWeek(dynamic value) {
    if (value == null) return [0];

    if (value is int) return [value];

    if (value is List) {
      return value
          .map((e) => _parseSingleDay(e.toString().trim()))
          .where((d) => d != null)
          .cast<int>()
          .toList();
    }

    if (value is String) {
      final trimmed = value.trim();

      final asInt = int.tryParse(trimmed);
      if (asInt != null) return [asInt];

      final cleaned = trimmed.replaceAll('[', '').replaceAll(']', '').trim();

      final parts = cleaned
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final result = parts
          .map(_parseSingleDay)
          .where((d) => d != null)
          .cast<int>()
          .toList();

      return result.isNotEmpty ? result : [0];
    }

    return [0];
  }

  static int? _parseSingleDay(String value) {
    final asInt = int.tryParse(value);
    if (asInt != null) return asInt;

    const dayMap = {
      'monday': 1,
      'tuesday': 2,
      'wednesday': 3,
      'thursday': 4,
      'friday': 5,
      'saturday': 6,
      'sunday': 0,
    };

    return dayMap[value.toLowerCase()];
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────

  int get dayOfWeek => daysOfWeek.isNotEmpty ? daysOfWeek.first : 0;

  bool appliesToDay(int weekday) => daysOfWeek.contains(weekday);

  String get dayName {
    const days = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ];
    return daysOfWeek.map((d) => days[d % 7]).join(', ');
  }

  String formatTime(String time) {
    try {
      final parts = time.split(':');
      if (parts.length < 2) return time;

      int hour = int.parse(parts[0]);
      final int minute = int.parse(parts[1]);

      final period = hour >= 12 ? 'PM' : 'AM';
      hour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

      return '$hour:${minute.toString().padLeft(2, '0')} $period';
    } catch (_) {
      return time;
    }
  }

  String get formattedTimeRange =>
      '${formatTime(startTime)} – ${formatTime(endTime)}';

  // ✅ ADD: Helper method to get consultation mode as int for UI display
  int? get consultationModeInt {
    if (consultationMode == null) return null;
    switch (consultationMode!.toLowerCase()) {
      case 'in clinic':
      case 'inclinic':
        return 1;
      case 'video consultation':
      case 'online':
        return 2;
      case 'home visit':
      case 'homevisit':
        return 3;
      default:
        return null;
    }
  }
}
