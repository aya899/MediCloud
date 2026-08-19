import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/lab_result_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/care_plan_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/rebo/doctor_patients_repo.dart';

/// Bottom sheet displaying "Lab Results" and "Care Plans" tabs for a patient.
class PatientHistorySheet extends StatelessWidget {
  final String patientId;

  const PatientHistorySheet({super.key, required this.patientId});

  /// Helper to show this sheet from any context.
  static void show(BuildContext context, {required String patientId}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PatientHistorySheet(patientId: patientId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Patient History',
              style: Styles.textStyle20Bold.copyWith(color: kDarkTextColor),
            ),
            const SizedBox(height: 16),

            // Tab bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xffF0F3FA),
                  borderRadius: AppDecorations.borderRadius30,
                ),
                child: TabBar(
                  indicator: BoxDecoration(
                    color: kSecondaryColor,
                    borderRadius: AppDecorations.borderRadius30,
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: kWhiteColor,
                  unselectedLabelColor: kSecondaryColor,
                  labelStyle: Styles.textStyle12.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: 'Lab Results'),
                    Tab(text: 'Care Plans'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Tab views
            Expanded(
              child: TabBarView(
                children: [
                  _LabResultsTab(patientId: patientId),
                  _CarePlansTab(patientId: patientId),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────── Lab Results Tab ────────────────────

class _LabResultsTab extends StatefulWidget {
  final String patientId;
  const _LabResultsTab({required this.patientId});

  @override
  State<_LabResultsTab> createState() => _LabResultsTabState();
}

class _LabResultsTabState extends State<_LabResultsTab> {
  final DoctorPatientsRepo _repo = DoctorPatientsRepo();
  List<LabResultModel> _results = [];
  bool _isLoading = true;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    try {
      final response = await _repo.getLabResults(
        patientId: widget.patientId,
        limit: 50,
      );
      if (mounted) {
        setState(() {
          _results = response.results;
          _total = response.total;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: kSecondaryColor),
      );
    }
    if (_results.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.science_outlined, size: 48, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              'No lab results yet',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Text(
            '$_total result${_total == 1 ? '' : 's'}',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _results.length,
            itemBuilder: (context, index) {
              final r = _results[index];
              return _LabResultCard(result: r);
            },
          ),
        ),
      ],
    );
  }
}

class _LabResultCard extends StatelessWidget {
  final LabResultModel result;
  const _LabResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kBackgroundColor,
        borderRadius: AppDecorations.borderRadius16,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: kPrimaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.science_rounded,
              color: kPrimaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.testName,
                  style: Styles.textStyle14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: kDarkTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${result.category}  ·  ${result.testedAt.split('T').first}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
                if (result.hospital != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      result.hospital!.name,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (result.pdfUrl.isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.picture_as_pdf_rounded,
                color: kSecondaryColor,
              ),
              tooltip: 'View PDF',
              onPressed: () {
                context.push(
                  AppRouter.kCustomPdfView,
                  extra: {'pdfUrl': result.pdfUrl, 'title': 'Test Result Document'},
                );
              },
            ),
        ],
      ),
    );
  }
}

// ──────────────────── Care Plans Tab ────────────────────

class _CarePlansTab extends StatefulWidget {
  final String patientId;
  const _CarePlansTab({required this.patientId});

  @override
  State<_CarePlansTab> createState() => _CarePlansTabState();
}

class _CarePlansTabState extends State<_CarePlansTab> {
  final DoctorPatientsRepo _repo = DoctorPatientsRepo();
  List<CarePlanModel> _plans = [];
  bool _isLoading = true;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    try {
      final response = await _repo.getCarePlans(
        patientId: widget.patientId,
        limit: 50,
      );
      if (mounted) {
        setState(() {
          _plans = response.plans;
          _total = response.total;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: kSecondaryColor),
      );
    }
    if (_plans.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.description_outlined,
              size: 48,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 12),
            Text(
              'No care plans yet',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Text(
            '$_total plan${_total == 1 ? '' : 's'}',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _plans.length,
            itemBuilder: (context, index) {
              final plan = _plans[index];
              return _CarePlanCard(plan: plan);
            },
          ),
        ),
      ],
    );
  }
}

class _CarePlanCard extends StatelessWidget {
  final CarePlanModel plan;
  const _CarePlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kBackgroundColor,
        borderRadius: AppDecorations.borderRadius16,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: kSecondaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.description_rounded,
              color: kSecondaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Care Plan',
                  style: Styles.textStyle14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: kDarkTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                if (plan.doctor != null)
                  Text(
                    plan.doctor!.fullName,
                    style: TextStyle(
                      fontSize: 12,
                      color: kSecondaryColor.withOpacity(0.7),
                    ),
                  ),
                Text(
                  plan.createdAt.split('T').first,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
          if (plan.pdfUrl.isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.picture_as_pdf_rounded,
                color: kSecondaryColor,
              ),
              tooltip: 'View PDF',
              onPressed: () {
                context.push(AppRouter.kCustomPdfView, extra: {'pdfUrl': plan.pdfUrl, 'title': 'Care Plan Document'});
              },
            ),
        ],
      ),
    );
  }
}
