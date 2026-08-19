import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/widgets/info_field.dart';

class NewPatientFollowUpRequestDetailsView extends StatelessWidget {
  final bool isHospitalRole;
  final bool? showButton;
  const NewPatientFollowUpRequestDetailsView({
    super.key,
    this.showButton,
    this.isHospitalRole = false, // ديفولت دكتور
  });

  @override
  Widget build(BuildContext context) {
    // تحديد النص والعرض بناءً على الـ flag اللي وصل لنا من الـ router
    final String buttonText =
        isHospitalRole ? "Confirm Request to join Hospital" : "Confirm";

    final double buttonWidth = isHospitalRole ? 300 : 160;

    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const CustomAppBar(
              title: "Patient Profile",
              textColor: kSecondaryColor,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // 1. Top Header Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: kWhiteColor,
                        borderRadius: AppDecorations.borderRadius20,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundImage: AssetImage(
                              Assets.imagesNewPatient,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Patient Name :Abdulrhman Ghandour",
                                style: Styles.textStyle14.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                "patient id :abdulrhman@medicloud.com",
                                style: Styles.textStyle12.copyWith(
                                  color: kSecondaryColor.withOpacity(0.5),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 2. Main Details Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: kWhiteColor,
                        borderRadius: AppDecorations.borderRadius25,
                      ),
                      child: IntrinsicHeight(
                        // مهم عشان الـ Divider يمتد للاخر
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left Side: Personal Details
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    "Personal Details",
                                    style: Styles.textStyle16Bold.copyWith(
                                      color: kDoctorPrimaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  const InfoField(
                                    label: "Email",
                                    value: "abdulrhman@gmail.com",
                                  ),
                                  const InfoField(
                                    label: "Phone Number",
                                    value: "011*********",
                                  ),
                                  const InfoField(
                                    label: "National Number",
                                    value: "3030*****",
                                  ),
                                  const InfoField(
                                    label: "Emergency Contact Info",
                                    value: "011*********",
                                  ),
                                  const InfoField(
                                    label: "Gender",
                                    value: "male",
                                  ),
                                  const InfoField(
                                    label: "Birth Date",
                                    value: "30-11-2003",
                                  ),
                                ],
                              ),
                            ),

                            // Vertical Line
                            VerticalDivider(
                              color: kLightPrimaryColor,
                              thickness: 1,
                              indent: 40,
                            ),

                            // Right Side: Health Profile
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    "Health Profile",
                                    style: Styles.textStyle16Bold.copyWith(
                                      color: kDoctorPrimaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  const InfoField(
                                    label: "Height",
                                    value: "178 cm",
                                  ),
                                  const InfoField(
                                    label: "Weight",
                                    value: "67 kg",
                                  ),
                                  const InfoField(
                                    label: "Blood Type",
                                    value: "a+",
                                  ),
                                  const InfoField(
                                    label: "Diabetes",
                                    value: "yes",
                                  ),
                                  const InfoField(
                                    label: "Hypertension",
                                    value: "no",
                                  ),
                                  const InfoField(label: "smoker", value: "no"),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            showButton == true
                ?
                // 3. Confirm Button
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: SizedBox(
                    // لو بعت عرض استخدمه، لو مبعتش هياخد 150 للكلمات الصغيرة
                    width: buttonWidth,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kDoctorPrimaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppDecorations.borderRadius30,
                        ),
                      ),
                      child: Text(
                        buttonText,
                        textAlign: TextAlign.center,
                        style: Styles.textStyle14.copyWith(
                          color: kWhiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                )
                : SizedBox(),
          ],
        ),
      ),
    );
  }
}
