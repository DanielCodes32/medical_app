import 'package:dartz/dartz.dart';
import 'package:medical_app/core/services/apis/apis.dart';
import 'package:medical_app/core/services/apis/dio_provider.dart';
import 'package:medical_app/core/services/apis/failures.dart';
import 'package:medical_app/core/services/local/shared_pref.dart';
import 'package:medical_app/features/medical_records/data/models/medical_record_model.dart';

class MedicalRecordsRepo {
  static Future<Either<Failure, List<MedicalRecordModel>>> getPatientRecords(
    String patientId,
  ) async {
    final endpoint = Apis.patientRecords.replaceAll(':id', patientId);
    final response = await DioProvider().getApi(
      endpoint: endpoint,
      headers: {
        'Authorization': 'Bearer ${SharedPref.gettoken()}',
      },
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
            } else if (data['records'] is List) {
              rawList = data['records'] as List<dynamic>;
            }
          }

          if (rawList != null) {
            final records = rawList
                .map((e) => MedicalRecordModel.fromJson(e as Map<String, dynamic>))
                .toList();
            return Right(records);
          }
          return Right(<MedicalRecordModel>[]);
        } catch (e) {
          return Left(ParseFailure(message: e.toString()));
        }
      },
    );
  }

  static Future<Either<Failure, MedicalRecordModel>> addRecord(
    MedicalRecordModel record,
  ) async {
    final response = await DioProvider().postApi(
      endpoint: Apis.records,
      data: record.toJson(),
      headers: {
        'Authorization': 'Bearer ${SharedPref.gettoken()}',
        'Content-Type': 'application/json',
      },
    );

    return response.fold(
      (failure) => Left(failure),
      (data) {
        try {
          if (data is Map<String, dynamic>) {
            if (data['data'] is Map<String, dynamic>) {
              return Right(MedicalRecordModel.fromJson(data['data'] as Map<String, dynamic>));
            }
            return Right(MedicalRecordModel.fromJson(data));
          }
          return Right(record);
        } catch (e) {
          return Right(record);
        }
      },
    );
  }

  static Future<Either<Failure, dynamic>> deleteRecord(int recordId) async {
    final endpoint = Apis.recordById.replaceAll(':id', recordId.toString());
    final response = await DioProvider().deleteApi(
      endpoint: endpoint,
      headers: {
        'Authorization': 'Bearer ${SharedPref.gettoken()}',
      },
    );
    return response;
  }
}
