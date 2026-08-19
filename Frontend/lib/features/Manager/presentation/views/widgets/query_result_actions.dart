// lib/features/Manager/presentation/widgets/query_result_actions.dart

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Manager/cubit/manger_cubit.dart';
import 'package:medi_cloud_app/features/Manager/presentation/views/widgets/send_report_dialog.dart';

class QueryResultActions extends StatelessWidget {
  final MangerState state;
  // أضفنا إمكانية تمرير الكيوبيت مباشرة لتجنب بحث الـ Context الفاشل
  final MangerCubit? managerCubit;

  const QueryResultActions({super.key, required this.state, this.managerCubit});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // زرار الـ Print
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => log("Printing Report..."),
            icon: const Icon(Icons.print, size: 18),
            label: const Text(
              "Print Preview",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff4A67AD),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        const SizedBox(width: 15),

        // زرار الـ Send
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              if (state is MangerSuccess) {
                // 🛠️ فحص آمن: نحاول نأخذ الكيوبيت الممرر، لو null نحاول نقرأه من الـ context
                MangerCubit? cubit;
                try {
                  cubit = managerCubit ?? context.read<MangerCubit>();
                } catch (e) {
                  log("⚠️ MangerCubit not found in context. Actions disabled.");
                }

                if (cubit != null) {
                  final currentData = (state as MangerSuccess).data;
                  showDialog(
                    context: context,
                    builder:
                        (dialogContext) => SendReportDialog(
                          cubit: cubit!,
                          queryData: currentData,
                        ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Action not available in this view"),
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.send, size: 18),
            label: const Text(
              "Share",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
