import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentModel {
  final String id;
  final String userId;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialty;
  final String doctorClinic;
  final String doctorImageUrl;
  final String date;
  final String timeSlot;
  final int fee;
  final String status;
  final DateTime? createdAt;

  AppointmentModel({
    required this.id,
    required this.userId,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.doctorClinic,
    required this.doctorImageUrl,
    required this.date,
    required this.timeSlot,
    required this.fee,
    required this.status,
    this.createdAt,
  });

  factory AppointmentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final createdTimestamp = data['createdAt'] as Timestamp?;
    return AppointmentModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      doctorId: data['doctorId'] as String? ?? '',
      doctorName: data['doctorName'] as String? ?? 'Dr. Unknown',
      doctorSpecialty: data['doctorSpecialty'] as String? ?? '',
      doctorClinic: data['doctorClinic'] as String? ?? '',
      doctorImageUrl: data['doctorImageUrl'] as String? ?? '',
      date: data['date'] as String? ?? '',
      timeSlot: data['timeSlot'] as String? ?? '',
      fee: (data['fee'] as num?)?.toInt() ?? 0,
      status: data['status'] as String? ?? 'booked',
      createdAt: createdTimestamp?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'doctorSpecialty': doctorSpecialty,
      'doctorClinic': doctorClinic,
      'doctorImageUrl': doctorImageUrl,
      'date': date,
      'timeSlot': timeSlot,
      'fee': fee,
      'status': status,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
}
