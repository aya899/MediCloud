import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_textfield.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';

class GenderAndBirthDateTextFieldRow extends StatefulWidget {
  final Color? labelColor;
  final Color? textColor;
  final Color? hintColor;
  final Color? fillColor;
  final Color? borderColor;
  final Color? iconColor;
  final String? initialGender;
  final String? initialBirthDate;
  final Function(String?) onGenderChanged;
  final Function(String?) onBirthDateChanged;

  const GenderAndBirthDateTextFieldRow({
    super.key,
    this.labelColor,
    this.textColor,
    this.hintColor,
    this.fillColor,
    this.borderColor,
    this.iconColor,
    this.initialGender,
    this.initialBirthDate,
    required this.onGenderChanged,
    required this.onBirthDateChanged,
  });

  @override
  State<GenderAndBirthDateTextFieldRow> createState() =>
      _GenderAndBirthDateTextFieldRowState();
}

class _GenderAndBirthDateTextFieldRowState
    extends State<GenderAndBirthDateTextFieldRow> {
  late final TextEditingController _dateController = TextEditingController(
    text: widget.initialBirthDate,
  );
  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    _selectedGender = widget.initialGender;
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start, // الحفاظ على محاذاة العناصر من الأعلى
      children: [
        // 1. الجزء الخاص بالـ Gender
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min, // 🔥 أهم سطر لمنع الـ Layout Error
            children: [
              Text(
                "Gender",
                style: Styles.textStyle18Bold.copyWith(
                  color: widget.labelColor ?? const Color(0xff0D1B34),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedGender,
                hint: Text(
                  "Select",
                  style: Styles.textStyle16.copyWith(
                    color: widget.hintColor ?? kPrimaryColor.withOpacity(0.6),
                  ),
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: widget.fillColor ?? kTexrFieldFillColor,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(
                      color: widget.borderColor ?? kPrimaryColor,
                      width: 1,
                    ),
                  ),
                ),
                // 🚀 التعديلات لحل مشكلة الشكل المغبش هنا:
                dropdownColor: Colors.white, // 👈 1. لازم لون ثابت مفيش فيه شفافية
                elevation: 3, // 👈 2. شادو خفيف ونضيف
                borderRadius: BorderRadius.circular(15), // 👈 3. حواف دائرية للقائمة نفسها عشان تبقى شيك
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded, 
                  color: widget.iconColor ?? kPrimaryColor,
                ),
                items:
                    ["Male", "Female"]
                        .map(
                          (val) => DropdownMenuItem(
                            value: val,
                            child: Text(
                              val,
                              style: TextStyle(
                                color: widget.textColor ?? Colors.black,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                onChanged: (val) {
                  setState(() => _selectedGender = val);
                  widget.onGenderChanged(val);
                },
              ),
            ],
          ),
        ),

        const SizedBox(width: 15),

        // 2. الجزء الخاص بالـ Birth Date
        Expanded(
          child: CustomLabeledTextField(
            label: "Birth Date",
            hintText: "yyyy-mm-dd",
            controller: _dateController,
            readOnly: true,
            labelColor: widget.labelColor,
            fillColor: widget.fillColor,
            textColor: widget.textColor,
            hintColor: widget.hintColor,
            prefixIcon: Icon(
              Icons.calendar_today_outlined,
              color: widget.iconColor ?? kPrimaryColor,
            ),
            onTap: () => _selectDate(context),
            // نمرر الـ validator لو محتاجين
            validator: (val) => val == null || val.isEmpty ? "Required" : null,
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(
        const Duration(days: 365 * 30),
      ), // عمر افتراضي 30 سنة للدكاترة
      firstDate: DateTime(1900),
      lastDate: DateTime.now().subtract(
        const Duration(days: 365 * 22),
      ), // منع تسجيل دكاترة تحت سن الـ 22
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: widget.iconColor ?? kPrimaryColor, // لون الرأس والمحدد
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      String formattedDate = DateFormat('yyyy-MM-dd').format(picked);
      setState(() {
        _dateController.text = formattedDate;
      });
      widget.onBirthDateChanged(formattedDate);
    }
  }
}