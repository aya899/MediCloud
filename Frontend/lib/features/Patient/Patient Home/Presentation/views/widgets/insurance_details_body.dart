import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/insurance_benefit_model.dart';

class InsuranceDetailsBody extends StatelessWidget {
  final List<InsuranceBenefitModel> benefits;
  const InsuranceDetailsBody({super.key, required this.benefits});

  @override
  Widget build(BuildContext context) {
    if (benefits.isEmpty) {
      return const Center(child: Text("No benefits found for your plan."));
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      itemCount: benefits.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final benefit = benefits[index];
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              collapsedBackgroundColor: Colors.white,
              backgroundColor: const Color(0xffe1edeb),
              title: Text(
                benefit.benefitName,
                style: Styles.textStyle18Medium.copyWith(color: Colors.black),
              ),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Color(0xffE0E0E0))),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Category: ${benefit.benefitCategory}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text("Coverage: ${benefit.coveragePercentage}%"),
                      Text("Limit: ${benefit.annualLimit ?? 'Unlimited'} EGP"),
                      if (benefit.requiresPreauthorization)
                        const Padding(
                          padding: EdgeInsets.only(top: 8.0),
                          child: Text(
                            "⚠️ Requires Pre-authorization",
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
