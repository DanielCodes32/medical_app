import 'package:dartz/dartz.dart';
import 'package:medical_app/core/services/apis/apis.dart';
import 'package:medical_app/core/services/apis/dio_provider.dart';
import 'package:medical_app/core/services/apis/failures.dart';
import 'package:medical_app/core/services/local/shared_pref.dart';
import 'package:medical_app/features/doctor_details/data/models/doctor_details_response/availability.dart';

class PatientBookingsRepo {
  Future<Either<Failure, List<Availability>>> getPatientAppointments(
    String patientId,
  ) async {
    final endpoint = Apis.patientAppointments.replaceAll(':id', patientId);
    final token = SharedPref.gettoken();

    final response = await DioProvider().getApi(
      endpoint: endpoint,
      headers: {'Authorization': 'Bearer $token'},
    );

    return response.fold(
      (failure) => Left(failure),
      (data) {
        try {
          List<dynamic>? rawList;
          if (data is List) {
            rawList = data;
          } else if (data is Map<String, dynamic>) {
            if (data['data'] is List) {
              rawList = data['data'] as List<dynamic>;
            } else if (data['appointments'] is List) {
              rawList = data['appointments'] as List<dynamic>;
            }
          }

          if (rawList != null) {
            final appointments = rawList
                .map(
                  (item) => Availability.fromJson(item as Map<String, dynamic>),
                )
                .toList();
            return Right(appointments);
          }
          return const Right(<Availability>[]);
        } catch (e) {
          return Left(ParseFailure(message: e.toString()));
        }
      },
    );
  }
}
