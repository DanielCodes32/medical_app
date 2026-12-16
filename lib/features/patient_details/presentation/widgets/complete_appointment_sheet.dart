import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:medical_app/core/styles/app_colors.dart';
import 'package:medical_app/core/styles/text_styles.dart';
import 'package:medical_app/core/widgets/main_button.dart';
import 'package:medical_app/features/doctor_details/data/models/doctor_details_response/availability.dart';
import 'package:medical_app/features/patient_details/presentation/cubit/patient_details_cubit.dart';
import 'package:medical_app/features/patient_details/presentation/cubit/patient_details_state.dart';

void showCompleteAppointmentSheet(
  BuildContext context,
  Availability appointment,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => BlocProvider.value(
      value: context.read<PatientDetailsCubit>(),
      child: _CompleteAppointmentSheet(appointment: appointment),
    ),
  );
}

class _CompleteAppointmentSheet extends StatefulWidget {
  final Availability appointment;

  const _CompleteAppointmentSheet({required this.appointment});

  @override
  State<_CompleteAppointmentSheet> createState() =>
      _CompleteAppointmentSheetState();
}

class _CompleteAppointmentSheetState extends State<_CompleteAppointmentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.appointment.notes != null &&
        widget.appointment.notes!.trim().isNotEmpty) {
      _notesController.text = widget.appointment.notes!;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PatientDetailsCubit, PatientDetailsState>(
      listener: (context, state) {
        if (state is CompleteAppointmentSuccess) {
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
                    "Complete Appointment",
                    style: TextStyles.title.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Gap(6),
                  Text(
                    "${widget.appointment.formattedDate}${widget.appointment.formattedTime.isNotEmpty ? ' • ${widget.appointment.formattedTime}' : ''}",
                    style: TextStyles.body1.copyWith(
                      fontSize: 13,
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Gap(18),
                  Text(
                    "Evaluation & Consultation Notes",
                    style: TextStyles.body1.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.blackColor,
                    ),
                  ),
                  const Gap(8),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 4,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return "Please attach consultation notes";
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText:
                          "e.g. Patient evaluated. Diagnosed with fungal infection.",
                      hintStyle: TextStyles.caption2.copyWith(
                        color: AppColors.greycolor,
                        fontSize: 13,
                      ),
                      filled: true,
                      fillColor: AppColors.darkwhite,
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
                    ),
                  ),
                  const Gap(20),
                  BlocBuilder<PatientDetailsCubit, PatientDetailsState>(
                    builder: (context, state) {
                      final isLoading = state is CompleteAppointmentLoading;
                      return isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primaryColor,
                              ),
                            )
                          : MainButton(
                              title: "Complete Appointment",
                              onTap: () {
                                if (_formKey.currentState!.validate()) {
                                  context
                                      .read<PatientDetailsCubit>()
                                      .completeAppointment(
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
