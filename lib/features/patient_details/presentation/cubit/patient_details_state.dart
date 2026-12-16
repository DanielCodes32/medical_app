import 'package:medical_app/features/patient_details/data/models/patient_details_model.dart';

abstract class PatientDetailsState {}

class PatientDetailsInitial extends PatientDetailsState {}

class PatientDetailsLoading extends PatientDetailsState {}

class PatientDetailsSuccess extends PatientDetailsState {
  final PatientDetailsModel patient;

  PatientDetailsSuccess(this.patient);
}

class PatientDetailsError extends PatientDetailsState {
  final String message;

  PatientDetailsError(this.message);
}

class CompleteAppointmentLoading extends PatientDetailsState {}

class CompleteAppointmentSuccess extends PatientDetailsState {
  final String message;

  CompleteAppointmentSuccess(this.message);
}

class CompleteAppointmentError extends PatientDetailsState {
  final String message;

  CompleteAppointmentError(this.message);
}

class AddHistoryLoading extends PatientDetailsState {}

class AddHistorySuccess extends PatientDetailsState {
  final String message;

  AddHistorySuccess(this.message);
}

class AddHistoryError extends PatientDetailsState {
  final String message;

  AddHistoryError(this.message);
}
