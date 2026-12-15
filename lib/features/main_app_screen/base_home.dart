import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_app/core/constants/app_assets.dart';
import 'package:medical_app/core/styles/app_colors.dart';
import 'package:medical_app/core/widgets/svg_pic.dart';
import 'package:medical_app/core/services/local/shared_pref.dart';
import 'package:medical_app/features/doctor_home/presentation/cubit/doctor_home_cubit.dart';
import 'package:medical_app/features/doctor_home/presentation/page/doctor_home_screen.dart';
import 'package:medical_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:medical_app/features/home/presentation/page/home_screen.dart';
import 'package:medical_app/features/patient_bookings/presentation/cubit/patient_bookings_cubit.dart';
import 'package:medical_app/features/patient_bookings/presentation/page/patient_bookings_screen.dart';
import 'package:medical_app/features/settings/presentation/page/settings_screen.dart';

class BaseHome extends StatefulWidget {
  const BaseHome({super.key, this.currentIndex});
  final int? currentIndex;
  @override
  State<StatefulWidget> createState() {
    return _BaseHomeState();
  }
}

class _BaseHomeState extends State<BaseHome> {
  @override
  void initState() {
    super.initState();
    selectedIndex = widget.currentIndex ?? 0;
  }

  int selectedIndex = 0;

  List<Widget> get screens {
    final isDoctor =
        SharedPref.getuserinfo()?.role?.toLowerCase() == 'doctor';

    return [
      isDoctor
          ? BlocProvider<DoctorHomeCubit>(
              create: (context) => DoctorHomeCubit(),
              child: const DoctorHomeScreen(),
            )
          : Center(
              child: BlocProvider<HomeCubit>(
                create: (BuildContext context) =>
                    HomeCubit()..getPopularDoctors(),
                child: HomeScreen(),
              ),
            ),
      BlocProvider<PatientBookingsCubit>(
        create: (context) => PatientBookingsCubit()..getPatientAppointments(),
        child: const PatientBookingsScreen(),
      ),
      const Center(child: Text("message")),
      const SettingsScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: navBar(),
        ),
      ),
    );
  }

  BottomNavigationBar navBar() {
    return BottomNavigationBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      currentIndex: selectedIndex,
      selectedItemColor: AppColors.primaryColor,
      unselectedItemColor: AppColors.navicon,
      onTap: (index) {
        setState(() {
          selectedIndex = index;
        });
      },
      items: [
        BottomNavigationBarItem(
          icon: SvgPic(assetName: AppAssets.home, color: AppColors.navicon),
          activeIcon: SvgPic(
            assetName: AppAssets.home,
            color: AppColors.primaryColor,
          ),
          label: "Home",
        ),
        BottomNavigationBarItem(
          icon: SvgPic(assetName: AppAssets.book, color: AppColors.navicon),
          activeIcon: SvgPic(
            assetName: AppAssets.book,
            color: AppColors.primaryColor,
          ),
          label: "Bookings",
        ),
        BottomNavigationBarItem(
          icon: SvgPic(assetName: AppAssets.message, color: AppColors.navicon),
          activeIcon: SvgPic(
            assetName: AppAssets.message,
            color: AppColors.primaryColor,
          ),
          label: "Messages",
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.more_horiz_rounded, color: AppColors.navicon, size: 26),
          activeIcon: Icon(Icons.more_horiz_rounded, color: AppColors.primaryColor, size: 26),
          label: "More",
        ),
      ],
    );
  }
}
