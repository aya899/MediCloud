import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/insurance_benefit_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/insurance_claim_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/cubit/insurance_cubit.dart';

class MakeClaimBody extends StatefulWidget {
  final List<InsuranceClaimModel> claims;
  const MakeClaimBody({super.key, required this.claims});

  @override
  State<MakeClaimBody> createState() => _MakeClaimBodyState();
}

class _MakeClaimBodyState extends State<MakeClaimBody> {
  // ✅ التعديل 1: نستخدم الاسم (String) كقيمة مختارة بدل الـ Object الكامل
  String? selectedBenefitName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInsuranceHeader(),
          const SizedBox(height: 25),
          const Text(
            "Select Service",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildServiceSelector(),
          const SizedBox(height: 20),
          _buildSubmitButton(),
          const SizedBox(height: 35),
          const Text(
            "My Claims History",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Expanded(
            child:
                widget.claims.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                      itemCount: widget.claims.length,
                      padding: EdgeInsets.zero,
                      itemBuilder: (context, index) {
                        return _buildClaimCard(widget.claims[index], context);
                      },
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceSelector() {
    return BlocBuilder<InsuranceCubit, InsuranceState>(
      builder: (context, state) {
        List<InsuranceBenefitModel> availableBenefits = [];
        if (state is InsuranceSuccess) {
          availableBenefits = state.benefits;
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xffF8F9FB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              hint: const Text("Select a medical service"),
              // ✅ التعديل 2: التأكد أن الاسم المختار موجود في القائمة الحالية
              value:
                  availableBenefits.any(
                        (b) => b.benefitName == selectedBenefitName,
                      )
                      ? selectedBenefitName
                      : null,
              icon: const Icon(Icons.keyboard_arrow_down, color: kPrimaryColor),
              items:
                  availableBenefits.map((benefit) {
                    return DropdownMenuItem<String>(
                      value: benefit.benefitName,
                      child: Text(
                        "${benefit.benefitName} (${benefit.annualLimit ?? 0} EGP)",
                        style: Styles.textStyle16Medium.copyWith(
                          color: Colors.black,
                        ),
                      ),
                    );
                  }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedBenefitName = value;
                });
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<InsuranceCubit, InsuranceState>(
      builder: (context, state) {
        InsuranceBenefitModel? selectedObject;

        // ✅ التعديل 3: إيجاد الـ Object الحقيقي بناءً على الاسم المختار للإرسال
        if (state is InsuranceSuccess && selectedBenefitName != null) {
          try {
            selectedObject = state.benefits.firstWhere(
              (b) => b.benefitName == selectedBenefitName,
            );
          } catch (_) {
            selectedObject = null;
          }
        }

        bool isEnabled = selectedObject != null;

        return GestureDetector(
          onTap:
              !isEnabled
                  ? null
                  : () {
                    context.read<InsuranceCubit>().submitClaim(
                      procedure: selectedObject!.benefitName,
                      cost: (selectedObject.annualLimit ?? 0).toDouble(),
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Requesting ${selectedObject.benefitName}...",
                        ),
                        backgroundColor: kPrimaryColor,
                      ),
                    );

                    setState(() {
                      selectedBenefitName = null; // ✅ تصفير الاختيار بالاسم
                    });
                  },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: isEnabled ? kPrimaryColor : Colors.grey.shade400,
              borderRadius: BorderRadius.circular(12),
              boxShadow:
                  isEnabled
                      ? [
                        BoxShadow(
                          color: kPrimaryColor.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ]
                      : [],
            ),
            child: Center(
              child: Text(
                isEnabled ? "Submit Request" : "Select Service First",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // --- باقي الويدجتس (الهيدر، الكارد، إلخ) كما هي ---

  Widget _buildInsuranceHeader() {
    return BlocBuilder<InsuranceCubit, InsuranceState>(
      builder: (context, state) {
        if (state is InsuranceSuccess && state.coverage != null) {
          final coverage = state.coverage!;
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff1C3E39), Color(0xff2A5C54)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        coverage.providerName.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.contactless,
                      color: Colors.white54,
                      size: 22,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    coverage.insuranceNumber,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "PLAN TYPE",
                          style: TextStyle(color: Colors.white54, fontSize: 9),
                        ),
                        Text(
                          coverage.planType,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.tealAccent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        "ACTIVE",
                        style: TextStyle(
                          color: Colors.tealAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildClaimCard(InsuranceClaimModel claim, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xffF8F9FB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  claim.procedureName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  "${claim.estimatedCost} EGP",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),
          _buildStatusChip(claim.approvalStatus),
          if (claim.approvalStatus == 'pending')
            IconButton(
              icon: const Icon(
                Icons.cancel_outlined,
                color: Colors.redAccent,
                size: 20,
              ),
              onPressed:
                  () =>
                      context.read<InsuranceCubit>().cancelClaim(claim.claimId),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color =
        status == 'approved'
            ? Colors.green
            : (status == 'rejected' ? Colors.red : Colors.orange);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_edu, size: 50, color: Colors.grey.shade300),
          const SizedBox(height: 10),
          Text("No claims yet.", style: TextStyle(color: Colors.grey.shade400)),
        ],
      ),
    );
  }
}
