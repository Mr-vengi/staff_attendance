import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/staff.dart';

class StaffService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'staff';

  Future<String> addStaff(Staff staff) async {
    try {
      final docRef = await _firestore
          .collection(_collection)
          .add(staff.toMap());
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateStaff(Staff staff) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(staff.id)
          .update(staff.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteStaff(String staffId) async {
    try {
      await _firestore.collection(_collection).doc(staffId).delete();
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<Staff>> getStaffList() {
    return _firestore
        .collection(_collection)
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => Staff.fromMap(doc.data(), doc.id))
          .toList(),
    );
  }

  Future<Staff?> getStaffById(String staffId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(staffId).get();
      if (doc.exists) {
        return Staff.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }
}