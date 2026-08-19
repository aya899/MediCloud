import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view%20model/hospital_details_cubit.dart';
import 'custom_doctor_card.dart';

class CustomDoctorGrid extends StatelessWidget {
  const CustomDoctorGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HospitalDetailsCubit, HospitalDetailsState>(
      builder: (context, state) {
        if (state is HospitalDetailsLoading) return const Center(child: CircularProgressIndicator());

        if (state is DoctorsLoaded) {
          if (state.filteredDoctors.isEmpty) {
            return const Center(child: Text('No doctors available for this hospital yet.', style: TextStyle(color: Colors.grey, fontSize: 16)));
          }
          return GridView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            physics: const BouncingScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.75,
            ),
            itemCount: state.filteredDoctors.length,
            itemBuilder: (context, index) {
              final doctor = state.filteredDoctors[index];
              return CustomDoctorCard(
                doctor: doctor,
                onTap: () => GoRouter.of(context).push(AppRouter.kDoctorDetailsView, extra: doctor),
              );
            },
          );
        }

        if (state is HospitalDetailsError) return Center(child: Text('Error: ${state.message}'));
        return const SizedBox();
      },
    );
  }
}