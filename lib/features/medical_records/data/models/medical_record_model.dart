class MedicalRecordModel {
  final int? id;
  final String recordType;
  final String image;
  final int patientid;
  final String dateSent;

  MedicalRecordModel({
    this.id,
    required this.recordType,
    required this.image,
    required this.patientid,
    required this.dateSent,
  });

  factory MedicalRecordModel.fromJson(Map<String, dynamic> json) {
    return MedicalRecordModel(
      id: json['id'] as int?,
      recordType: (json['recordType'] ?? json['record_type'] ?? 'Other') as String,
      image: (json['image'] ?? json['imageurl'] ?? json['imageUrl'] ?? '') as String,
      patientid: json['patientid'] is int
          ? json['patientid'] as int
          : (int.tryParse(json['patientid']?.toString() ?? '') ?? 0),
      dateSent: (json['dateSent'] ?? json['datesent'] ?? json['date_sent'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'recordType': recordType,
      'image': image,
      'patientid': patientid,
      'dateSent': dateSent,
    };
  }

  static const List<String> availableRecordTypes = [
    "Prescription",
    "LabReport",
    "Scan",
    "Other",
  ];
}
