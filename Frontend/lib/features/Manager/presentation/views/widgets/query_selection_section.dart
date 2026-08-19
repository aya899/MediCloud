// lib/features/Manager/presentation/widgets/query_selection_section.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Manager/cubit/manger_cubit.dart';

class QuerySelectionSection extends StatelessWidget {
  final String? selectedQuery;
  final bool isLoading;
  final ValueChanged<String?> onChanged;
  final VoidCallback onDone;

  const QuerySelectionSection({
    super.key,
    required this.selectedQuery,
    required this.isLoading,
    required this.onChanged,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    // 👈 تأكد إنك سحبت الكيوبيت صح
    final cubit = context.read<MangerCubit>();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedQuery,
              hint: const Text(
                "Select a Report to View",
                style: TextStyle(fontSize: 15),
              ),
              isExpanded: true,
              itemHeight: 80, // 👈 مهم جداً عشان المساحة
              items:
                  cubit.queryMapping.keys.map((String qName) {
                    // 👈 هنا بنجيب الـ Map الصغيرة اللي فيها الـ rpc والـ desc
                    final info = cubit.queryMapping[qName]!;

                    return DropdownMenuItem<String>(
                      value: qName,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            qName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xff1A4B61),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            info['desc']!, // 👈 هنا بنعرض الكابشن الإنجليزي
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: (selectedQuery == null || isLoading) ? null : onDone,
            child:
                isLoading
                    ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                    : const Text(
                      "View",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
          ),
        ),
      ],
    );
  }
}
