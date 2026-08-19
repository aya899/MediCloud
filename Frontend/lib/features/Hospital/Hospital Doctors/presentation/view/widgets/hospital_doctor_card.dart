// hospital_doctor_card.dart (الجديد والمتقدم)
import 'package:flutter/material.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospitla_doctor_model.dart';

class HospitalDoctorCard extends StatelessWidget {
  final HospitalDoctorModel doctor;
  final Widget actionWidget;

  const HospitalDoctorCard({
    super.key,
    required this.doctor,
    required this.actionWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 56,
                width: 56,
                decoration: const BoxDecoration(
                  color: Color(0xffF0F4F8),
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: doctor.photoUrl.isNotEmpty
                      ? Image.network(
                          doctor.photoUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.person_rounded,
                                  size: 30, color: Colors.grey),
                        )
                      : const Icon(Icons.person_rounded,
                          size: 30, color: Colors.grey),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.fullName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      "Syndicate: ${doctor.syndicateNumber}",
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                    Text(
                      "Phone: ${doctor.phone}",
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Assigned Patients",
                    style: TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                  Text(
                    "${doctor.assignedPatients}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: kSecondaryColor,
                    ),
                  ),
                ],
              ),
              actionWidget,
            ],
          ),
        ],
      ),
    );
  }
}
