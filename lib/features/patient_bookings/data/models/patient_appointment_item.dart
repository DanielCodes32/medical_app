import 'package:medical_app/features/doctor_details/data/models/doctor_details_response/availability.dart';
import 'package:medical_app/features/doctor_details/data/models/doctor_details_response/data.dart';

/// Pairs a patient's booked [Availability] record with the fetched [DoctorDetailsResponse].
class PatientAppointmentItem {
  final Availability appointment;
  final DoctorDetailsResponse? doctor;

  const PatientAppointmentItem({
    required this.appointment,
    this.doctor,
  });

  String get doctorName {
    final first = doctor?.firstname?.trim() ?? '';
    final last = doctor?.lastname?.trim() ?? '';
    final full = '$first $last'.trim();
    if (full.isNotEmpty) {
      return 'Dr. $full';
    }
    if (appointment.doctorid != null) {
      return 'Doctor #${appointment.doctorid}';
    }
    return 'Doctor';
  }
}
