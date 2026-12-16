import 'package:dartz/dartz.dart';
import 'package:medical_app/core/services/apis/apis.dart';
import 'package:medical_app/core/services/apis/dio_provider.dart';
import 'package:medical_app/core/services/apis/failures.dart';
import 'package:medical_app/core/services/local/shared_pref.dart';
import 'package:medical_app/features/patient_details/data/models/patient_details_model.dart';

class PatientDetailsRepo {
  Future<Either<Failure, PatientDetailsModel>> getPatientDetails(
    String patientId,
  ) async {
    final endpoint = Apis.patientDetails.replaceAll(':id', patientId);
    final token = SharedPref.gettoken();

    final response = await DioProvider().getApi(
      endpoint: endpoint,
      headers: {'Authorization': 'Bearer $token'},
    );

    return response.fold(
      (failure) => Left(failure),
      (data) {
        try {
          if (data is Map<String, dynamic>) {
            return Right(PatientDetailsModel.fromJson(data));
          }
          return Left(
            ParseFailure(message: 'Unexpected patient data format'),
          );
        } catch (e) {
          return Left(ParseFailure(message: e.toString()));
        }
      },
    );
  }

  Future<Either<Failure, dynamic>> completeAppointment({
    required int appointmentId,
    required String notes,
  }) async {
    final token = SharedPref.gettoken();
    final body = {
      "status": "completed",
      "notes": notes,
    };

    final response = await DioProvider().putId(
      endpoint: Apis.updateAppointment,
      id: appointmentId.toString(),
      data: body,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    return response.fold(
      (failure) => Left(failure),
      (data) => Right(data),
    );
  }

  Future<Either<Failure, dynamic>> addMedicalHistory({
    required int patientId,
    required String condition,
    required String diagnosis,
    required String diagnosedAt,
    String status = "active",
    String notes = "",
  }) async {
    final token = SharedPref.gettoken();
    final body = {
      "patientid": patientId,
      "condition": condition,
      "diagnosis": diagnosis,
      "diagnosedat": diagnosedAt,
      "status": status,
      "notes": notes,
    };

    final response = await DioProvider().postApi(
      endpoint: Apis.histories,
      data: body,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    return response.fold(
      (failure) => Left(failure),
      (data) => Right(data),
    );
  }
}
