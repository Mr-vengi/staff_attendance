class Staff {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final String position;
  final double dailySalary;
  final DateTime dateOfJoining;

  Staff({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.position,
    required this.dailySalary,
    required this.dateOfJoining,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'position': position,
      'dailySalary': dailySalary,
      'dateOfJoining': dateOfJoining.toIso8601String(),
    };
  }

  factory Staff.fromMap(Map<String, dynamic> map, String id) {
    return Staff(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      position: map['position'] ?? '',
      dailySalary: (map['dailySalary'] ?? 0.0).toDouble(),
      dateOfJoining: DateTime.parse(map['dateOfJoining']),
    );
  }
}
