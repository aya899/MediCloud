/// Parsed response from the `get_tracking_data` RPC.
/// Contains patient info, hospital details, ambulance real-time data,
/// and visit status for the public tracking page.
class TrackingDataModel {
  final String patientFirstName;
  final TrackingHospital hospital;
  final TrackingAmbulance ambulance;
  final String visitStatus;
  final bool isActive;

  TrackingDataModel({
    required this.patientFirstName,
    required this.hospital,
    required this.ambulance,
    required this.visitStatus,
    required this.isActive,
  });

  factory TrackingDataModel.fromJson(Map<String, dynamic> json) {
    return TrackingDataModel(
      patientFirstName: json['patient_first_name'] ?? '',
      hospital: TrackingHospital.fromJson(
        json['hospital'] as Map<String, dynamic>? ?? {},
      ),
      ambulance: TrackingAmbulance.fromJson(
        json['ambulance'] as Map<String, dynamic>? ?? {},
      ),
      visitStatus: json['visit_status'] ?? '',
      isActive: json['is_active'] ?? false,
    );
  }

  /// Returns a copy with updated ambulance data (used for real-time updates).
  TrackingDataModel copyWithAmbulance(TrackingAmbulance updatedAmbulance) {
    return TrackingDataModel(
      patientFirstName: patientFirstName,
      hospital: hospital,
      ambulance: updatedAmbulance,
      visitStatus: visitStatus,
      isActive: isActive,
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Hospital sub-model
// ══════════════════════════════════════════════════════════════

class TrackingHospital {
  final String name;
  final String address;
  final String phone;

  TrackingHospital({
    required this.name,
    required this.address,
    required this.phone,
  });

  factory TrackingHospital.fromJson(Map<String, dynamic> json) {
    return TrackingHospital(
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Ambulance sub-model
// ══════════════════════════════════════════════════════════════

class TrackingAmbulance {
  final double currentLat;
  final double currentLng;
  final double patientLat;
  final double patientLng;
  final double hospitalLat;
  final double hospitalLng;
  final int etaMinutes;
  final String phase;
  final double distanceRemainingKm;

  TrackingAmbulance({
    required this.currentLat,
    required this.currentLng,
    required this.patientLat,
    required this.patientLng,
    required this.hospitalLat,
    required this.hospitalLng,
    required this.etaMinutes,
    required this.phase,
    required this.distanceRemainingKm,
  });

  /// Helper: extract a double from [json] trying [keys] in order.
  static double _parseDouble(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final val = json[key];
      if (val != null && val is num) return val.toDouble();
    }
    return 0.0;
  }

  factory TrackingAmbulance.fromJson(Map<String, dynamic> json) {
    // Try multiple possible column names for each coordinate.
    // Different Supabase RPCs may return different key names.
    final hLat = _parseDouble(json, [
      'hospital_lat',
      'hospital_latitude',
      'h_lat',
    ]);
    final hLng = _parseDouble(json, [
      'hospital_lng',
      'hospital_long',
      'hospital_longitude',
      'h_lng',
    ]);
    final pLat = _parseDouble(json, [
      'patient_lat',
      'patient_latitude',
      'p_lat',
    ]);
    final pLng = _parseDouble(json, [
      'patient_lng',
      'patient_long',
      'patient_longitude',
      'p_lng',
    ]);

    var cLat = _parseDouble(json, [
      'current_lat',
      'ambulance_lat',
      'lat',
      'current_latitude',
    ]);
    var cLng = _parseDouble(json, [
      'current_lng',
      'ambulance_lng',
      'lng',
      'long',
      'current_longitude',
      'ambulance_long',
    ]);

    // If current position is (0, 0) — the DB row hasn't been updated yet.
    // Fall back to the hospital position (the ambulance starts there).
    if (cLat == 0.0 && cLng == 0.0 && (hLat != 0.0 || hLng != 0.0)) {
      cLat = hLat;
      cLng = hLng;
    }

    // Parse backend-provided ETA & distance (source of truth)
    final backendEta = (json['eta_minutes'] as num?)?.toDouble() ?? 0.0;
    final backendDist = _parseDouble(json, [
      'distance_remaining_km',
      'distance_km',
    ]);

    return TrackingAmbulance(
      currentLat: cLat,
      currentLng: cLng,
      patientLat: pLat,
      patientLng: pLng,
      hospitalLat: hLat,
      hospitalLng: hLng,
      etaMinutes: backendEta.ceil(),
      phase: json['phase'] ?? 'en_route_to_patient',
      distanceRemainingKm: backendDist,
    );
  }

  /// Creates a copy with updated simulation fields.
  TrackingAmbulance copyWithSimulation({
    required double currentLat,
    required double currentLng,
    required int etaMinutes,
    required double distanceRemainingKm,
    required String phase,
  }) {
    return TrackingAmbulance(
      currentLat: currentLat,
      currentLng: currentLng,
      patientLat: patientLat,
      patientLng: patientLng,
      hospitalLat: hospitalLat,
      hospitalLng: hospitalLng,
      etaMinutes: etaMinutes,
      phase: phase,
      distanceRemainingKm: distanceRemainingKm,
    );
  }
}
