import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_app/features/doctor_details/data/models/doctor_details_response/availability.dart';
import 'package:medical_app/features/patient_details/data/models/patient_details_model.dart';
import 'package:medical_app/features/patient_details/data/repo/patient_details_repo.dart';
import 'package:medical_app/features/patient_details/presentation/cubit/patient_details_state.dart';

class PatientDetailsCubit extends Cubit<PatientDetailsState> {
  final String patientId;
  final PatientDetailsRepo _repo;

  PatientDetailsModel? patient;
  Availability? appointment;

  PatientDetailsCubit({
    required this.patientId,
    this.appointment,
    PatientDetailsRepo? repo,
  })  : _repo = repo ?? PatientDetailsRepo(),
        super(PatientDetailsInitial()) {
    getPatientDetails();
  }

  Future<void> getPatientDetails({bool showLoading = true}) async {
    if (patientId.isEmpty) {
      emit(PatientDetailsError("Invalid patient ID"));
      return;
    }

    if (showLoading) {
      emit(PatientDetailsLoading());
    }
    final result = await _repo.getPatientDetails(patientId);

    result.fold(
      (failure) {
        emit(
          PatientDetailsError(
            failure.message ?? 'Failed to load patient information',
          ),
        );
      },
      (data) {
        patient = data;
        emit(PatientDetailsSuccess(data));
      },
    );
  }

  Future<void> completeAppointment({required String notes}) async {
    final apptId = appointment?.id;
    if (apptId == null) {
      emit(CompleteAppointmentError("Appointment ID is not available"));
      return;
    }

    emit(CompleteAppointmentLoading());
    final result = await _repo.completeAppointment(
      appointmentId: apptId,
      notes: notes,
    );

    result.fold(
      (failure) {
        emit(
          CompleteAppointmentError(
            failure.message ?? 'Failed to complete appointment',
          ),
        );
      },
      (data) {
        final current = appointment!;
        appointment = Availability(
          id: current.id,
          patientid: current.patientid,
          doctorid: current.doctorid,
          scheduledat: current.scheduledat,
          status: 'completed',
          notes: notes,
          createdat: current.createdat,
          firstname: current.firstname,
          lastname: current.lastname,
        );
        emit(
          CompleteAppointmentSuccess(
            'Appointment marked as completed successfully!',
          ),
        );
      },
    );
  }

  Future<void> addMedicalHistory({
    required String condition,
    required String diagnosis,
    required String diagnosedAt,
    String status = 'active',
    String notes = '',
  }) async {
    final parsedPatientId =
        int.tryParse(patientId) ?? patient?.id ?? appointment?.patientid;
    if (parsedPatientId == null) {
      emit(AddHistoryError("Invalid patient ID"));
      return;
    }

    emit(AddHistoryLoading());
    final result = await _repo.addMedicalHistory(
      patientId: parsedPatientId,
      condition: condition,
      diagnosis: diagnosis,
      diagnosedAt: diagnosedAt,
      status: status,
      notes: notes,
    );

    result.fold(
      (failure) {
        emit(
          AddHistoryError(
            failure.message ?? 'Failed to add medical history',
          ),
        );
      },
      (data) {
        emit(
          AddHistorySuccess('Medical history added successfully!'),
        );
      },
    );
  }
}
