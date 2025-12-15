import 'package:flutter/material.dart';
import '../models/staff.dart';
import '../models/attendance.dart';
import '../services/staff_service.dart';
import '../services/attendance_service.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  final _staffService = StaffService();
  final _attendanceService = AttendanceService();
  DateTime _selectedDate = DateTime.now();
  List<Staff> _staffList = [];
  Map<String, AttendanceStatus?> _attendanceMap = {};

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _loadStaffAndAttendance();

    // Animation controller for list animations
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadStaffAndAttendance() async {
    _staffService.getStaffList().listen((staffList) {
      setState(() {
        _staffList = staffList;
        _attendanceMap = {};
      });
      _loadAttendanceForDate(_selectedDate);
    });
  }

  Future<void> _loadAttendanceForDate(DateTime date) async {
    final tempMap = <String, AttendanceStatus?>{};
    for (var staff in _staffList) {
      final attendance =
      await _attendanceService.getAttendanceByStaffAndDate(staff.id, date);
      tempMap[staff.id] = attendance?.status;
    }
    setState(() => _attendanceMap = tempMap);
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      await _loadAttendanceForDate(picked);
    }
  }

  Future<void> _markAttendance(Staff staff, AttendanceStatus status) async {
    try {
      final attendance = Attendance(
        id: '',
        staffId: staff.id,
        date: _selectedDate,
        status: status,
      );
      await _attendanceService.markAttendance(attendance);
      setState(() => _attendanceMap[staff.id] = status);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${staff.name} marked as ${status == AttendanceStatus.present ? "Present" : "Absent"}',
            ),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Tracking'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            elevation: 4,
            shadowColor: Colors.deepPurple.withOpacity(0.5),
            child: ListTile(
              leading: const Icon(Icons.calendar_today, color: Colors.deepPurple),
              title: const Text('Selected Date'),
              subtitle: Text(
                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit, color: Colors.deepPurple),
                onPressed: _selectDate,
              ),
            ),
          ),
          Expanded(
            child: _staffList.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline,
                      size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No staff members found',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _staffList.length,
              itemBuilder: (context, index) {
                final staff = _staffList[index];
                final status = _attendanceMap[staff.id];

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: status == AttendanceStatus.present
                        ? Colors.green.withOpacity(0.1)
                        : status == AttendanceStatus.absent
                        ? Colors.red.withOpacity(0.1)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(2, 2),
                      )
                    ],
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepPurple,
                      child: Text(
                        staff.name[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(staff.name),
                    subtitle: Text(staff.position),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildAnimatedStatusButton(
                            staff,
                            AttendanceStatus.present,
                            status == AttendanceStatus.present,
                            Colors.green),
                        const SizedBox(width: 8),
                        _buildAnimatedStatusButton(
                            staff,
                            AttendanceStatus.absent,
                            status == AttendanceStatus.absent,
                            Colors.red),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedStatusButton(
      Staff staff, AttendanceStatus status, bool isSelected, Color color) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: isSelected
            ? [
          BoxShadow(
            color: color.withOpacity(0.6),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ]
            : [],
      ),
      child: ElevatedButton(
        onPressed: () => _markAttendance(staff, status),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? color : Colors.grey[400],
          foregroundColor: Colors.white,
          minimumSize: const Size(80, 40),
          elevation: isSelected ? 6 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          status == AttendanceStatus.present ? 'Present' : 'Absent',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
