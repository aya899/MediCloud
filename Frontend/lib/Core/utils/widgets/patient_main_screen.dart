import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_bottom_nav_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/Presentation/view/chatbot_view.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/chatBot_cubit/cubit/chat_bot_cubit_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/data/chatbot_repository.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/critical_assessment_dialog.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/custome_drawer.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/patient_home_view_body.dart';
import 'package:medi_cloud_app/features/reports/presentation/view/reports_categories_screen.dart';
import 'package:medi_cloud_app/features/reports/presentation/view_model/system_reports_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/repos/patient_home_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_home_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/critical_alert_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_main_screen_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/view_model/requests_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/cubit/patient_profile_appearance_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Emergency%20Tracking/Presentation/view_model/patient_emergency_tracking_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Emergency%20Tracking/Presentation/view/patient_emergency_tracking_screen.dart';

class PatientMainScreen extends StatefulWidget {
  const PatientMainScreen({super.key});

  static final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  State<PatientMainScreen> createState() => _PatientMainScreenState();
}

class _PatientMainScreenState extends State<PatientMainScreen> with WidgetsBindingObserver {
  /// Tracks whether the emergency dialog is currently visible.
  bool _isAlertDialogOpen = false;

  /// Tracks whether the location consent dialog is visible.
  bool _isLocationConsentDialogOpen = false;

  /// Tracks whether the submitting location loader is visible.
  bool _isSubmittingLoaderOpen = false;

  final List<Widget> _screens = const [
    PatientHomeViewBody(),
    ChatbotView(),
    ReportsCategoriesScreen(role: UserRole.patient),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final contextForBloc = PatientMainScreen.scaffoldKey.currentContext;
      if (contextForBloc != null) {
        contextForBloc.read<PatientEmergencyTrackingCubit>().checkPendingVisit();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => PatientHomeCubit(PatientHomeRepo())..fetchHome(),
        ),
        BlocProvider(
          create: (context) => PatientProfileAppearanceCubit()..fetchPatientProfile(),
        ),
        BlocProvider(
          create: (context) => PatientMainScreenCubit(),
        ),
        BlocProvider(
          create: (context) => PatientEmergencyTrackingCubit(),
          lazy: false,
        ),
        // ChatbotCubit is scoped here (NOT in main.dart) so a fresh instance
        // is created per patient session. No boot-time session is initialized.
        BlocProvider(
          create: (context) => ChatbotCubit(ChatbotRepository()),
        ),
        // 🚨 CriticalAlertCubit: created HERE (not in main.dart) so the
        //    Supabase Realtime subscription starts AFTER the patient has logged in.
        BlocProvider(
          create: (context) => CriticalAlertCubit(PatientHomeRepo()),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<CriticalAlertCubit, CriticalAlertState>(
            listener: (context, state) {
          if (state is CriticalAlertDetected) {
            // ──────────────────────────────────────────────────────
            // GUARD 1: Don't stack multiple dialogs.
            // ──────────────────────────────────────────────────────
            if (_isAlertDialogOpen) {
              debugPrint(
                '🛡️ PatientMainScreen: Dialog already open, skipping.',
              );
              return;
            }

            // ──────────────────────────────────────────────────────
            // GUARD 2 (Phase 5): Don't interrupt an already-active
            // wearable session. Now that ChatbotCubit is lifecycle-
            // scoped (not global), we check its state directly.
            // The old tab-index guard is removed — it was a band-aid
            // against boot-time session bleed, which is now fixed.
            // ──────────────────────────────────────────────────────
            final chatbotState = context.read<ChatbotCubit>().state;
            final bool wearableSessionActive =
                chatbotState is WearableCriticalConfirmed ||
                (chatbotState is! ChatbotWelcome &&
                 chatbotState is! ChatbotInitial &&
                 context.read<ChatbotCubit>().isWearableCritical);
            if (wearableSessionActive) {
              debugPrint(
                '🛡️ PatientMainScreen: Wearable session already active, '
                'suppressing duplicate alert dialog.',
              );
              return;
            }

            _isAlertDialogOpen = true;

            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (dialogContext) => MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: context.read<CriticalAlertCubit>()),
                  BlocProvider.value(value: context.read<PatientMainScreenCubit>()),
                  // FIX (Phase 0): ChatbotCubit is now scoped to PatientMainScreen,
                  // but this dialog is shown on the root navigator (outside that
                  // subtree). Without re-providing it here, the dialog's
                  // context.read<ChatbotCubit>() throws ProviderNotFoundException
                  // when the patient taps "Start Assessment".
                  BlocProvider.value(value: context.read<ChatbotCubit>()),
                ],
                child: CriticalAssessmentDialog(
                  sessionId: state.sessionId,
                  readingId: state.readingId,
                  heartRate: state.heartRate,
                  bloodOxygen: state.bloodOxygen,
                ),
              ),
            ).then((_) {
              // Reset the flag when the dialog is closed (by any means).
              _isAlertDialogOpen = false;
            });
          } else if (state is CriticalAlertDeclinedSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Emergency assessment declined. Reading logged.'),
                behavior: SnackBarBehavior.floating,
                backgroundColor: kPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: AppDecorations.borderRadius12,
                ),
              ),
            );
          }
        },
          ),
          BlocListener<PatientEmergencyTrackingCubit, PatientEmergencyTrackingState>(
            listener: (context, state) {
              debugPrint('🚑 EmergencyTracking BlocListener fired: ${state.runtimeType}');
              
              if (state is LocationConsentRequired) {
                if (_isLocationConsentDialogOpen) return;
                
                if (_isSubmittingLoaderOpen) {
                  Navigator.of(context, rootNavigator: true).pop();
                  _isSubmittingLoaderOpen = false;
                }

                _isLocationConsentDialogOpen = true;

                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Emergency transport requested'),
                    content: const Text(
                      'Your doctor has requested an ambulance. Allow MediCloud to share your location so the nearest ambulance can be dispatched?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          _isLocationConsentDialogOpen = false;
                        },
                        child: const Text('Not now', style: TextStyle(color: Colors.grey)),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          _isLocationConsentDialogOpen = false;
                          context.read<PatientEmergencyTrackingCubit>().provideLocationConsent();
                        },
                        child: const Text('Allow', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ).then((_) => _isLocationConsentDialogOpen = false);
              } else if (state is SubmittingLocation) {
                if (_isSubmittingLoaderOpen) return;
                
                if (_isLocationConsentDialogOpen) {
                  Navigator.of(context, rootNavigator: true).pop();
                  _isLocationConsentDialogOpen = false;
                }

                _isSubmittingLoaderOpen = true;
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (dialogContext) => const AlertDialog(
                    content: Row(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(width: 20),
                        Expanded(child: Text("Locating you & dispatching the nearest ambulance…")),
                      ],
                    ),
                  ),
                ).then((_) => _isSubmittingLoaderOpen = false);
              } else if (state is AmbulanceEnRoute) {
                if (_isSubmittingLoaderOpen) {
                  Navigator.of(context, rootNavigator: true).pop();
                  _isSubmittingLoaderOpen = false;
                }
                debugPrint('🚑 Navigating to EmergencyTrackingScreen — ETA: ${state.eta}');
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => PatientEmergencyTrackingScreen(
                      eta: state.eta,
                      transportId: state.transportId,
                      trackingToken: state.trackingToken,
                    ),
                  ),
                );
              } else if (state is DispatchFailed) {
                if (_isSubmittingLoaderOpen) {
                  Navigator.of(context, rootNavigator: true).pop();
                  _isSubmittingLoaderOpen = false;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppDecorations.borderRadius12,
                    ),
                  ),
                );
              }
            },
          ),
        ],
        child: BlocBuilder<PatientMainScreenCubit, int>(
          builder: (context, currentIndex) {
            return Scaffold(
              key: PatientMainScreen.scaffoldKey,
              drawer: const CustomDrawer(),
              backgroundColor: kBackgroundColor,
              extendBody: true,
              body: _screens[currentIndex],
              bottomNavigationBar: CustomBottomNavBar(
                currentIndex: currentIndex,
                onTap: (index) {
                  context.read<PatientMainScreenCubit>().changeIndex(index);

                  // Refresh all data when returning to the Home tab
                  if (index == 0) {
                    context.read<PatientHomeCubit>().fetchHome();
                    context.read<PatientProfileAppearanceCubit>().fetchPatientProfile();

                    try {
                      context.read<RequestsCubit>().fetchAllRequests();
                    } catch (e) {
                      debugPrint("⚠️ RequestsCubit not found in context: $e");
                    }
                  }
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
