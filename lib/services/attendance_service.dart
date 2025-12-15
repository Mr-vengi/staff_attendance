import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance.dart';

class AttendanceService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'attendance';

  Future<void> markAttendance(Attendance attendance) async {
    try {
      // Normalize date to start of day for consistent comparison
      final normalizedDate = DateTime(
        attendance.date.year,
        attendance.date.month,
        attendance.date.day,
      );

      // Create a composite key for date lookup (staffId_date)
      final dateKey =
          '${attendance.staffId}_${normalizedDate.year}-${normalizedDate.month.toString().padLeft(2, '0')}-${normalizedDate.day.toString().padLeft(2, '0')}';

      final attendanceMap = attendance.toMap();
      attendanceMap['date'] = normalizedDate.toIso8601String();
      attendanceMap['dateKey'] = dateKey;

      // Check if attendance already exists using dateKey
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('dateKey', isEqualTo: dateKey)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        // Update existing attendance
        await _firestore
            .collection(_collection)
            .doc(querySnapshot.docs.first.id)
            .update(attendanceMap);
      } else {
        // Add new attendance
        await _firestore.collection(_collection).add(attendanceMap);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Attendance?> getAttendanceByStaffAndDate(
      String staffId,
      DateTime date,
      ) async {
    try {
      final normalizedDate = DateTime(date.year, date.month, date.day);
      final dateKey =
          '${staffId}_${normalizedDate.year}-${normalizedDate.month.toString().padLeft(2, '0')}-${normalizedDate.day.toString().padLeft(2, '0')}';

      final querySnapshot = await _firestore
          .collection(_collection)
          .where('dateKey', isEqualTo: dateKey)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        return Attendance.fromMap(doc.data(), doc.id);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<Attendance>> getAttendanceByStaff(String staffId) {
    return _firestore
        .collection(_collection)
        .where('staffId', isEqualTo: staffId)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => Attendance.fromMap(doc.data(), doc.id))
          .toList(),
    );
  }

  Future<int> getPresentDaysCount(
      String staffId,
      DateTime startDate,
      DateTime endDate,
      ) async {
    try {
      final startOfDay = DateTime(
        startDate.year,
        startDate.month,
        startDate.day,
      );
      final endOfDay = DateTime(
        endDate.year,
        endDate.month,
        endDate.day,
      ).add(const Duration(days: 1));

      // Firestore doesn't support multiple range queries, so we fetch all and filter
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('staffId', isEqualTo: staffId)
          .where('status', isEqualTo: 'present')
          .get();

      int count = 0;
      for (var doc in querySnapshot.docs) {
        final dateStr = doc.data()['date'] as String;
        final date = DateTime.parse(dateStr);
        if (date.isAtSameMomentAs(startOfDay) ||
            (date.isAfter(startOfDay) && date.isBefore(endOfDay))) {
          count++;
        }
      }
      return count;
    } catch (e) {
      rethrow;
    }
  }
}