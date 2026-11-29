class MedicalRecordModel {
  final String id;
  final String title;
  final String category;
  final String fileUrl;
  final DateTime createdAt;
  final String? doctorName;
  final String? recordDate;
  final double? amount;
  final String? notes;

  const MedicalRecordModel({
    required this.id,
    required this.title,
    required this.category,
    required this.fileUrl,
    required this.createdAt,
    this.doctorName,
    this.recordDate,
    this.amount,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'fileUrl': fileUrl,
      'createdAt': createdAt,
      'doctorName': doctorName,
      'recordDate': recordDate,
      'amount': amount,
      'notes': notes,
    };
  }

  factory MedicalRecordModel.fromMap(Map<String, dynamic> map) {
    return MedicalRecordModel(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      category: map['category'] as String? ?? 'Other',
      fileUrl: map['fileUrl'] as String? ?? '',
      createdAt: map['createdAt'] is DateTime
          ? map['createdAt'] as DateTime
          : DateTime.now(),
      doctorName: map['doctorName'] as String?,
      recordDate: map['recordDate'] as String?,
      amount: (map['amount'] as num?)?.toDouble(),
      notes: map['notes'] as String?,
    );
  }
}
