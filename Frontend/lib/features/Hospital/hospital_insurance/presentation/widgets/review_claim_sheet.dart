import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import '../../data/models/insurance_claim_model.dart';
import '../view_model/hospital_insurance_cubit.dart';

class ReviewClaimSheet extends StatefulWidget {
  final InsuranceClaimModel claim;
  final BuildContext originalContext;

  const ReviewClaimSheet({super.key, required this.claim, required this.originalContext});

  @override
  State<ReviewClaimSheet> createState() => _ReviewClaimSheetState();
}

class _ReviewClaimSheetState extends State<ReviewClaimSheet> {
  bool _isRejecting = false;
  final TextEditingController _reasonController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.only(
        top: 24,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Claim Details', style: Styles.textStyle18Bold.copyWith(color: kDarkTextColor)),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: kGreyColor),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _DetailItem(label: 'Patient Name', value: widget.claim.patientName),
            _DetailItem(label: 'Insurance Num', value: widget.claim.insuranceNumber),
            _DetailItem(label: 'Plan Type', value: widget.claim.planType),
            _DetailItem(label: 'Procedure', value: widget.claim.procedureName),
            _DetailItem(label: 'Est. Cost', value: '${widget.claim.estimatedCost} EGP'),
            if (widget.claim.reasonCode != null)
              _DetailItem(label: 'Previous Reason', value: widget.claim.reasonCode!),
            
            const SizedBox(height: 24),

            if (widget.claim.approvalStatus.toLowerCase() == 'pending') ...[
              if (_isRejecting) ...[
                Text('Rejection Reason', style: Styles.textStyle14Bold.copyWith(color: kDarkTextColor)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _reasonController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Enter reason for rejection...',
                    filled: true,
                    fillColor: kBackgroundColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please provide a reason for rejection';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
              ],

              BlocBuilder<HospitalInsuranceCubit, HospitalInsuranceState>(
                bloc: widget.originalContext.read<HospitalInsuranceCubit>(),
                builder: (context, state) {
                  final isLoading = state is HospitalInsuranceActionLoading;
                  
                  return Row(
                    children: [
                      if (!_isRejecting) ...[
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isLoading ? null : () {
                               widget.originalContext.read<HospitalInsuranceCubit>().submitReview(
                                 claimId: widget.claim.claimId,
                                 decision: 'approved',
                               );
                               Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: isLoading 
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('Approve Claim', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: ElevatedButton(
                          onPressed: isLoading ? null : () {
                            if (!_isRejecting) {
                              setState(() => _isRejecting = true);
                            } else {
                              if (_formKey.currentState!.validate()) {
                                widget.originalContext.read<HospitalInsuranceCubit>().submitReview(
                                  claimId: widget.claim.claimId,
                                  decision: 'rejected',
                                  reason: _reasonController.text,
                                );
                                Navigator.pop(context);
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kErrorColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isLoading 
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : Text(_isRejecting ? 'Confirm Rejection' : 'Reject Claim', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ] else 
              SizedBox(
                width: double.infinity,
                child: Text(
                  'This claim has already been ${widget.claim.approvalStatus.toLowerCase()}.',
                  textAlign: TextAlign.center,
                  style: Styles.textStyle14.copyWith(color: kGreyColor, fontStyle: FontStyle.italic),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String label;
  final String? value;
  const _DetailItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Styles.textStyle12.copyWith(color: kGreyColor)),
          Text(
            value ?? 'N/A', 
            style: Styles.textStyle14Bold.copyWith(color: kDarkTextColor),
          ),
        ],
      ),
    );
  }
}
