import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/patient_main_screen.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/doctor_profile_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Requests/Presentation/view/new_patient_details_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Requests/Presentation/view/new_patient_list_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/doctor_home_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/widgets/doctor_main_screen.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Shared%20Insights/cubit/doctor_shared_insights_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Shared%20Insights/presentation/view/doctor_shared_inshights_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Shared%20Insights/presentation/view/doctor_shared_report_details_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospital_doctor_profile_model.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view/hospital_doctor_details_screen_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view/hospital_doctor_patient_profile_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Home/presentation/view/medical_reports_request_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/cubit/admitted_patient_insurance_details_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/cubit/admitted_patient_profile_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/widgets/doctor_info_details_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/data/repo/join_requests_repo.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/presentation/view_model/join_requests_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/presentation/view/pending_request_profile_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/hospital_patient_profile_screen_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/insurance_details_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/presentation/view/patient_joining_request_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Home/presentation/view/hosptial_home_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Home/presentation/view/widgets/hospital_main_screen.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/presentation/view%20models/views/doctor_login_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/presentation/view%20models/views/doctor_signup_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor Guidelines/Presentation/view/guide_lines_details_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor Patients/Presentation/view/my_patients_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view/patient_doctor_profile_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view/patient_doctor_insight_verify_pin_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view/patient_doctor_insight_main_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/heart_insights_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/symptoms_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/session_history_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/my_patients_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/patient_profile_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/patient_access_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/rebo/doctor_patients_repo.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Auth/presentation/view%20models/views/hospital_login_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/presentation/view/uploading_report_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Shared%20Insights/cubit/hospital_shared_insights_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Shared%20Insights/presentation/view/hospital_shared_insights_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Shared%20Insights/presentation/view/hospital_shared_report_details_view.dart';
import 'package:medi_cloud_app/features/Manager/presentation/views/manager_main_screen_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/patient_SignUp_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/patient_login_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/success_registration_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Dashboard/Presentation/view/patient_dashboard_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/models/doctor_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/repos/doctor_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Presentation/view%20model/doctor_profile_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Presentation/view/doctor_details_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Presentation/view/explore_doctors_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Presentation/view/success_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/help_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/ministry_of_health_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/patient_home_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/patient_insurance_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/patient_profile_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/cardiac_test_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/submit_doctor_syndicate_claim.dart';
import 'package:medi_cloud_app/features/Patient/Patient Home/Presentation/views/widgets/success_claim_screen_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient Home/Presentation/views/world_health_organization_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient Home/Presentation/view_model/patient_home_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient Hospital/Data/models/hospital_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/cubit/insurance_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/cubit/who_content_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view%20model/hospital_details_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/explore_hospital_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/hospital_details_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/my_hospital_dashboard_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/request_report_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/success_hospital_join_view.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_pdf_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Live%20Vitals/Presentation/view/live_vitals_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Live%20Vitals/Presentation/view/security_pin_view.dart';
import 'package:medi_cloud_app/Core/notifications/patient/Presentation/view/notification_view.dart';
import 'package:medi_cloud_app/Core/notifications/hospital/presentation/view/hospital_notification_view.dart';
import 'package:medi_cloud_app/Core/notifications/doctor/presentation/view/doctor_notification_view.dart';
import 'package:medi_cloud_app/features/reports/presentation/view/reports_categories_screen.dart';
import 'package:medi_cloud_app/features/reports/presentation/view/report_history_screen.dart';
import 'package:medi_cloud_app/features/reports/data/models/system_report_model.dart';
import 'package:medi_cloud_app/features/reports/presentation/view_model/system_reports_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/views/my_requests_view.dart';
import 'package:medi_cloud_app/features/Main/Role%20Selection/presentation/views/role_selection_view.dart';
import 'package:medi_cloud_app/features/Main/SplashScreen/presentation/views/SplashView.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/repos/hospital_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/care_plan_detail_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/data/repo/hospital_lab_repo_impl.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/presentation/manager/hospital_patients_cubit/hospital_patients_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/presentation/manager/upload_lab_result_cubit/upload_lab_result_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/presentation/view/hospital_patients_list_view.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_alerts/presentation/view/doctor_session_details_view.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_alerts/data/models/doctor_alert_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Live%20Vitals/Presentation/view_model/security_pin_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Live%20Vitals/Data/repos/security_pin_repo.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_alerts/presentation/view/doctor_alerts_view.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_decisions_history/presentation/view/doctor_decisions_view.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_care_plans_history/presentation/view/doctor_care_plans_view.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_requests_history/presentation/view/doctor_requests_view.dart';
import 'package:medi_cloud_app/features/Hospital/hospital_insurance/presentation/view/hospital_insurance_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Shared%20Insights/presentataion/view/qr_display_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Shared%20Insights/presentataion/view/qr_validation_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Shared%20Insights/presentataion/view/shared_insights_inbox_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Shared%20Insights/presentataion/view/shared_reports_details_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Wearable%20Device/presentation/views/wearable_device_status_view.dart';
import 'package:medi_cloud_app/features/Patient/tracking/data/repos/tracking_repo.dart';
import 'package:medi_cloud_app/features/Patient/tracking/presentation/manager/tracking_cubit.dart';
import 'package:medi_cloud_app/features/Patient/tracking/presentation/views/tracking_view.dart';

abstract class AppRouter {
  static const kSplashView = '/';
  static const kRoleSelectionView = '/roleSelection';
  static const kPatientHomeView = '/patientHomeView';
  static const kDoctorSessionActionView = '/doctorSessionDetails';
  static const kPatientDashboardView = '/patientDashboardView';
  static const kDoctorAuthView = '/doctorAuthView';
  static const kDoctorSignUpView = '/doctorSignUpView';
  static const kHospitalAuthView = '/hospitalAuthView';
  static const kPatientLoginView = '/patientLoginView';
  static const kPatientSignUpView = '/patientSignUpView';
  static const kSuccessRegistrationView = '/successRegistrationView';
  static const kExploreDoctorsView = '/exploreDoctorsView';
  static const kDoctorDetailsView = '/doctorDetailsView';
  static const kSuccessDocComfView = '/successDocComfView';
  static const kPatientMainScreen = '/patientMainScreen';
  static const kSuccessHospitalJoinView = '/successHospitalJoinView';
  static const kExploreHospitalView = '/exploreHospitalView';
  static const kHospitalDetailsView = '/hospitalDetailsView';
  static const kMyHospitalDashboardView = '/myHospitalDashboardView';
  static const kRequestReportView = '/requestReportView';
  static const kCustomPdfView = '/customPdfView';
  static const kLiveVitalsView = '/liveVitalsView';
  static const kPatientProfileView = '/patientProfileView';
  static const kInsuranceView = '/insuranceView';
  static const kCardiacTestView = '/cardiacTestView';
  static const kSuccessClaimScreenView = '/successClaimScreenView';
  static const kSubmitDoctorSyndicateClaim = '/submitDoctorSyndicateClaim';
  static const kReportsCategoriesScreen = '/reportsCategoriesScreen';
  static const kReportHistoryScreen = '/reportHistoryScreen';
  static const kSecurityPinView = '/securityPinView';
  static const kNotificationView = '/notificationView';
  static const kHospitalNotificationView = '/hospitalNotificationView';
  static const kDoctorNotificationView = '/doctorNotificationView';
  static const kMinistryOfHealthView = '/ministryOfHealthView';
  static const kArticleDetailsView = '/articleDetailsView';
  static const kWorldHealthOrganizationView = '/worldHealthOrganizationView';
  static const kDoctorHomeView = '/doctorHomeView';
  static const kDoctorMainScreen = '/doctorMainScreen';
  static const kNewPatientFollowUpRequestMainScreen = '/newPatientMainScreen';
  static const kNewPatientFollowUpRequestDetailsView =
      '/newPatientFollowUpRequestDetailsView';
  static const kGuidelinesDetailsView = '/guidelinesDetailsView';
  static const kDoctorProfileView = '/doctorProfileView';
  static const kMyRequestsView = '/MyRequestsView';
  static const kHospitalHomeView = '/hospitalHomeView';
  static const kHospitalMainScreenView = '/hospitalMainScreenView';
  static const kPatientJoiningRequestView = '/patientJoiningRequestView';
  // Hospital-side routes (from main)
  static const kHospitalPatientProfileScreen = '/hospitalPatientProfileScreen';
  static const kInsuranceDetailsView = '/insuranceDetailsView';
  static const kDoctorInfoDetailsView = '/doctorInfoDetailsView';
  static const kUploadingReportView = '/uploadingReportView';
  static const kHospitalPatientsListView = '/hospitalPatientsListView';
  static const kHospitalDoctorDetailsScreenView =
      '/hospitalDoctorDetailsScreenView';
  // Doctor-Patient insight routes (our branch)
  static const kMyPatientsView = '/myPatientsView';
  static const kPatientDoctorProfileView = '/patientDoctorProfileView';
  static const kPatientDoctorInsightVerifyPinView =
      '/patientDoctorInsightVerifyPinView';
  static const kPatientDoctorInsightMainView = '/patientDoctorInsightMainView';
  static const kCarePlanDetailView = '/carePlanDetailView';
  static const kPendingRequestProfileView = '/pendingRequestProfileView';
  // Doctor feature detail routes
  static const kDoctorAlertsView = '/doctorAlertsView';
  static const kDoctorDecisionsView = '/doctorDecisionsView';
  static const kDoctorCarePlansView = '/doctorCarePlansView';
  static const kDoctorRequestsView = '/doctorRequestsView';
  static const kHospitalInsuranceView = '/hospitalInsurance';
  static const kMedicalReportRequestsView = '/medicalReportRequestsView';
  static const kHospitalDoctorPatientProfileView =
      '/hospitalDoctorPatientProfileView';
  static const kWearableDeviceStatusView = '/wearableDeviceStatusView';

  static const kTrackingView = '/track/:token';
  static const kManagerMainScreen = '/managerMainScreen';
  static const kPatientSharedInsights = '/patientSharedInsights';
  static const kSharedReportDetail = '/sharedReportDetail';
  static const kDoctorSharedInsightsView = '/doctorSharedInsightsView';
  static const kDoctorSharedReportDetailView = '/doctorSharedReportDetailView';
  static const kHospitalSharedInsightsView = '/hospitalSharedInsightsView';
  static const kHospitalSharedReportDetailView =
      '/hospitalSharedReportDetailView';
  static const kQrDisplayView = '/qrDisplayView';
  static const kReportValidationView = '/report';
  static const kHelpView = '/helpView';

  static final router = GoRouter(
    initialLocation: kSplashView, // 👈 ضيف السطر ده عشان تضمن البداية الصح
    routes: [
      GoRoute(
        path: kHospitalDetailsView,
        builder: (context, state) {
          final hospital = state.extra as HospitalModel;
          return BlocProvider(
            create:
                (context) => HospitalDetailsCubit(HospitalRepo(), DoctorRepo()),
            child: HospitalDetailsView(hospital: hospital),
          );
        },
      ),
      GoRoute(
        path: kCarePlanDetailView,
        builder: (context, state) {
          final planId = state.extra as String;
          return CarePlanDetailView(planId: planId);
        },
      ),
      GoRoute(
        path: kMyRequestsView,
        builder: (context, state) => const MyRequestsView(),
      ),
      GoRoute(
        path: AppRouter.kNotificationView,
        builder: (context, state) => const NotificationView(),
      ),
      GoRoute(
        path: AppRouter.kHospitalNotificationView,
        builder: (context, state) => const HospitalNotificationView(),
      ),
      GoRoute(
        path: AppRouter.kDoctorNotificationView,
        builder: (context, state) => const DoctorNotificationView(),
      ),
      GoRoute(
        path: kSecurityPinView,
        builder: (context, state) {
          return BlocProvider(
            create:
                (context) => SecurityPinCubit(SecurityPinRepo())..generatePin(),
            child: const SecurityPinView(),
          );
        },
      ),
      GoRoute(
        path: kReportsCategoriesScreen,
        builder: (context, state) {
          final role = state.extra as UserRole;
          return ReportsCategoriesScreen(role: role);
        },
      ),
      GoRoute(
        path: kReportHistoryScreen,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          return ReportHistoryScreen(
            title: args['title'] as String,
            reports: args['reports'] as List<SystemReportModel>,
          );
        },
      ),
      GoRoute(
        path: kLiveVitalsView,
        builder: (context, state) => const LiveVitalsView(),
      ),
      GoRoute(
        path: kPatientMainScreen,
        builder: (context, state) => const PatientMainScreen(),
      ),
      GoRoute(
        path: kSuccessHospitalJoinView,
        builder: (context, state) {
          final hospital = state.extra as HospitalModel;
          return SuccessHospitalJoinView(hospital: hospital);
        },
      ),
      GoRoute(
        path: kCustomPdfView,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return CustomPdfView(
            pdfUrl: extra['pdfUrl'] as String,
            title: extra['title'] as String,
          );
        },
      ),
      GoRoute(
        path: kRequestReportView,
        builder: (context, state) => const RequestReportView(),
      ),
      GoRoute(
        path: kMyHospitalDashboardView,
        builder: (context, state) {
          final cubit = state.extra as PatientHomeCubit;
          return BlocProvider.value(
            value: cubit,
            child: const MyHospitalDashboardView(),
          );
        },
      ),
      GoRoute(
        path: kExploreHospitalView,
        builder: (context, state) => const ExploreHospitalView(),
      ),
      GoRoute(
        path: kSplashView,
        builder: (context, state) => const Splashview(),
      ),
      GoRoute(
        path: kRoleSelectionView,
        builder: (context, state) => const RoleSelectionView(),
      ),
      GoRoute(
        path: kPatientLoginView,
        builder: (context, state) => const PatientLoginView(),
      ),
      GoRoute(
        path: kPatientSignUpView,
        builder: (context, state) => const PatientSignupView(),
      ),
      GoRoute(
        path: kPatientHomeView,
        builder: (context, state) => const PatientHomeView(),
      ),
      GoRoute(
        path: kPatientDashboardView,
        builder: (context, state) => const PatientDashboardView(),
      ),
      GoRoute(
        path: kDoctorAuthView,
        builder: (context, state) => const DoctorLoginView(),
      ),
      GoRoute(
        path: kDoctorSignUpView,
        builder: (context, state) => const DoctorSignUpView(),
      ),
      GoRoute(
        path: kHospitalAuthView,
        builder: (context, state) => const HospitalLoginView(),
      ),
      GoRoute(
        path: kSuccessRegistrationView,
        builder: (context, state) => const SuccessRegistrationView(),
      ),
      GoRoute(
        path: kExploreDoctorsView,
        builder: (context, state) {
          final hospitalId = state.extra as String?;
          return BlocProvider(
            create:
                (context) =>
                    HospitalDetailsCubit(HospitalRepo(), DoctorRepo())
                      ..getDoctorsForHospital(hospitalId),
            child: const ExploreDoctorsView(),
          );
        },
      ),
      GoRoute(
        path: kDoctorDetailsView,
        builder: (context, state) {
          DoctorModel doctor;
          PatientHomeCubit? homeCubit;

          if (state.extra is Map<String, dynamic>) {
            final args = state.extra as Map<String, dynamic>;
            doctor = args['doctor'] as DoctorModel;
            homeCubit = args['homeCubit'] as PatientHomeCubit?;
          } else {
            doctor = state.extra as DoctorModel;
          }

          // Only DoctorProfileCubit is route-scoped.
          // RequestsCubit is already provided globally in main.dart's
          // MultiBlocProvider — do NOT create a new instance here.
          Widget child = BlocProvider(
            create:
                (context) => DoctorProfileCubit(
                  DoctorRepo(),
                  doctor: doctor,
                  isFollowed: false,
                ),
            child: DoctorDetailsView(doctor: doctor),
          );

          if (homeCubit != null) {
            child = BlocProvider.value(value: homeCubit, child: child);
          }

          return child;
        },
      ),
      GoRoute(
        path: kSuccessDocComfView,
        builder: (context, state) => const SuccessDocComfView(),
      ),
      GoRoute(
        path: kPatientProfileView,
        builder: (context, state) => const PatientProfileView(),
      ),
      GoRoute(
        path: AppRouter.kInsuranceView, // تأكد من اسم المسار عندك
        builder:
            (context, state) => BlocProvider(
              create:
                  (context) =>
                      InsuranceCubit(), // 👈 هنا بنوجد الكيوبيت قبل ما الصفحة تفتح
              child: const InsuranceView(),
            ),
      ),
      GoRoute(
        path: kCardiacTestView,
        builder: (context, state) => const CardiacTestView(),
      ),
      GoRoute(
        path: kSuccessClaimScreenView,
        builder: (context, state) {
          final onDoneAction =
              (state.extra is Function)
                  ? (state.extra as Function)
                  : () {
                    GoRouter.of(context).go(AppRouter.kPatientMainScreen);
                  };
          return SuccessClaimScreenView(onDone: () => onDoneAction());
        },
      ),
      GoRoute(
        path: kSubmitDoctorSyndicateClaim,
        builder: (context, state) => const SubmitDoctorSyndicateClaim(),
      ),
      GoRoute(
        path: kMinistryOfHealthView,
        builder: (context, state) => const MinistryOfHealthView(),
      ),

      GoRoute(
        path: kWorldHealthOrganizationView,
        builder: (context, state) => const WorldHealthOrganizationView(),
      ),
      GoRoute(
        path: kDoctorHomeView,
        builder: (context, state) => const DoctorHomeView(),
      ),
      GoRoute(
        path: kDoctorMainScreen,
        builder: (context, state) => const DoctorMainScreen(),
      ),
      GoRoute(
        path: kNewPatientFollowUpRequestMainScreen,
        builder: (context, state) => const NewPatientsView(),
      ),
      GoRoute(
        path: kNewPatientFollowUpRequestDetailsView,
        builder: (context, state) {
          // التأكد من استلام الـ String بطريقة آمنة
          final Object? extra = state.extra;
          final String reqId = extra is String ? extra : '';

          return NewPatientFollowUpRequestDetailsView(requestId: reqId);
        },
      ),
      GoRoute(
        path: kGuidelinesDetailsView,
        builder:
            (context, state) => BlocProvider(
              create: (context) => WhoContentCubit(),
              child: const GuideLinesDetailsView(),
            ),
      ),
      GoRoute(
        path: kDoctorProfileView,
        builder: (context, state) => const DoctorProfileView(),
      ),
      GoRoute(
        path: kHospitalHomeView,
        builder: (context, state) => const HosptialHomeView(),
      ),
      GoRoute(
        path: kHospitalMainScreenView,
        builder: (context, state) => const HospitalMainScreen(),
      ),
      GoRoute(
        path: kPatientJoiningRequestView,
        builder: (context, state) => const PatientJoiningRequest(),
      ),
      // Hospital routes — Admitted Patient (Mock UI only)
      GoRoute(
        path: kHospitalPatientProfileScreen,
        builder: (context, state) {
          // استلام الـ ID من الـ extra
          final patientId = state.extra as String? ?? '';

          // ✅ لازم تغلف الشاشة بالـ AdmittedPatientProfileCubit هنا
          return BlocProvider(
            create: (context) => AdmittedPatientProfileCubit(),
            child: HospitalPatientProfileScreenView(patientId: patientId),
          );
        },
      ),
      // Hospital routes — Join Requests (Supabase-backed)
      GoRoute(
        path: kPendingRequestProfileView,
        builder: (context, state) {
          final requestId = state.extra as String? ?? '';
          return BlocProvider(
            create: (context) => JoinRequestsCubit(JoinRequestsRepo()),
            child: PendingRequestProfileView(requestId: requestId),
          );
        },
      ),
      GoRoute(
        path: kInsuranceDetailsView,
        builder: (context, state) {
          // استلام الـ patientId اللي بعتناه من الـ AdmittedDetailsCard
          final patientId = state.extra as String;

          return BlocProvider(
            // ✅ تأكد إن الاسم هنا هو AdmittedPatientInsuranceDetailsCubit
            create: (context) => AdmittedPatientInsuranceDetailsCubit(),
            child: InsuranceDetailsView(patientId: patientId),
          );
        },
      ),
      GoRoute(
        path: kDoctorInfoDetailsView,
        builder: (context, state) {
          final extraData = state.extra;

          // 1. لو الـ extra مبعوت فعلاً كـ Model
          if (extraData is HospitalDoctorProfileModel) {
            return DoctorInfoDetailsView(doctorId: extraData.doctorId);
          }

          // 2. لو الـ extra مبعوت كـ String (ID فقط)
          if (extraData is String && extraData.isNotEmpty) {
            return DoctorInfoDetailsView(doctorId: extraData);
          }

          // 3. لو مفيش داتا خالص (بدل الكراش نعرض شاشة تنبيه)
          return const Scaffold(
            body: Center(child: Text("Doctor ID is missing or invalid")),
          );
        },
      ),
      GoRoute(
        path: kHospitalPatientsListView,
        builder:
            (context, state) => BlocProvider(
              create: (context) => HospitalPatientsCubit(HospitalLabRepoImpl()),
              child: const HospitalPatientsListView(),
            ),
      ),
      GoRoute(
        path: kUploadingReportView,
        builder: (context, state) {
          final patientId = state.extra as String;
          return BlocProvider(
            create: (context) => UploadLabResultCubit(HospitalLabRepoImpl()),
            child: UploadingReportView(patientId: patientId),
          );
        },
      ),
      GoRoute(
        path: kHospitalDoctorDetailsScreenView,
        builder: (context, state) {
          // نفترض إن doctor_id موجود جوه الأوبجكت اللي اتبعت
          final doctorInfo =
              state.extra as dynamic; // حط نوع الموديل بتاع اللستة مكان dynamic
          final String doctorId =
              doctorInfo.doctorId; // أو doctor_id حسب تسميتك

          return HospitalDoctorDetailsScreenView(doctorId: doctorId);
        },
      ),
      // Doctor-Patient insight routes (our branch)
      GoRoute(
        path: kMyPatientsView,
        builder:
            (context, state) => BlocProvider(
              create:
                  (context) =>
                      MyPatientsCubit(DoctorPatientsRepo())..fetchPatients(),
              child: const MyPatientsView(),
            ),
      ),
      GoRoute(
        path: kPatientDoctorProfileView,
        builder: (context, state) {
          final patientId = state.extra as String? ?? '';
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create:
                    (context) =>
                        PatientProfileCubit(DoctorPatientsRepo())
                          ..fetchProfile(patientId),
              ),
              BlocProvider(
                create: (context) => PatientAccessCubit(DoctorPatientsRepo()),
              ),
            ],
            child: PatientDoctorProfileView(patientId: patientId),
          );
        },
      ),
      GoRoute(
        path: kPatientDoctorInsightVerifyPinView,
        builder: (context, state) {
          final patientId = state.extra as String? ?? '';
          return BlocProvider(
            create: (context) => PatientAccessCubit(DoctorPatientsRepo()),
            child: PatientDoctorInsightVerifyPinView(patientId: patientId),
          );
        },
      ),
      GoRoute(
        path: kPatientDoctorInsightMainView,
        builder: (context, state) {
          final patientId = state.extra as String? ?? '';
          final repo = DoctorPatientsRepo();
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create:
                    (_) =>
                        HeartInsightsCubit(repo, patientId: patientId)
                          ..fetchInsights(range: 'D'),
              ),
              BlocProvider(
                create:
                    (_) =>
                        SymptomsCubit(repo, patientId: patientId)
                          ..fetchSymptoms(),
              ),
              BlocProvider(
                create:
                    (_) =>
                        SessionHistoryCubit(repo, patientId: patientId)
                          ..fetchSessions(),
              ),
            ],
            child: PatientDoctorInsightMainView(patientId: patientId),
          );
        },
      ),
      // Doctor feature detail routes
      GoRoute(
        path: kDoctorAlertsView,
        builder: (context, state) => const DoctorAlertsView(),
      ),
      GoRoute(
        path: kDoctorDecisionsView,
        builder: (context, state) => const DoctorDecisionsView(),
      ),
      GoRoute(
        path: kDoctorCarePlansView,
        builder: (context, state) => const DoctorCarePlansView(),
      ),
      GoRoute(
        path: kDoctorRequestsView,
        builder: (context, state) => const DoctorRequestsView(),
      ),
      GoRoute(
        path: kDoctorSessionActionView,
        builder: (context, state) {
          if (state.extra is DoctorAlertModel) {
            final alert = state.extra as DoctorAlertModel;
            return DoctorSessionDetailsView(
              sessionId: alert.hasSession ? alert.sessionId : null,
              readingId: alert.readingId,
            );
          } else if (state.extra is Map<String, dynamic>) {
            final args = state.extra as Map<String, dynamic>;
            return DoctorSessionDetailsView(
              sessionId: args['sessionId'] as String?,
              readingId: args['readingId'] as int?,
            );
          }
          return const Scaffold(body: Center(child: Text("Invalid Arguments")));
        },
      ),
      GoRoute(
        path: kHospitalInsuranceView,
        builder: (context, state) => const HospitalInsuranceView(),
      ),
      GoRoute(
        path: kMedicalReportRequestsView,
        builder: (context, state) => const MedicalReportRequestsView(),
      ),
      GoRoute(
        path: kHospitalDoctorPatientProfileView,
        builder: (context, state) {
          // استلام الـ patientId من الـ extra اللي بعتناه من الصفحة السابقة
          final String pId = state.extra as String;

          return HospitalDoctorPatientProfileView(patientId: pId);
        },
      ),
      GoRoute(
        path: kWearableDeviceStatusView,
        builder: (context, state) => const WearableDeviceStatusView(),
      ),
      GoRoute(
        path: kTrackingView,
        builder: (context, state) {
          final token = state.pathParameters['token'] ?? '';
          return BlocProvider(
            create:
                (context) =>
                    TrackingCubit(TrackingRepo(), token: token)..loadTracking(),
            child: TrackingView(token: token),
          );
        },
      ),
      GoRoute(
        path: kManagerMainScreen,
        builder: (context, state) => const ManagerMainScreen(),
      ),
      GoRoute(
        path: kPatientSharedInsights,
        builder: (context, state) => const SharedInsightsInboxView(),
      ),
      GoRoute(
        path: kSharedReportDetail,
        builder: (context, state) {
          final report = state.extra as Map<String, dynamic>;
          return SharedReportDetailView(reportData: report);
        },
      ),
      GoRoute(
        path: kDoctorSharedInsightsView,
        builder:
            (context, state) => BlocProvider(
              // 🚀 هنا بنحقن الـ Cubit جوه الـ Route نفسه عشان الـ View تلاقيه أول ما تفتح
              create: (context) => DoctorSharedInsightsCubit(),
              child: const DoctorSharedInsightsView(),
            ),
      ),

      GoRoute(
        path: kDoctorSharedReportDetailView,
        builder: (context, state) {
          final shareId = state.extra as String;
          return BlocProvider(
            // 🚀 ونفس الكلام لصفحة التفاصيل عشان لو احتاجت الكيوبيت
            create: (context) => DoctorSharedInsightsCubit(),
            child: DoctorSharedReportDetailView(shareId: shareId),
          );
        },
      ),
      GoRoute(
        path: kHospitalSharedInsightsView,
        builder:
            (context, state) => BlocProvider(
              create: (context) => HospitalSharedInsightsCubit(),
              child: const HospitalSharedInsightsView(),
            ),
      ),
      GoRoute(
        path: kHospitalSharedReportDetailView,
        builder: (context, state) {
          final shareId = state.extra as String;
          return BlocProvider(
            create: (context) => HospitalSharedInsightsCubit(),
            child: HospitalSharedReportDetailView(shareId: shareId),
          );
        },
      ),
      // 1️⃣ ده الراوت بتاعك زي ما هو (للاستخدام الداخلي لعرض الـ QR)
      // 1️⃣ الراوت الخاص بعرض الـ QR كود جوه الأبلكيشن
      GoRoute(
        path: kQrDisplayView,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return QrDisplayView(
            reportTitle: extra['reportTitle'] as String,
            shareId: extra['shareId'] as String,
            rawToken: extra['rawToken'] as String,
            expiresAtString: extra['expiresAtString'] as String,
          );
        },
      ),

      // 2️⃣ الراوت الجديد المخصوص للينك الواتساب (اللي هيعرض الداتا)
      GoRoute(
        path:
            kReportValidationView, // 🚀 التعديل هنا: استخدمنا الثابت اللي بيساوي '/report'
        builder: (context, state) {
          // 🚀 السحب هنا بيتم من اللينك نفسه (URL) مش من الـ extra
          final shareId = state.uri.queryParameters['share_id'] ?? '';
          final token = state.uri.queryParameters['token'] ?? '';

          // لو اللينك ناقص بنعرض شاشة خطأ سريعة
          if (shareId.isEmpty || token.isEmpty) {
            return const Scaffold(
              body: Center(child: Text("Invalid or broken link!")),
            );
          }

          // 🚀 نفتح صفحة الـ Validation اللي هتتأكد من التوكن وتفتح التقرير
          return QrValidationView(shareId: shareId, token: token);
        },
      ),
      GoRoute(path: kHelpView, builder: (context, state) => const HelpView()),
    ],
  );
}
