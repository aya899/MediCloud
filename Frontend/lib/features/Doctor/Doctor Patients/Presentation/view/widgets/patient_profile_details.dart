import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/widgets/info_field.dart';

class PatientProfileDetails extends StatelessWidget {
  // Personal Details
  final String email;
  final String phoneNumber;
  final String nationalNumber;
  final String emergencyContact;
  final String gender;
  final String birthDate;

  // Health Profile
  final String height;
  final String weight;
  final String bloodType;
  final String diabetes;
  final String hypertension;
  final String smoker;

  const PatientProfileDetails({
    super.key,
    this.email = '',
    this.phoneNumber = '',
    this.nationalNumber = '',
    this.emergencyContact = '',
    this.gender = '',
    this.birthDate = '',
    this.height = '',
    this.weight = '',
    this.bloodType = '',
    this.diabetes = '',
    this.hypertension = '',
    this.smoker = '',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius25,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Side: Personal Details
            Expanded(
              child: Column(
                children: [
                  Text(
                    'Personal Details',
                    style: Styles.textStyle16Bold.copyWith(
                      color: kSecondaryColor,
                    ),
                  ),
                  const SizedBox(height: 20),
                  InfoField(label: 'Email', value: email),
                  InfoField(label: 'Phone Number', value: phoneNumber),
                  InfoField(label: 'National Number', value: nationalNumber),
                  InfoField(
                    label: 'Emergency Contact Info',
                    value: emergencyContact,
                  ),
                  InfoField(label: 'Gender', value: gender),
                  InfoField(label: 'Birth Date', value: birthDate),
                ],
              ),
            ),

            // Vertical Divider
            VerticalDivider(
              color: kSecondaryColor.withOpacity(0.1),
              thickness: 1,
              indent: 40,
            ),

            // Right Side: Health Profile
            Expanded(
              child: Column(
                children: [
                  Text(
                    'Health Profile',
                    style: Styles.textStyle16Bold.copyWith(
                      color: kSecondaryColor,
                    ),
                  ),
                  const SizedBox(height: 20),
                  InfoField(label: 'Height', value: height),
                  InfoField(label: 'Weight', value: weight),
                  InfoField(label: 'Blood Type', value: bloodType),
                  InfoField(label: 'Diabetes', value: diabetes),
                  InfoField(label: 'Hypertension', value: hypertension),
                  InfoField(label: 'Smoker', value: smoker),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
