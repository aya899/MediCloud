import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/cubit/hospital_doctor_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view/widgets/hospital_doctor_card.dart';

class HospitalDoctorsView extends StatelessWidget {
  const HospitalDoctorsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HospitalDoctorCubit()..fetchHospitalDoctors(),
      child: Scaffold(
        appBar: const CustomInnerAppBar(
          title: "Hospital Doctors",
          showBackButton: false,
        ),
        body: Column(
          children: [
            // ممكن نزيد TextField هنا للبحث مستقبلاً باستخدام fetchDoctors(search: value)
            Expanded(
              child: BlocBuilder<HospitalDoctorCubit, HospitalDoctorState>(
                builder: (context, state) {
                  if (state is HospitalDoctorLoading) {
                    return const Center(child: CircularProgressIndicator(color: kPrimaryColor));
                  } else if (state is HospitalDoctorSuccess) {
                    if (state.doctors.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.medical_services_outlined, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text("No Doctors Found", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
                            const SizedBox(height: 8),
                            Text("There are currently no doctors associated.", style: TextStyle(color: Colors.grey.shade500)),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: state.doctors.length,
                      itemBuilder: (context, index) {
                        final doctor = state.doctors[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: HospitalDoctorCard(
                            doctor: doctor,
                            actionWidget: InkWell(
                              onTap:
                                  () => GoRouter.of(context).push(
                                    AppRouter.kHospitalDoctorDetailsScreenView,
                                    extra: doctor,
                                  ),
                              child: _buildViewButton(), // الزرار الأزرق بتاعك
                            ),
                          ),
                        );
                      },
                    );
                  } else if (state is HospitalDoctorFailure) {
                    return Center(child: Text(state.errMessage));
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewButton() {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xff415FA6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        "View",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
