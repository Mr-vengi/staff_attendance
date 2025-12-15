import '../models/staff.dart';
import '../services/attendance_service.dart';

class SalaryService {
  final AttendanceService _attendanceService = AttendanceService();

  Future<double> calculateSalary(
      Staff staff,
      DateTime startDate,
      DateTime endDate,
      ) async {
    final presentDays = await _attendanceService.getPresentDaysCount(
      staff.id,
      startDate,
      endDate,
    );
    return presentDays * staff.dailySalary;
  }

  Future<Map<String, dynamic>> getSalaryDetails(
      Staff staff,
      DateTime startDate,
      DateTime endDate,
      ) async {
    final presentDays = await _attendanceService.getPresentDaysCount(
      staff.id,
      startDate,
      endDate,
    );
    final totalSalary = presentDays * staff.dailySalary;
    final totalDays = endDate.difference(startDate).inDays + 1;
    final absentDays = totalDays - presentDays;

    return {
      'presentDays': presentDays,
      'absentDays': absentDays,
      'totalDays': totalDays,
      'dailySalary': staff.dailySalary,
      'totalSalary': totalSalary,
    };
  }
}
