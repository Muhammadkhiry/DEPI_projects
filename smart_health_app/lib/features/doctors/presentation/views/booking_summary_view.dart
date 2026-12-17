import 'package:flutter/material.dart';
import 'package:smart_health_app/core/services/auth_session.dart';
import 'package:smart_health_app/core/services/service_locator.dart';
import 'package:smart_health_app/core/theme/app_colors.dart';
import 'package:smart_health_app/core/theme/app_text_styles.dart';
import 'package:smart_health_app/core/widgets/custom_button.dart';
import '../../data/appointment_model.dart';
import '../../data/doctor_model.dart';
import '../../data/doctor_repository.dart';
import 'booking_success_view.dart';

class BookingSummaryView extends StatefulWidget {
  final DoctorModel doctor;
  final String selectedDate;
  final String selectedTimeSlot;

  const BookingSummaryView({
    super.key,
    required this.doctor,
    required this.selectedDate,
    required this.selectedTimeSlot,
  });

  @override
  State<BookingSummaryView> createState() => _BookingSummaryViewState();
}

class _BookingSummaryViewState extends State<BookingSummaryView> {
  final DoctorRepository _repository = DoctorRepository();
  bool _isSubmitting = false;

  Future<void> _confirmAndBook() async {
    setState(() => _isSubmitting = true);

    String userId = 'demo_user';
    try {
      if (getIt.isRegistered<AuthSession>()) {
        final sessionUid = getIt<AuthSession>().uid;
        if (sessionUid != null && sessionUid.isNotEmpty) {
          userId = sessionUid;
        }
      }
    } catch (_) {}

    final appointment = AppointmentModel(
      id: '',
      userId: userId,
      doctorId: widget.doctor.id,
      doctorName: widget.doctor.name,
      doctorSpecialty: widget.doctor.specialty,
      doctorClinic: widget.doctor.clinic,
      doctorImageUrl: widget.doctor.imageUrl,
      date: widget.selectedDate,
      timeSlot: widget.selectedTimeSlot,
      fee: widget.doctor.fee,
      status: 'booked',
    );

    try {
      final docId = await _repository.createAppointment(appointment);
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BookingSuccessView(
            appointmentId: docId,
            doctorName: widget.doctor.name,
            date: widget.selectedDate,
            timeSlot: widget.selectedTimeSlot,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to complete booking: $e'),
          backgroundColor: AppColors.secondary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.doctor;
    String patientName = 'Patient';
    try {
      if (getIt.isRegistered<AuthSession>()) {
        final profileName = getIt<AuthSession>().profile?.name;
        if (profileName != null && profileName.isNotEmpty) {
          patientName = profileName;
        }
      }
    } catch (_) {}

    return Scaffold(
      backgroundColor: AppColors.neutralBg,
      appBar: AppBar(
        backgroundColor: AppColors.neutralBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Booking Summary',
          style: AppTextStyles.headlineMedium.copyWith(fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Doctor Details Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      doc.imageUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 60,
                        height: 60,
                        color: AppColors.primary.withValues(alpha: 0.1),
                        child: const Icon(Icons.person, color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doc.name,
                          style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${doc.specialty} · ${doc.clinic}',
                          style: AppTextStyles.bodyMedium,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              doc.rating.toStringAsFixed(1),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Booking Schedule Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _infoRow(Icons.person_outline, 'Patient Name', patientName),
                  const Divider(height: 20, color: AppColors.border),
                  _infoRow(Icons.calendar_month_outlined, 'Date', widget.selectedDate),
                  const Divider(height: 20, color: AppColors.border),
                  _infoRow(Icons.access_time, 'Time Slot', widget.selectedTimeSlot),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Payment Summary Breakdown
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Fee Summary',
                    style: AppTextStyles.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  _feeRow('Consultation Fee', 'EGP ${doc.fee}'),
                  const SizedBox(height: 8),
                  _feeRow('Booking Service Fee', 'EGP 0'),
                  const Divider(height: 20, color: AppColors.border),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Payable',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textDark),
                      ),
                      Text(
                        'EGP ${doc.fee}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Confirm & Book Button
            _isSubmitting
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : CustomButton(
                    text: 'Confirm & Book Appointment',
                    onPressed: _confirmAndBook,
                  ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Text(label, style: AppTextStyles.bodyMedium),
        const Spacer(),
        Text(value, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _feeRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodyMedium),
        Text(amount, style: AppTextStyles.bodyLarge),
      ],
    );
  }
}
