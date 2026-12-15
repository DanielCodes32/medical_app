import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:medical_app/core/functions/custom_snake_bar.dart';
import 'package:medical_app/core/styles/app_colors.dart';
import 'package:medical_app/core/styles/text_styles.dart';
import 'package:medical_app/features/medical_records/data/models/medical_record_model.dart';
import 'package:medical_app/features/medical_records/presentation/cubit/medical_records_cubit.dart';
import 'package:medical_app/features/medical_records/presentation/cubit/medical_records_state.dart';

class RecordDetailsScreen extends StatelessWidget {
  final MedicalRecordModel record;

  const RecordDetailsScreen({super.key, required this.record});

  Color _getBadgeColor(String type) {
    switch (type.toLowerCase()) {
      case 'prescription':
        return AppColors.primaryColor;
      case 'labreport':
        return AppColors.purple;
      case 'scan':
        return AppColors.orangecolor;
      default:
        return AppColors.green;
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete Record"),
        content: const Text(
          "Are you sure you want to delete this medical record? This action cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.redcolor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pop(dialogCtx);
              if (record.id != null) {
                context.read<MedicalRecordsCubit>().deleteRecord(record.id!);
              } else {
                mydiag(context, "Cannot delete record without ID", AppColors.redcolor);
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = _getBadgeColor(record.recordType);

    return BlocConsumer<MedicalRecordsCubit, MedicalRecordsState>(
      listener: (context, state) {
        if (state is MedicalRecordDeleted) {
          mydiag(context, state.message, AppColors.primaryColor);
          Navigator.pop(context);
        } else if (state is MedicalRecordOperationError) {
          mydiag(context, state.message, AppColors.redcolor);
        }
      },
      builder: (context, state) {
        final isDeleting =
            state is MedicalRecordDeleting && state.recordId == record.id;

        return Scaffold(
          backgroundColor: AppColors.blackColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: const BackButton(color: Colors.white),
            title: Text(
              record.recordType,
              style: TextStyles.title.copyWith(fontSize: 18, color: Colors.white),
            ),
            centerTitle: true,
            actions: [
              if (isDeleting)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                )
              else
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.redcolor),
                  tooltip: "Delete Record",
                  onPressed: () => _confirmDelete(context),
                ),
            ],
          ),
          body: Column(
            children: [
              // Zoomable Image Preview
              Expanded(
                child: InteractiveViewer(
                  panEnabled: true,
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Center(
                    child: record.image.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: record.image,
                            fit: BoxFit.contain,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(color: AppColors.primaryColor),
                            ),
                            errorWidget: (context, url, error) => const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.broken_image_rounded, color: Colors.white54, size: 48),
                                  Gap(8),
                                  Text("Failed to load image", style: TextStyle(color: Colors.white54)),
                                ],
                              ),
                            ),
                          )
                        : const Icon(Icons.description_rounded, color: Colors.white54, size: 64),
                  ),
                ),
              ),

              // Bottom Details Info Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                decoration: const BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              record.recordType,
                              style: TextStyles.caption2.copyWith(
                                color: badgeColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          if (record.id != null)
                            Text(
                              "Record ID: #${record.id}",
                              style: TextStyles.caption2.copyWith(
                                color: AppColors.greycolor,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                      const Gap(14),
                      Row(
                        children: [
                          const Icon(Icons.event_note_rounded, size: 18, color: AppColors.primaryColor),
                          const Gap(8),
                          Text(
                            "Date Sent: ${record.dateSent.isNotEmpty ? record.dateSent : 'N/A'}",
                            style: TextStyles.body1.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const Gap(8),
                      Row(
                        children: [
                          const Icon(Icons.person_rounded, size: 18, color: AppColors.greycolor),
                          const Gap(8),
                          Text(
                            "Patient ID: #${record.patientid}",
                            style: TextStyles.caption2.copyWith(
                              color: AppColors.bodycolor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
