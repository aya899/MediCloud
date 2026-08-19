import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/data/data_model/lab_test_type_model.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/presentation/manager/upload_lab_result_cubit/upload_lab_result_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/upload_section.dart';

class UploadingReportView extends StatefulWidget {
  final String patientId;

  const UploadingReportView({super.key, required this.patientId});

  @override
  State<UploadingReportView> createState() => _UploadingReportViewState();
}

class _UploadingReportViewState extends State<UploadingReportView> {
  LabTestTypeModel? selectedType;

  @override
  void initState() {
    super.initState();
    context.read<UploadLabResultCubit>().fetchTestTypes();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UploadLabResultCubit, UploadLabResultState>(
      listener: (context, state) {
        if (state is UploadSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Report uploaded successfully!"),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else if (state is UploadFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<UploadLabResultCubit>();
        
        return Scaffold(
          backgroundColor: const Color(0xffF8F9FB),
          body: Stack(
            children: [
              Column(
                children: [
                  const CustomAppBar(title: "Send Report", textColor: kSecondaryColor),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 33),
                      child: Column(
                        children: [
                          const SizedBox(height: 60),

                          // Lab Test Type Dropdown
                          DropdownButtonFormField<LabTestTypeModel>(
                            decoration: InputDecoration(
                              labelText: "Lab Test Type",
                              labelStyle: const TextStyle(color: kSecondaryColor),
                              filled: true,
                              fillColor: const Color(0xffccd3e3),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            value: selectedType,
                            items: cubit.testTypes.map((type) {
                              return DropdownMenuItem(
                                value: type,
                                child: Text(type.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedType = value;
                              });
                            },
                          ),

                          const SizedBox(height: 20),

                          // Description/Details (Kept as requested even if not used in RPC currently)
                          TextField(
                            maxLines: 1,
                            decoration: InputDecoration(
                              hintText: "Details",
                              filled: true,
                              fillColor: const Color(0xffccd3e3),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // PDF Upload Section
                          GestureDetector(
                            onTap: () => cubit.pickPDF(),
                            child: const UploadSection(color: Color(0xffccd3e3)),
                          ),

                          const SizedBox(height: 12),

                          // Selected File Status
                          if (cubit.selectedFileName != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      cubit.selectedFileName!,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: kSecondaryColor,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 40),

                          // Submit Button
                          SizedBox(
                            width: 140,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: state is UploadingResult
                                  ? null
                                  : () {
                                      cubit.uploadResult(
                                        patientId: widget.patientId,
                                        testType: selectedType,
                                      );
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kSecondaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: state is UploadingResult
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      "Submit",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (state is UploadingResult)
                Container(
                  color: Colors.black12,
                  child: const Center(
                    child: CircularProgressIndicator(color: kSecondaryColor),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
