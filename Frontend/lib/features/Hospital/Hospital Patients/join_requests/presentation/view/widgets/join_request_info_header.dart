import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/data/models/join_request_model.dart';

class JoinRequestInfoHeader extends StatelessWidget {
  final DetailedPatientProfile? profile;
  const JoinRequestInfoHeader({super.key, this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
            backgroundImage: profile?.photoUrl != null && profile!.photoUrl!.isNotEmpty
                ? NetworkImage(profile!.photoUrl!)
                : const AssetImage(Assets.imagesUser) as ImageProvider,
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile?.fullName ?? "No Name Provided",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 4),
              Text(
                profile?.email ?? 'No email provided',
                style: TextStyle(
                  color: kSecondaryColor.withValues(alpha: 0.5),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
