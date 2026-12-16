import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorModel {
  final String id;
  final String name;
  final String specialty;
  final String clinic;
  final double rating;
  final int reviews;
  final double distance;
  final String schedule;
  final int fee;
  final String imageUrl;
  bool isFavorite;

  DoctorModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.clinic,
    required this.rating,
    required this.reviews,
    required this.distance,
    required this.schedule,
    required this.fee,
    required this.imageUrl,
    this.isFavorite = false,
  });

  factory DoctorModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return DoctorModel(
      id: doc.id,
      name: data['name'] as String? ?? 'Dr. Unknown',
      specialty: data['specialty'] as String? ?? 'General Practitioner',
      clinic: data['clinic'] as String? ?? 'Medical Center',
      rating: (data['rating'] as num?)?.toDouble() ?? 4.5,
      reviews: (data['reviews'] as num?)?.toInt() ?? 100,
      distance: (data['distance'] as num?)?.toDouble() ?? 1.2,
      schedule: data['schedule'] as String? ?? 'Sun to Thu · 09:00 to 17:00',
      fee: (data['fee'] as num?)?.toInt() ?? 500,
      imageUrl: data['imageUrl'] as String? ??
          'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=300',
      isFavorite: data['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'specialty': specialty,
      'clinic': clinic,
      'rating': rating,
      'reviews': reviews,
      'distance': distance,
      'schedule': schedule,
      'fee': fee,
      'imageUrl': imageUrl,
      'isFavorite': isFavorite,
    };
  }

  static List<DoctorModel> get demoDoctors => [
        DoctorModel(
          id: 'doc_sara_ahmed',
          name: 'Dr. Sara Ahmed',
          specialty: 'Cardiologist',
          clinic: 'Al-Salam Heart Center',
          rating: 4.8,
          reviews: 128,
          distance: 0.8,
          schedule: 'Sun to Thu · 09:00 to 17:00',
          fee: 600,
          imageUrl:
              'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=300',
          isFavorite: false,
        ),
        DoctorModel(
          id: 'doc_mohamed_amr',
          name: 'Dr. Mohamed Amr',
          specialty: 'Neurologist',
          clinic: 'Cairo Medical Clinic',
          rating: 4.9,
          reviews: 94,
          distance: 1.4,
          schedule: 'Sun to Thu · 09:00 to 17:00',
          fee: 700,
          imageUrl:
              'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=300',
          isFavorite: false,
        ),
        DoctorModel(
          id: 'doc_ahmed_mahmoud',
          name: 'Dr. Ahmed Mahmoud',
          specialty: 'Pediatrician',
          clinic: 'Nile Kids Clinic',
          rating: 5.0,
          reviews: 156,
          distance: 2.1,
          schedule: 'Sun to Thu · 09:00 to 17:00',
          fee: 450,
          imageUrl:
              'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=300',
          isFavorite: true,
        ),
        DoctorModel(
          id: 'doc_tarek_mansour',
          name: 'Dr. Tarek Mansour',
          specialty: 'Orthopedic Surgeon',
          clinic: 'Nile Care Hospital',
          rating: 4.7,
          reviews: 88,
          distance: 3.5,
          schedule: 'Sun to Thu · 09:00 to 17:00',
          fee: 550,
          imageUrl:
              'https://images.unsplash.com/photo-1537368910025-700350fe46c7?w=300',
          isFavorite: false,
        ),
      ];
}
