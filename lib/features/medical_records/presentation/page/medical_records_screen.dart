import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:medical_app/core/functions/custom_snake_bar.dart';
import 'package:medical_app/core/functions/navigations.dart';
import 'package:medical_app/core/routes/routes.dart';
import 'package:medical_app/core/styles/app_colors.dart';
import 'package:medical_app/core/styles/text_styles.dart';
import 'package:medical_app/core/widgets/mybodyview.dart';
import 'package:medical_app/features/medical_records/data/models/medical_record_model.dart';
import 'package:medical_app/features/medical_records/presentation/cubit/medical_records_cubit.dart';
import 'package:medical_app/features/medical_records/presentation/cubit/medical_records_state.dart';
import 'package:medical_app/features/medical_records/presentation/widgets/add_record_sheet.dart';

class MedicalRecordsScreen extends StatelessWidget {
  const MedicalRecordsScreen({super.key});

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

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BlocProvider.value(
        value: context.read<MedicalRecordsCubit>(),
        child: const AddRecordSheet(),
      ),
    );
  }

  void _confirmDelete(BuildContext context, MedicalRecordModel record) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete Record"),
        content: Text("Are you sure you want to delete this ${record.recordType}?"),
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
    return Scaffold(
      backgroundColor: AppColors.darkwhite,
      appBar: AppBar(
        title: Text(
          "Medical Records",
          style: TextStyles.title.copyWith(fontSize: 20),
        ),
        centerTitle: true,
        leading: const BackButton(),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        backgroundColor: AppColors.primaryColor,
        icon: const Icon(Icons.add_photo_alternate_rounded, color: Colors.white),
        label: Text(
          "Add Record",
          style: TextStyles.button.copyWith(fontSize: 14),
        ),
      ),
      body: BlocConsumer<MedicalRecordsCubit, MedicalRecordsState>(
        listener: (context, state) {
          if (state is MedicalRecordDeleted) {
            mydiag(context, state.message, AppColors.primaryColor);
          } else if (state is MedicalRecordOperationError) {
            mydiag(context, state.message, AppColors.redcolor);
          }
        },
        builder: (context, state) {
          final cubit = context.read<MedicalRecordsCubit>();

          if (state is MedicalRecordsLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            );
          }

          if (state is MedicalRecordsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.redcolor,
                      size: 56,
                    ),
                    const Gap(16),
                    Text(
                      "Failed to load records",
                      style: TextStyles.title.copyWith(fontSize: 18),
                    ),
                    const Gap(8),
                    Text(
                      state.message,
                      style: TextStyles.caption2.copyWith(color: AppColors.greycolor),
                      textAlign: TextAlign.center,
                    ),
                    const Gap(16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => cubit.fetchRecords(),
                      child: const Text("Retry", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            );
          }

          final records = cubit.records;

          if (records.isEmpty) {
            return RefreshIndicator(
              color: AppColors.primaryColor,
              onRefresh: () => cubit.fetchRecords(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const Gap(100),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.folder_open_rounded,
                            size: 64,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        const Gap(20),
                        Text(
                          "No Medical Records Found",
                          style: TextStyles.title.copyWith(fontSize: 18),
                        ),
                        const Gap(8),
                        Text(
                          "Upload your prescriptions, lab reports, and scans\nto keep them accessible in one place.",
                          style: TextStyles.caption2.copyWith(
                            color: AppColors.bodycolor,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: AppColors.primaryColor,
            onRefresh: () => cubit.fetchRecords(),
            child: MyBodyView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                itemCount: records.length,
                separatorBuilder: (context, index) => const Gap(12),
                itemBuilder: (context, index) {
                  final record = records[index];
                  final badgeColor = _getBadgeColor(record.recordType);

                  return GestureDetector(
                    onTap: () {
                      pushTo(
                        context,
                        Routes.recordDetails,
                        extra: record,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.lightgrey1),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Thumbnail
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 65,
                              height: 65,
                              color: AppColors.darkwhite,
                              child: record.image.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: record.image,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => const Center(
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.primaryColor,
                                          ),
                                        ),
                                      ),
                                      errorWidget: (context, url, error) => const Icon(
                                        Icons.description_rounded,
                                        color: AppColors.greycolor,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.description_rounded,
                                      color: AppColors.greycolor,
                                    ),
                            ),
                          ),
                          const Gap(14),

                          // Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: badgeColor.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        record.recordType,
                                        style: TextStyles.caption2.copyWith(
                                          color: badgeColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Gap(6),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_rounded,
                                      size: 13,
                                      color: AppColors.greycolor,
                                    ),
                                    const Gap(5),
                                    Text(
                                      record.dateSent.isNotEmpty
                                          ? record.dateSent
                                          : 'N/A',
                                      style: TextStyles.caption2.copyWith(
                                        color: AppColors.blackColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Delete Icon
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.redcolor,
                              size: 22,
                            ),
                            tooltip: "Delete",
                            onPressed: () => _confirmDelete(context, record),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
