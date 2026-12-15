import 'package:medical_app/features/medical_records/data/models/medical_record_model.dart';

abstract class MedicalRecordsState {}

class MedicalRecordsInitial extends MedicalRecordsState {}

class MedicalRecordsLoading extends MedicalRecordsState {}

class MedicalRecordsSuccess extends MedicalRecordsState {
  final List<MedicalRecordModel> records;

  MedicalRecordsSuccess(this.records);
}

class MedicalRecordsError extends MedicalRecordsState {
  final String message;

  MedicalRecordsError(this.message);
}

class MedicalRecordAdding extends MedicalRecordsState {}

class MedicalRecordAdded extends MedicalRecordsState {
  final String message;
  final MedicalRecordModel record;

  MedicalRecordAdded({required this.message, required this.record});
}

class MedicalRecordDeleting extends MedicalRecordsState {
  final int recordId;

  MedicalRecordDeleting(this.recordId);
}

class MedicalRecordDeleted extends MedicalRecordsState {
  final String message;
  final int recordId;

  MedicalRecordDeleted({required this.message, required this.recordId});
}

class MedicalRecordOperationError extends MedicalRecordsState {
  final String message;

  MedicalRecordOperationError(this.message);
}
