import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view%20model/hospital_details_cubit.dart';

// Import Cubit, State, and Model
import 'explore_hospital_card.dart';

class ExploreHospitalsGrid extends StatelessWidget {
  const ExploreHospitalsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    // We wrap the BlocBuilder in an Expanded so it takes the remaining space in the Column
    return Expanded(
      child: BlocBuilder<HospitalDetailsCubit, HospitalDetailsState>(
        builder: (context, state) {
          
          // 1. Loading State
          if (state is HospitalDetailsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Data Loaded Successfully
          if (state is HospitalsLoaded) {
            if (state.filteredHospitals.isEmpty) {
              return const Center(child: Text('No hospitals available.'));
            }

            return GridView.builder(
              padding: const EdgeInsets.only(top: 16, bottom: 16),
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.85,
              ),
              itemCount: state.filteredHospitals.length, // Dynamic Count
              itemBuilder: (context, index) {
                final hospital = state.filteredHospitals[index]; // Get current hospital

                return ExploreHospitalCard(
                  hospital: hospital, // Pass the hospital data to the card
                  onTap: () {
                    // Navigate to details (later we will pass the hospital ID here)
                   GoRouter.of(context).push(
                      AppRouter.kHospitalDetailsView,
                      extra: hospital, // السطر ده هو اللي هيشيل الشاشة الحمراء!
                    );
                  },
                );
              },
            );
          }

          // 3. Error State
          if (state is HospitalDetailsError) {
            return Center(child: Text('Error: ${state.message}', style: const TextStyle(color: Colors.red)));
          }

          return const SizedBox(); // Default empty state
        },
      ),
    );
  }
}