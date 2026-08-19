// lib/features/Manager/presentation/views/widgets/send_report_dialog.dart

import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Manager/cubit/manger_cubit.dart';

class SendReportDialog extends StatefulWidget {
  final MangerCubit cubit;
  final Map<String, dynamic> queryData;

  const SendReportDialog({
    super.key,
    required this.cubit,
    required this.queryData,
  });

  @override
  State<SendReportDialog> createState() => _SendReportDialogState();
}

class _SendReportDialogState extends State<SendReportDialog> {
  List<Map<String, dynamic>> recipients = [];
  Set<String> selectedIds = {};
  bool loading = true;
  String selectedRole = 'Patient';
  bool isProcessing = false;

  // 🚀 متغيرات السيرش
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadRecipients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadRecipients() async {
    setState(() => loading = true);
    final list = await widget.cubit.getRecipientsList(selectedRole);
    setState(() {
      recipients = list;
      // اختيار الكل افتراضياً
      selectedIds = list.map((r) => r['recipient_id'].toString()).toSet();
      loading = false;
      searchQuery = '';
      _searchController.clear();
    });
  }

  // 🚀 النافذة اللي بتظهر لما يدوس على كلمة Share اللي تحت
  void _showShareMethodBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Choose Share Method",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff1A4B61),
                  ),
                ),
                const SizedBox(height: 20),

                // --- الاختيار الأول: جوه الأبلكيشن ---
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xffF4F9FF),
                    child: Icon(Icons.send_to_mobile, color: kPrimaryColor),
                  ),
                  title: const Text(
                    "Share Internally",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  // 🚀 الجملة اتعدلت للصيغة الاحترافية
                  subtitle: Text(
                    "Share securely with ${selectedIds.length} selected ${selectedRole}(s) via the MediCloud app.",
                  ),
                  onTap: () async {
                    Navigator.pop(bottomSheetContext); // قفل الـ BottomSheet
                    setState(() => isProcessing = true);

                    final ok = await widget.cubit.sendReportToMultiple(
                      recipientIds: selectedIds.toList(),
                      resultData: widget.queryData,
                      role: selectedRole,
                    );

                    setState(() => isProcessing = false);
                    if (context.mounted) {
                      Navigator.pop(context); // قفل الديالوج الأساسي
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? "Sent successfully inside the app!"
                                : "Failed to send.",
                          ),
                        ),
                      );
                    }
                  },
                ),

                const Divider(),

                // --- الاختيار التاني: عن طريق الواتساب ---
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.green.shade50,
                    child: Image.asset(
                      Assets.imagesWhatsapp, // 👈 لوجو الواتساب
                      width: 24,
                      height: 24,
                    ),
                  ),
                  title: const Text(
                    "Share via WhatsApp",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text("Only supports 1 recipient at a time"),
                  onTap: () async {
                    if (selectedIds.length > 1) {
                      Navigator.pop(bottomSheetContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "WhatsApp sharing is only available for 1 recipient at a time. Please select only one.",
                          ),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }

                    Navigator.pop(bottomSheetContext);
                    setState(() => isProcessing = true);

                    final recipientId = selectedIds.first;
                    final recipient = recipients.firstWhere(
                      (r) => r['recipient_id'].toString() == recipientId,
                    );

                    final success = await widget.cubit.shareSingleViaWhatsApp(
                      recipient: recipient,
                      resultData: widget.queryData,
                      role: selectedRole,
                    );

                    setState(() => isProcessing = false);
                    if (!success && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Failed to generate WhatsApp link"),
                        ),
                      );
                    } else if (success && context.mounted) {
                      Navigator.pop(context); // قفل الديالوج لو نجح
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // 🚀 عمل فلترة للقائمة بناءً على السيرش
    final filteredRecipients =
        recipients.where((r) {
          final name = r['display_name'].toString().toLowerCase();
          return name.contains(searchQuery.toLowerCase());
        }).toList();

    return AlertDialog(
      title: const Text("Share Report"),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'Patient',
                    label: Text('Patients'),
                    icon: Icon(Icons.person),
                  ),
                  ButtonSegment(
                    value: 'Doctor',
                    label: Text('Doctors'),
                    icon: Icon(Icons.medical_services),
                  ),
                  ButtonSegment(
                    value: 'Hospital',
                    label: Text('Hospitals'),
                    icon: Icon(Icons.local_hospital),
                  ),
                ],
                selected: {selectedRole},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    selectedRole = newSelection.first;
                    _loadRecipients();
                  });
                },
              ),
            ),
            const SizedBox(height: 15),

            // 🚀 إضافة الـ Search Bar
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search by name...",
                prefixIcon: const Icon(Icons.search, color: kPrimaryColor),
                suffixIcon:
                    searchQuery.isNotEmpty
                        ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => searchQuery = '');
                          },
                        )
                        : null,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: kPrimaryColor),
                ),
              ),
              onChanged: (val) {
                setState(() => searchQuery = val);
              },
            ),
            const SizedBox(height: 10),

            // 🚀 صف التحكم (Select All / Deselect All / Count)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${selectedIds.length} Selected",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: kPrimaryColor,
                  ),
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          selectedIds =
                              recipients
                                  .map((r) => r['recipient_id'].toString())
                                  .toSet();
                        });
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(50, 30),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        "Select All",
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          selectedIds.clear();
                        });
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(50, 30),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor:
                            Colors.redAccent, // لون مختلف للـ Deselect
                      ),
                      child: const Text(
                        "Deselect All",
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(),

            if (isProcessing)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Center(
                  child: Text(
                    "Processing your request...",
                    style: TextStyle(
                      color: kPrimaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            loading
                ? const SizedBox(
                  height: 150,
                  child: Center(child: CircularProgressIndicator()),
                )
                : filteredRecipients
                    .isEmpty // 👈 بنتشيك على الليستة المفلترة
                ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Text("No recipients found."),
                )
                : Flexible(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight:
                          MediaQuery.of(context).size.height *
                          0.35, // صغرنا الارتفاع سنة عشان السيرش
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount:
                          filteredRecipients
                              .length, // 👈 بنستخدم الليستة المفلترة
                      itemBuilder: (context, index) {
                        final r =
                            filteredRecipients[index]; // 👈 بنستخدم الليستة المفلترة
                        final id = r['recipient_id'].toString();
                        final isSelected = selectedIds.contains(id);

                        return CheckboxListTile(
                          contentPadding:
                              EdgeInsets
                                  .zero, // عشان شكلها يكون ألمّ في المساحة
                          title: Text(
                            "${index + 1}- ${r['display_name']}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(selectedRole),
                          value: isSelected,
                          activeColor: kPrimaryColor,
                          onChanged: (bool? checked) {
                            setState(() {
                              if (checked == true) {
                                selectedIds.add(id);
                              } else {
                                selectedIds.remove(id);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            "Cancel",
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          onPressed:
              selectedIds.isEmpty || loading || isProcessing
                  ? null
                  : _showShareMethodBottomSheet,
          child: const Text(
            "Share via",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
