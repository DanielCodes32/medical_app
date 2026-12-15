import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_app/core/services/local/shared_pref.dart';
import 'package:medical_app/features/doctor_details/data/models/doctor_details_response/data.dart';
import 'package:medical_app/features/doctor_details/data/repo/details_repo.dart';
import 'package:medical_app/features/patient_bookings/data/models/patient_appointment_item.dart';
import 'package:medical_app/features/patient_bookings/data/repo/patient_bookings_repo.dart';
import 'package:medical_app/features/patient_bookings/presentation/cubit/patient_bookings_state.dart';

class PatientBookingsCubit extends Cubit<PatientBookingsState> {
  final PatientBookingsRepo _bookingsRepo;
  final DetailsRepo _detailsRepo;

  List<PatientAppointmentItem> appointments = [];

  PatientBookingsCubit({
    PatientBookingsRepo? bookingsRepo,
    DetailsRepo? detailsRepo,
  })  : _bookingsRepo = bookingsRepo ?? PatientBookingsRepo(),
        _detailsRepo = detailsRepo ?? DetailsRepo(),
        super(PatientBookingsInitial());

  Future<void> getPatientAppointments() async {
    emit(PatientBookingsLoading());

    final patientId = SharedPref.getSpecializedId().toString();
    final result = await _bookingsRepo.getPatientAppointments(patientId);

    await result.fold(
      (failure) async {
        emit(
          PatientBookingsError(
            failure.message ?? 'Failed to load appointments',
          ),
        );
      },
      (rawAppointments) async {
        if (rawAppointments.isEmpty) {
          appointments = [];
          emit(PatientBookingsSuccess([]));
          return;
        }

        // Deduplicate doctor IDs so each doctor is fetched once in parallel.
        final uniqueDoctorIds = rawAppointments
            .map((a) => a.doctorid)
            .whereType<int>()
            .toSet();

        final Map<int, DoctorDetailsResponse> doctorMap = {};
        await Future.wait(
          uniqueDoctorIds.map((docId) async {
            final docResult =
                await _detailsRepo.getDoctorDetails(docId.toString());
            docResult.fold(
              (_) {},
              (doctor) {
                doctorMap[docId] = doctor;
              },
            );
          }),
        );

        appointments = rawAppointments
            .map(
              (appointment) => PatientAppointmentItem(
                appointment: appointment,
                doctor: appointment.doctorid != null
                    ? doctorMap[appointment.doctorid!]
                    : null,
              ),
            )
            .toList();

        emit(PatientBookingsSuccess(appointments));
      },
    );
  }
}
