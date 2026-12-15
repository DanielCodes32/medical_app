import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:medical_app/core/functions/navigations.dart';
import 'package:medical_app/core/routes/routes.dart';
import 'package:medical_app/core/styles/app_colors.dart';
import 'package:medical_app/core/styles/text_styles.dart';
import 'package:medical_app/core/widgets/mybodyview.dart';
import 'package:medical_app/features/doctor_home/presentation/widgets/appointment_card.dart';
import 'package:medical_app/features/patient_bookings/presentation/cubit/patient_bookings_cubit.dart';
import 'package:medical_app/features/patient_bookings/presentation/cubit/patient_bookings_state.dart';
import 'package:medical_app/features/patient_bookings/presentation/widgets/appointment_details_sheet.dart';

class PatientBookingsScreen extends StatelessWidget {
  const PatientBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkwhite,
      appBar: AppBar(
        title: Text(
          "My Bookings",
          style: TextStyles.title.copyWith(fontSize: 20),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocBuilder<PatientBookingsCubit, PatientBookingsState>(
        builder: (context, state) {
          final cubit = context.read<PatientBookingsCubit>();

          if (state is PatientBookingsLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryColor,
              ),
            );
          }

          if (state is PatientBookingsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.redcolor,
                      size: 60,
                    ),
                    const Gap(16),
                    Text(
                      "Failed to load appointments",
                      style: TextStyles.title.copyWith(fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                    const Gap(8),
                    Text(
                      state.message,
                      style: TextStyles.body1.copyWith(
                        color: AppColors.greycolor,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const Gap(20),
                    ElevatedButton(
                      onPressed: () => cubit.getPatientAppointments(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        "Retry",
                        style: TextStyles.button.copyWith(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final appointments = cubit.appointments;

          if (appointments.isEmpty) {
            return RefreshIndicator(
              color: AppColors.primaryColor,
              onRefresh: () => cubit.getPatientAppointments(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.72,
                  child: Center(
                    child: MyBodyView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 44,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.lightgrey1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: AppColors.secondaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.event_available_rounded,
                                size: 48,
                                color: AppColors.primaryColor,
                              ),
                            ),
                            const Gap(18),
                            Text(
                              "No Appointments Yet",
                              style: TextStyles.title.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const Gap(8),
                            Text(
                              "You don't have any current appointments.\nBrowse doctors and schedule your first visit.",
                              style: TextStyles.body1.copyWith(
                                color: AppColors.greycolor,
                                fontSize: 13,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const Gap(22),
                            ElevatedButton.icon(
                              onPressed: () => pushTo(context, Routes.search),
                              icon: const Icon(
                                Icons.search_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                              label: Text(
                                "Find a Doctor",
                                style: TextStyles.button.copyWith(fontSize: 14),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryColor,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: AppColors.primaryColor,
            onRefresh: () => cubit.getPatientAppointments(),
            child: MyBodyView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                itemCount: appointments.length,
                separatorBuilder: (context, index) => const Gap(12),
                itemBuilder: (context, index) {
                  final item = appointments[index];
                  return AppointmentCard(
                    appointment: item.appointment,
                    doctor: item.doctor,
                    isPatientView: true,
                    orderNumber: index + 1,
                    onTap: () => showAppointmentDetailsSheet(
                      context,
                      item,
                      index + 1,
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
