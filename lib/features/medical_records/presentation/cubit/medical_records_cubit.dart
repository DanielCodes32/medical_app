import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_app/core/functions/upload.dart';
import 'package:medical_app/core/services/local/shared_pref.dart';
import 'package:medical_app/features/medical_records/data/models/medical_record_model.dart';
import 'package:medical_app/features/medical_records/data/repo/medical_records_repo.dart';
import 'package:medical_app/features/medical_records/presentation/cubit/medical_records_state.dart';

class MedicalRecordsCubit extends Cubit<MedicalRecordsState> {
  MedicalRecordsCubit() : super(MedicalRecordsInitial()) {
    fetchRecords();
  }

  List<MedicalRecordModel> records = [];

  String get patientId => SharedPref.getSpecializedId().toString();

  Future<void> fetchRecords() async {
    emit(MedicalRecordsLoading());
    final result = await MedicalRecordsRepo.getPatientRecords(patientId);

    result.fold(
      (failure) {
        emit(MedicalRecordsError(failure.message ?? 'Failed to load medical records'));
      },
      (data) {
        records = data;
        emit(MedicalRecordsSuccess(records));
      },
    );
  }

  Future<void> addRecord({
    required String recordType,
    required File imageFile,
  }) async {
    emit(MedicalRecordAdding());

    try {
      
      final uploadedUrl = await uploadToCloudinary(imageFile);
      if (uploadedUrl == null || uploadedUrl.isEmpty) {
        emit(MedicalRecordOperationError("Failed to upload image. Please check your internet connection."));
        return;
      }

      
      final now = DateTime.now();
      final dateSent =
          "${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

      final pid = SharedPref.getSpecializedId();

      final newRecord = MedicalRecordModel(
        recordType: recordType,
        image: uploadedUrl,
        patientid: pid,
        dateSent: dateSent,
      );

     
      final result = await MedicalRecordsRepo.addRecord(newRecord);

      result.fold(
        (failure) {
          emit(MedicalRecordOperationError(failure.message ?? "Failed to add medical record"));
        },
        (savedRecord) {
          records.insert(0, savedRecord);
          emit(MedicalRecordAdded(message: "Medical record added successfully!", record: savedRecord));
          emit(MedicalRecordsSuccess(List.from(records)));
        },
      );
    } catch (e) {
      emit(MedicalRecordOperationError("An unexpected error occurred: $e"));
    }
  }

  Future<void> deleteRecord(int recordId) async {
    emit(MedicalRecordDeleting(recordId));

    final result = await MedicalRecordsRepo.deleteRecord(recordId);

    result.fold(
      (failure) {
        emit(MedicalRecordOperationError(failure.message ?? "Failed to delete record"));
        emit(MedicalRecordsSuccess(List.from(records)));
      },
      (_) {
        records.removeWhere((r) => r.id == recordId);
        emit(MedicalRecordDeleted(message: "Record deleted successfully", recordId: recordId));
        emit(MedicalRecordsSuccess(List.from(records)));
      },
    );
  }
}
