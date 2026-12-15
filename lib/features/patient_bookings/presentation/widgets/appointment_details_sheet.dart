import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:medical_app/core/constants/app_assets.dart';
import 'package:medical_app/core/functions/navigations.dart';
import 'package:medical_app/core/routes/routes.dart';
import 'package:medical_app/core/styles/app_colors.dart';
import 'package:medical_app/core/styles/text_styles.dart';
import 'package:medical_app/core/widgets/main_button.dart';
import 'package:medical_app/features/patient_bookings/data/models/patient_appointment_item.dart';

void showAppointmentDetailsSheet(
  BuildContext context,
  PatientAppointmentItem item,
  int orderNumber,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => _AppointmentDetailsSheet(
      item: item,
      orderNumber: orderNumber,
    ),
  );
}

class _AppointmentDetailsSheet extends StatelessWidget {
  final PatientAppointmentItem item;
  final int orderNumber;

  const _AppointmentDetailsSheet({
    required this.item,
    required this.orderNumber,
  });

  String _formatCreatedAt(String? raw) {
    if (raw == null || raw.isEmpty) return 'N/A';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final appointment = item.appointment;
    final doctor = item.doctor;

    final statusColor = appointment.isConfirmed
        ? AppColors.primaryColor
        : (appointment.isPending ? AppColors.orangecolor : AppColors.redcolor);

    return Container(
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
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

              // Sheet Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Appointment Details",
                    style: TextStyles.title.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      appointment.status?.toUpperCase() ?? "UNKNOWN",
                      style: TextStyles.caption2.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(16),

              // Fetched Doctor Info Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.darkwhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.lightgrey1),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 60,
                        height: 60,
                        color: AppColors.secondaryColor,
                        child: doctor?.imageurl != null &&
                                doctor!.imageurl!.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: doctor.imageurl!,
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) => Image.asset(
                                  AppAssets.profile,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Image.asset(
                                AppAssets.profile,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                    const Gap(14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.doctorName,
                            style: TextStyles.title.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Gap(3),
                          Text(
                            doctor?.specialization?.isNotEmpty == true
                                ? doctor!.specialization!
                                : (doctor?.department ?? "Specialist"),
                            style: TextStyles.body1.copyWith(
                              fontSize: 13,
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (doctor?.averagerating != null ||
                              doctor?.price != null) ...[
                            const Gap(4),
                            Wrap(
                              spacing: 12,
                              children: [
                                if (doctor?.averagerating != null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        color: Colors.amber,
                                        size: 15,
                                      ),
                                      const Gap(3),
                                      Text(
                                        doctor!.averagerating!
                                            .toStringAsFixed(1),
                                        style: TextStyles.caption2.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.blackColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                if (doctor?.price != null)
                                  Text(
                                    "${doctor!.price} EGP",
                                    style: TextStyles.caption2.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.bodycolor,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(16),

              // Appointment Info Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.lightgrey1),
                ),
                child: Column(
                  children: [
                    _InfoRow(
                      icon: Icons.confirmation_number_outlined,
                      label: "Appointment",
                      value: appointment.id != null
                          ? "#${appointment.id}"
                          : "#$orderNumber",
                    ),
                    const Divider(height: 18, color: AppColors.lightgrey1),
                    _InfoRow(
                      icon: Icons.calendar_today_rounded,
                      label: "Date",
                      value: appointment.formattedDate.isNotEmpty
                          ? appointment.formattedDate
                          : 'N/A',
                    ),
                    if (appointment.formattedTime.isNotEmpty) ...[
                      const Divider(height: 18, color: AppColors.lightgrey1),
                      _InfoRow(
                        icon: Icons.access_time_rounded,
                        label: "Time",
                        value: appointment.formattedTime,
                      ),
                    ],
                    if (doctor?.department != null &&
                        doctor!.department!.isNotEmpty) ...[
                      const Divider(height: 18, color: AppColors.lightgrey1),
                      _InfoRow(
                        icon: Icons.local_hospital_outlined,
                        label: "Department",
                        value: doctor.department!,
                      ),
                    ],
                    if (doctor?.phone != null && doctor!.phone!.isNotEmpty) ...[
                      const Divider(height: 18, color: AppColors.lightgrey1),
                      _InfoRow(
                        icon: Icons.phone_outlined,
                        label: "Clinic Phone",
                        value: doctor.phone!,
                      ),
                    ],
                    const Divider(height: 18, color: AppColors.lightgrey1),
                    _InfoRow(
                      icon: Icons.history_rounded,
                      label: "Booked On",
                      value: _formatCreatedAt(appointment.createdat),
                    ),
                    if (appointment.notes != null &&
                        appointment.notes!.trim().isNotEmpty) ...[
                      const Divider(height: 18, color: AppColors.lightgrey1),
                      _InfoRow(
                        icon: Icons.notes_rounded,
                        label: "Notes",
                        value: appointment.notes!,
                      ),
                    ],
                  ],
                ),
              ),
              const Gap(20),

              if (appointment.doctorid != null)
                MainButton(
                  title: "View Doctor Profile",
                  onTap: () {
                    Navigator.pop(context);
                    pushTo(
                      context,
                      Routes.doctorDetails,
                      extra: appointment.doctorid.toString(),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppColors.primaryColor),
        const Gap(10),
        Text(
          label,
          style: TextStyles.body1.copyWith(
            fontSize: 13,
            color: AppColors.greycolor,
          ),
        ),
        const Gap(12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyles.body1.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.blackColor,
            ),
          ),
        ),
      ],
    );
  }
}
