import 'package:medical_app/features/patient_bookings/data/models/patient_appointment_item.dart';

abstract class PatientBookingsState {}

class PatientBookingsInitial extends PatientBookingsState {}

class PatientBookingsLoading extends PatientBookingsState {}

class PatientBookingsSuccess extends PatientBookingsState {
  final List<PatientAppointmentItem> appointments;

  PatientBookingsSuccess(this.appointments);
}

class PatientBookingsError extends PatientBookingsState {
  final String message;

  PatientBookingsError(this.message);
}
