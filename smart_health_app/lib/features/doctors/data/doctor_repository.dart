import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_health_app/core/constants/firestore_paths.dart';
import 'doctor_model.dart';
import 'appointment_model.dart';

class DoctorRepository {
  final FirebaseFirestore _firestore;

  DoctorRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<DoctorModel>> getDoctors() {
    return _firestore.collection(FirestorePaths.doctors).snapshots().asyncMap((snapshot) async {
      if (snapshot.docs.isEmpty) {
        await _seedDemoDoctors();
        return DoctorModel.demoDoctors;
      }
      return snapshot.docs.map((doc) => DoctorModel.fromFirestore(doc)).toList();
    });
  }

  Future<void> _seedDemoDoctors() async {
    try {
      final batch = _firestore.batch();
      for (final doc in DoctorModel.demoDoctors) {
        final ref = _firestore.collection(FirestorePaths.doctors).doc(doc.id);
        batch.set(ref, doc.toMap());
      }
      await batch.commit();
    } catch (_) {}
  }

  Future<String> createAppointment(AppointmentModel appointment) async {
    final docRef = await _firestore
        .collection(FirestorePaths.appointments)
        .add(appointment.toMap());

    try {
      final slotId = '${appointment.doctorId}_${appointment.date}_${appointment.timeSlot}';
      await _firestore.collection(FirestorePaths.slots).doc(slotId).set({
        'doctorId': appointment.doctorId,
        'date': appointment.date,
        'timeSlot': appointment.timeSlot,
        'isBooked': true,
        'bookedByUserId': appointment.userId,
        'appointmentId': docRef.id,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}

    return docRef.id;
  }

  Stream<List<AppointmentModel>> getUserAppointments(String userId) {
    return _firestore
        .collection(FirestorePaths.appointments)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map((doc) => AppointmentModel.fromFirestore(doc)).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now()));
      return list;
    });
  }

  Future<void> cancelAppointment(String appointmentId) async {
    await _firestore
        .collection(FirestorePaths.appointments)
        .doc(appointmentId)
        .update({'status': 'cancelled'});
  }
}
