import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/medical_record_model.dart';
import '../services/cloudinary_upload_service.dart';

class RecordsRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CloudinaryUploadService _cloudinaryUploadService =
      CloudinaryUploadService();

  Future<MedicalRecordModel> uploadRecord({
    required String filePath,
    required String title,
    required String category,
    String? doctorName,
    String? recordDate,
    double? amount,
    String? notes,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    final recordId = _firestore
        .collection('users/${user.uid}/records')
        .doc()
        .id;

    // Upload the image to Cloudinary.
    final fileUrl = await _cloudinaryUploadService.uploadImage(filePath);

    // Create the medical record using the Cloudinary image URL.
    final record = MedicalRecordModel(
      id: recordId,
      title: title,
      category: category,
      fileUrl: fileUrl,
      createdAt: DateTime.now(),
      doctorName: doctorName,
      recordDate: recordDate,
      amount: amount,
      notes: notes,
    );

    // Save the medical record information to Firestore.
    await _firestore
        .collection('users/${user.uid}/records')
        .doc(recordId)
        .set(record.toMap());

    return record;
  }

  Future<List<MedicalRecordModel>> getRecords() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    final snapshot = await _firestore
        .collection('users/${user.uid}/records')
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => MedicalRecordModel.fromMap(doc.data()))
        .toList();
  }

  Future<void> deleteRecord(String recordId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    // Delete the record information from Firestore.
    await _firestore
        .collection('users/${user.uid}/records')
        .doc(recordId)
        .delete();
  }
}
