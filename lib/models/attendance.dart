enum AttendanceStatus {
  present,
  absent,
}

class Attendance {
  final String id;
  final String staffId;
  final DateTime date;
  final AttendanceStatus status;

  Attendance({
    required this.id,
    required this.staffId,
    required this.date,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'staffId': staffId,
      'date': date.toIso8601String(),
      'status': status == AttendanceStatus.present ? 'present' : 'absent',
    };
  }

  factory Attendance.fromMap(Map<String, dynamic> map, String id) {
    return Attendance(
      id: id,
      staffId: map['staffId'] ?? '',
      date: DateTime.parse(map['date']),
      status: map['status'] == 'present'
          ? AttendanceStatus.present
          : AttendanceStatus.absent,
    );
  }
}