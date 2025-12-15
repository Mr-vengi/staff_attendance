import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/staff.dart';
import '../services/staff_service.dart';

class AddEditStaffScreen extends StatefulWidget {
  final Staff? staff;

  const AddEditStaffScreen({super.key, this.staff});

  @override
  State<AddEditStaffScreen> createState() => _AddEditStaffScreenState();
}

class _AddEditStaffScreenState extends State<AddEditStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _positionController = TextEditingController();
  final _salaryController = TextEditingController();
  final _staffService = StaffService();
  DateTime _dateOfJoining = DateTime.now();
  bool _isLoading = false;

  bool get isEditing => widget.staff != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final staff = widget.staff!;
      _nameController.text = staff.name;
      _emailController.text = staff.email;
      _phoneController.text = staff.phoneNumber;
      _positionController.text = staff.position;
      _salaryController.text = staff.dailySalary.toString();
      _dateOfJoining = staff.dateOfJoining;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _positionController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  Future<void> _saveStaff() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final staff = Staff(
          id: widget.staff?.id ?? '',
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
          position: _positionController.text.trim(),
          dailySalary: double.parse(_salaryController.text),
          dateOfJoining: _dateOfJoining,
        );

        if (isEditing) {
          await _staffService.updateStaff(staff);
        } else {
          await _staffService.addStaff(staff);
        }

        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(isEditing
                  ? 'Staff updated successfully'
                  : 'Staff added successfully'),
              backgroundColor: Colors.green.shade700,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red.shade700,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfJoining,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.deepPurple, // header background
              onPrimary: Colors.white, // header text
              onSurface: Colors.black, // body text
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _dateOfJoining) {
      setState(() => _dateOfJoining = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Staff' : 'Add Staff'),
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple.shade400, Colors.purpleAccent.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.lightBlueAccent, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTextField(_nameController, 'Name', Icons.person),
                const SizedBox(height: 16),
                _buildTextField(_emailController, 'Email', Icons.email,
                    keyboardType: TextInputType.emailAddress, validator: (value) {
                      if (value == null || value.isEmpty) return 'Please enter email';
                      if (!value.contains('@')) return 'Enter valid email';
                      return null;
                    }),
                const SizedBox(height: 16),
                _buildTextField(_phoneController, 'Phone Number', Icons.phone,
                    keyboardType: TextInputType.phone),
                const SizedBox(height: 16),
                _buildTextField(_positionController, 'Position', Icons.work),
                const SizedBox(height: 16),
                _buildTextField(
                  _salaryController,
                  'Daily Salary (₹)',
                  Icons.currency_rupee,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Enter salary';
                    if (double.tryParse(value) == null) return 'Enter valid number';
                    if (double.parse(value) <= 0) return 'Salary must be > 0';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _selectDate,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Date of Joining',
                      prefixIcon: const Icon(Icons.calendar_today),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.purple.shade50,
                    ),
                    child: Text(
                      '${_dateOfJoining.day}/${_dateOfJoining.month}/${_dateOfJoining.year}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveStaff,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: Colors.lightBlueAccent,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                      : Text(
                    isEditing ? 'Update Staff' : 'Add Staff',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller,
      String label,
      IconData icon, {
        TextInputType? keyboardType,
        List<TextInputFormatter>? inputFormatters,
        String? Function(String?)? validator,
      }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator ??
              (value) {
            if (value == null || value.isEmpty) return 'Please enter $label';
            return null;
          },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.purple.shade50.withOpacity(0.5),
      ),
    );
  }
}
