import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/cubit/admitted_patietns_test_results_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/cubit/admitted_patietns_test_results_state.dart';
import 'package:url_launcher/url_launcher.dart'; // ✅ لازم تعمل import لـ url_launcher

class TestResultsItemView extends StatelessWidget {
  const TestResultsItemView({super.key});

  // وظيفة فتح الـ PDF URL
  Future<void> _openPdf(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);

    try {
      // استخدم mode: LaunchMode.externalApplication لضمان فتح المتصفح الخارجي
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint("Could not launch $url, error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F9FB),
      body: BlocBuilder<
        AdmittedPatientLabResultsCubit,
        AdmittedPatientLabResultsState
      >(
        builder: (context, state) {
          if (state is LabResultsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is LabResultsFailure) {
            return Center(child: Text(state.errMessage));
          } else if (state is LabResultsSuccess) {
            if (state.results.isEmpty) {
              return const Center(child: Text("No Lab Results Found"));
            }

            return ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 20.0,
              ),
              itemCount: state.results.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final result = state.results[index];

                return Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Icon
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xff415FA6).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.science_outlined,
                          color: Color(0xff415FA6),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Test Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              result['testName'] ?? 'Unknown Test',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xff1A1C1E),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Date: ${result['testedAt']?.split('T')[0] ?? 'N/A'}",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xff7A7E83),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // ✅ View Button (مكان الـ Normal/High)
                      ElevatedButton(
                        onPressed:
                            () => _openPdf(result['pdfUrl']), // نداء الـ URL
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff415FA6),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                        ),
                        child: const Text(
                          "View",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
