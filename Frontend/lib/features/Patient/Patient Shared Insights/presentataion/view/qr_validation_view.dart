import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Shared%20Insights/cubit/qr_validation_cubit_cubit.dart';


class QrValidationView extends StatelessWidget {
  final String shareId;
  final String token;

  const QrValidationView({
    super.key,
    required this.shareId,
    required this.token,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => QrValidationCubit()..validateToken(shareId, token),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: BlocConsumer<QrValidationCubit, QrValidationState>(
          listener: (context, state) {
            if (state is QrValidationSuccess) {
              // 🚀 لو التوكن سليم، نفتح التقرير فوراً ونبعتله الـ share_id
              context.go(
                AppRouter.kSharedReportDetail,
                extra: {'share_id': state.shareId},
              );
            }
          },
          builder: (context, state) {
            if (state is QrValidationLoading || state is QrValidationInitial) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: kPrimaryColor),
                    SizedBox(height: 20),
                    Text(
                      "Validating Secure Access...",
                      style: TextStyle(
                        color: kPrimaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (state is QrValidationFailure) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 60,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Access Denied",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        state.error,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryColor,
                        ),
                        onPressed: () {
                          // الرجوع للرئيسية لو حصل خطأ
                          context.go(
                            AppRouter.kRoleSelectionView,
                          ); // عدلها للصفحة الرئيسية المناسبة ليك
                        },
                        child: const Text(
                          "Go Back",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}
