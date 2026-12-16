import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:medical_app/core/styles/app_colors.dart';
import 'package:medical_app/core/styles/text_styles.dart';
import 'package:medical_app/core/widgets/main_button.dart';
import 'package:medical_app/features/patient_details/presentation/cubit/patient_details_cubit.dart';
import 'package:medical_app/features/patient_details/presentation/cubit/patient_details_state.dart';

void showAddHistorySheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => BlocProvider.value(
      value: context.read<PatientDetailsCubit>(),
      child: const _AddHistorySheet(),
    ),
  );
}

class _AddHistorySheet extends StatefulWidget {
  const _AddHistorySheet();

  @override
  State<_AddHistorySheet> createState() => _AddHistorySheetState();
}

class _AddHistorySheetState extends State<_AddHistorySheet> {
  final _formKey = GlobalKey<FormState>();
  final _conditionController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _notesController = TextEditingController();

  late DateTime _selectedDate;
  String _selectedStatus = 'active';
  final List<String> _statusOptions = const ['active', 'resolved', 'chronic'];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  @override
  void dispose() {
    _conditionController.dispose();
    _diagnosisController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String get _formattedDate {
    final y = _selectedDate.year.toString().padLeft(4, '0');
    final m = _selectedDate.month.toString().padLeft(2, '0');
    final d = _selectedDate.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyles.caption2.copyWith(
        color: AppColors.greycolor,
        fontSize: 13,
      ),
      filled: true,
      fillColor: AppColors.darkwhite,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.lightgrey1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.lightgrey1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.primaryColor,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PatientDetailsCubit, PatientDetailsState>(
      listener: (context, state) {
        if (state is AddHistorySuccess) {
          Navigator.pop(context);
        }
      },
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 12,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.lightgrey,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const Gap(18),
                  Text(
                    "Add Medical History",
                    style: TextStyles.title.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Gap(16),

                  // Condition
                  Text(
                    "Condition",
                    style: TextStyles.body1.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.blackColor,
                    ),
                  ),
                  const Gap(6),
                  TextFormField(
                    controller: _conditionController,
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? "Please enter the condition"
                        : null,
                    decoration: _fieldDecoration("e.g. Fungal Infection"),
                  ),
                  const Gap(14),

                  // Diagnosis
                  Text(
                    "Diagnosis",
                    style: TextStyles.body1.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.blackColor,
                    ),
                  ),
                  const Gap(6),
                  TextFormField(
                    controller: _diagnosisController,
                    maxLines: 2,
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? "Please enter the diagnosis"
                        : null,
                    decoration: _fieldDecoration(
                      "e.g. Localized fungal skin infection",
                    ),
                  ),
                  const Gap(14),

                  // Diagnosed Date & Status Row
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Diagnosed Date",
                              style: TextStyles.body1.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.blackColor,
                              ),
                            ),
                            const Gap(6),
                            InkWell(
                              onTap: _pickDate,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 13,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.darkwhite,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.lightgrey1),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_rounded,
                                      size: 16,
                                      color: AppColors.primaryColor,
                                    ),
                                    const Gap(8),
                                    Expanded(
                                      child: Text(
                                        _formattedDate,
                                        style: TextStyles.body1.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.blackColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Status",
                              style: TextStyles.body1.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.blackColor,
                              ),
                            ),
                            const Gap(6),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedStatus,
                              decoration: _fieldDecoration("active"),
                              items: _statusOptions
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(
                                        s[0].toUpperCase() + s.substring(1),
                                        style: TextStyles.body1.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedStatus = val);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Gap(14),

                  // Notes
                  Text(
                    "Notes",
                    style: TextStyles.body1.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.blackColor,
                    ),
                  ),
                  const Gap(6),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: _fieldDecoration("e.g. Follow-up after 2 weeks"),
                  ),
                  const Gap(20),

                  BlocBuilder<PatientDetailsCubit, PatientDetailsState>(
                    builder: (context, state) {
                      final isLoading = state is AddHistoryLoading;
                      return isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primaryColor,
                              ),
                            )
                          : MainButton(
                              title: "Save Medical History",
                              onTap: () {
                                if (_formKey.currentState!.validate()) {
                                  context
                                      .read<PatientDetailsCubit>()
                                      .addMedicalHistory(
                                        condition:
                                            _conditionController.text.trim(),
                                        diagnosis:
                                            _diagnosisController.text.trim(),
                                        diagnosedAt: _formattedDate,
                                        status: _selectedStatus,
                                        notes: _notesController.text.trim(),
                                      );
                                }
                              },
                            );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
