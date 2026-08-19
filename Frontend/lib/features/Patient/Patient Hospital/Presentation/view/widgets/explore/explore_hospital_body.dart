import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Patient/Patient Hospital/Presentation/view model/hospital_details_cubit.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_search_bar.dart';
import 'package:medi_cloud_app/constant.dart';

// Import the grid file
import 'explore_hospitals_grid.dart';

class ExploreHospitalBody extends StatelessWidget {
  const ExploreHospitalBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- 1. App Bar ---
        const CustomAppBar(
          title: 'Hospitals',
          iconColor: kShadePrimaryColor,
          textColor: kShadePrimaryColor,
        ),

        // --- 2. Body Content (Search + Grid) ---
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                CustomSearchBar(
                  hintText: 'Search for hospital...',
                  onChanged: (value) {
                    context.read<HospitalDetailsCubit>().searchHospitals(value);
                  },
                ),
                
                const SizedBox(height: 16), // Added a little space between search and grid
                
                // The Grid that contains the BlocBuilder
                const ExploreHospitalsGrid(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}