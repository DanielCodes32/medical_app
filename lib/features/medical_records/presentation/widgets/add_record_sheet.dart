import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medical_app/core/functions/custom_snake_bar.dart';
import 'package:medical_app/core/styles/app_colors.dart';
import 'package:medical_app/core/styles/text_styles.dart';
import 'package:medical_app/core/widgets/main_button.dart';
import 'package:medical_app/features/medical_records/data/models/medical_record_model.dart';
import 'package:medical_app/features/medical_records/presentation/cubit/medical_records_cubit.dart';
import 'package:medical_app/features/medical_records/presentation/cubit/medical_records_state.dart';

class AddRecordSheet extends StatefulWidget {
  const AddRecordSheet({super.key});

  @override
  State<AddRecordSheet> createState() => _AddRecordSheetState();
}

class _AddRecordSheetState extends State<AddRecordSheet> {
  String selectedType = MedicalRecordModel.availableRecordTypes.first;
  File? pickedFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source);
      if (picked != null) {
        setState(() {
          pickedFile = File(picked.path);
        });
      }
    } catch (e) {
      if (mounted) {
        mydiag(context, "Failed to pick image: $e", AppColors.redcolor);
      }
    }
  }

  void _showImageSourceModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.lightgrey,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Gap(16),
              Text(
                "Upload Document Image",
                style: TextStyles.title.copyWith(fontSize: 18),
              ),
              const Gap(16),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: AppColors.primaryColor),
                title: const Text("Take a Photo with Camera"),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: AppColors.primaryColor),
                title: const Text("Choose from Gallery"),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MedicalRecordsCubit, MedicalRecordsState>(
      listener: (context, state) {
        if (state is MedicalRecordAdded) {
          mydiag(context, state.message, AppColors.primaryColor);
          Navigator.pop(context);
        } else if (state is MedicalRecordOperationError) {
          mydiag(context, state.message, AppColors.redcolor);
        }
      },
      builder: (context, state) {
        final isAdding = state is MedicalRecordAdding;

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.backgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.lightgrey,
                      borderRadius: BorderRadius.circular(2.5),
                    ),
                  ),
                ),
                const Gap(18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Add Medical Record",
                      style: TextStyles.title.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: AppColors.greycolor),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                Text(
                  "Select record type and attach document photo.",
                  style: TextStyles.caption2.copyWith(color: AppColors.bodycolor),
                ),
                const Gap(20),

                // Record Type Selector
                Text(
                  "Record Type",
                  style: TextStyles.body1.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.blackColor,
                  ),
                ),
                const Gap(10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: MedicalRecordModel.availableRecordTypes.map((type) {
                    final isSelected = selectedType == type;
                    return ChoiceChip(
                      label: Text(type),
                      selected: isSelected,
                      selectedColor: AppColors.primaryColor,
                      backgroundColor: AppColors.darkwhite,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.blackColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: isSelected ? AppColors.primaryColor : AppColors.lightgrey1,
                        ),
                      ),
                      onSelected: (val) {
                        if (val) setState(() => selectedType = type);
                      },
                    );
                  }).toList(),
                ),
                const Gap(22),

                // Image Picker Container
                Text(
                  "Document Image",
                  style: TextStyles.body1.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.blackColor,
                  ),
                ),
                const Gap(10),
                GestureDetector(
                  onTap: _showImageSourceModal,
                  child: Container(
                    width: double.infinity,
                    height: 180,
                    decoration: BoxDecoration(
                      color: AppColors.darkwhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: pickedFile != null ? AppColors.primaryColor : AppColors.lightgrey1,
                        width: 1.5,
                      ),
                    ),
                    child: pickedFile != null
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.file(
                                  pickedFile!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() => pickedFile = null);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add_photo_alternate_rounded,
                                  color: AppColors.primaryColor,
                                  size: 32,
                                ),
                              ),
                              const Gap(10),
                              Text(
                                "Tap to upload document photo",
                                style: TextStyles.caption2.copyWith(
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Gap(4),
                              Text(
                                "Camera or Gallery",
                                style: TextStyles.caption2.copyWith(
                                  color: AppColors.greycolor,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const Gap(30),

                // Submit Button
                isAdding
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: AppColors.primaryColor),
                            Gap(8),
                            Text(
                              "Uploading & adding record...",
                              style: TextStyle(
                                color: AppColors.primaryColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : MainButton(
                        title: "Add Record",
                        onTap: () {
                          if (pickedFile == null) {
                            mydiag(context, "Please select an image for this record", AppColors.orangecolor);
                            return;
                          }
                          context.read<MedicalRecordsCubit>().addRecord(
                                recordType: selectedType,
                                imageFile: pickedFile!,
                              );
                        },
                      ),
              ],
            ),
          ),
        );
      },
    );
  }
}
