import 'package:flutter/material.dart';
import 'package:smart_health_app/core/services/auth_session.dart';
import 'package:smart_health_app/core/services/service_locator.dart';
import 'package:smart_health_app/core/theme/app_colors.dart';
import 'package:smart_health_app/core/theme/app_text_styles.dart';
import 'package:smart_health_app/core/widgets/custom_button.dart';
import '../../data/appointment_model.dart';
import '../../data/doctor_repository.dart';
import 'appointment_details_view.dart';

class MyAppointmentsView extends StatefulWidget {
  const MyAppointmentsView({super.key});

  @override
  State<MyAppointmentsView> createState() => _MyAppointmentsViewState();
}

class _MyAppointmentsViewState extends State<MyAppointmentsView> {
  final DoctorRepository _repository = DoctorRepository();

  String get _currentUserId {
    try {
      if (getIt.isRegistered<AuthSession>()) {
        final uid = getIt<AuthSession>().uid;
        if (uid != null && uid.isNotEmpty) return uid;
      }
    } catch (_) {}
    return 'demo_user';
  }

  void _showCancelConfirmation(AppointmentModel appointment) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Cancel Appointment', style: AppTextStyles.headlineMedium),
          content: Text(
            'Are you sure you want to cancel your appointment with ${appointment.doctorName} on ${appointment.date} at ${appointment.timeSlot}?',
            style: AppTextStyles.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('No, Keep', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                Navigator.pop(context);
                try {
                  await _repository.cancelAppointment(appointment.id);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Appointment cancelled successfully'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error cancelling appointment: $e'),
                      backgroundColor: AppColors.secondary,
                    ),
                  );
                }
              },
              child: const Text('Yes, Cancel'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'My Appointments',
          style: AppTextStyles.headlineMedium.copyWith(fontSize: 18),
        ),
      ),
      body: StreamBuilder<List<AppointmentModel>>(
        stream: _repository.getUserAppointments(_currentUserId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: AppColors.secondary),
                    const SizedBox(height: 12),
                    const Text('Error loading appointments', style: AppTextStyles.bodyLarge),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: 'Retry',
                      width: 140,
                      onPressed: () => setState(() {}),
                    ),
                  ],
                ),
              ),
            );
          }

          final appointments = snapshot.data ?? [];

          if (appointments.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_today_outlined, size: 54, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text('No Appointments Found', style: AppTextStyles.bodyLarge),
                  const SizedBox(height: 4),
                  const Text('You have not booked any appointments yet.', style: AppTextStyles.bodyMedium),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              final appt = appointments[index];
              return _buildAppointmentCard(appt);
            },
          );
        },
      ),
    );
  }

  Widget _buildAppointmentCard(AppointmentModel appointment) {
    final isBooked = appointment.status.toLowerCase() == 'booked';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AppointmentDetailsView(appointment: appointment),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    appointment.doctorImageUrl,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 50,
                      height: 50,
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
                        appointment.doctorName,
                        style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${appointment.doctorSpecialty} · ${appointment.doctorClinic}',
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                ),
                _statusPill(appointment.status),
              ],
            ),
            const Divider(height: 24, color: AppColors.border),
            Row(
              children: [
                const Icon(Icons.calendar_month_outlined, size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(appointment.date, style: AppTextStyles.bodyMedium),
                const SizedBox(width: 16),
                const Icon(Icons.access_time, size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(appointment.timeSlot, style: AppTextStyles.bodyMedium),
                const Spacer(),
                Text(
                  'EGP ${appointment.fee}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
                ),
              ],
            ),
            if (isBooked) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    side: const BorderSide(color: AppColors.secondary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => _showCancelConfirmation(appointment),
                  child: const Text('Cancel Appointment'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statusPill(String status) {
    Color bg = AppColors.primary.withValues(alpha: 0.1);
    Color fg = AppColors.primary;
    String label = 'Booked';

    if (status.toLowerCase() == 'cancelled') {
      bg = AppColors.secondary.withValues(alpha: 0.1);
      fg = AppColors.secondary;
      label = 'Cancelled';
    } else if (status.toLowerCase() == 'completed') {
      bg = Colors.green.withValues(alpha: 0.1);
      fg = Colors.green.shade700;
      label = 'Completed';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
