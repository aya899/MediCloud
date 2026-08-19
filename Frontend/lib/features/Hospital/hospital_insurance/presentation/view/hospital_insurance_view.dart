import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_standard_tab_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import '../view_model/hospital_insurance_cubit.dart';
import '../widgets/insurance_claim_card.dart';
import '../../data/repos/hospital_insurance_repo.dart';

// 🚀 ضيف مسار الـ import بتاع الـ CustomStandardTabBar هنا
// import 'مسار_الملف/custom_standard_tab_bar.dart';

class HospitalInsuranceView extends StatelessWidget {
  const HospitalInsuranceView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              HospitalInsuranceCubit(HospitalInsuranceRepo())
                ..getClaims('pending'),
      child: const HospitalInsuranceViewBody(),
    );
  }
}

class HospitalInsuranceViewBody extends StatefulWidget {
  const HospitalInsuranceViewBody({super.key});

  @override
  State<HospitalInsuranceViewBody> createState() =>
      _HospitalInsuranceViewBodyState();
}

class _HospitalInsuranceViewBodyState extends State<HospitalInsuranceViewBody>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        final status = _getStatusFromIndex(_tabController.index);
        context.read<HospitalInsuranceCubit>().getClaims(status);
      }
    });
  }

  String _getStatusFromIndex(int index) {
    switch (index) {
      case 0:
        return 'pending';
      case 1:
        return 'approved';
      case 2:
        return 'rejected';
      case 3:
        return 'all';
      default:
        return 'pending';
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: const CustomInnerAppBar(title: 'Insurance Claims'),
      body: Column(
        children: [
          // 🚀 تم التعديل هنا لاستخدام الـ CustomStandardTabBar
          CustomStandardTabBar(
            controller: _tabController,
            margin: EdgeInsets.zero,
            isScrollable: true, // 🚀 عشان التابات ماتكونش مزنوقة
            tabs: const ['Pending', 'Approved', 'Rejected', 'All'],
          ),

          Expanded(
            child: BlocBuilder<HospitalInsuranceCubit, HospitalInsuranceState>(
              builder: (context, state) {
                if (state is HospitalInsuranceLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: kSecondaryColor),
                  );
                } else if (state is HospitalInsuranceFailure) {
                  return Center(
                    child: Text(
                      state.error,
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                } else if (state is HospitalInsuranceSuccess) {
                  final claims = state.claims;
                  if (claims.isEmpty) {
                    return Center(
                      child: Text(
                        'No claims found for this category',
                        style: Styles.textStyle16Bold.copyWith(
                          color: kGreyColor,
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: claims.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder:
                        (context, index) =>
                            InsuranceClaimCard(claim: claims[index]),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }
}
