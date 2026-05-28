enum AttendanceType { clockIn, clockOut }

extension AttendanceTypeX on AttendanceType {
  String get value => this == AttendanceType.clockIn ? 'in' : 'out';
  static AttendanceType fromString(String v) =>
      v == 'in' ? AttendanceType.clockIn : AttendanceType.clockOut;
}

enum AttendanceStatus { verified, manualReview }

class Attendance {
  const Attendance({
    required this.id,
    required this.employeeId,
    required this.factoryId,
    required this.type,
    required this.timestamp,
    required this.lat,
    required this.lng,
    required this.distanceMeters,
    required this.selfieUrl,
    required this.faceConfidence,
    required this.status,
  });

  final String id;
  final String employeeId;
  final String factoryId;
  final AttendanceType type;
  final DateTime timestamp;
  final double lat;
  final double lng;
  final double distanceMeters;
  final String selfieUrl;
  final double faceConfidence;
  final AttendanceStatus status;

  factory Attendance.fromMap(String id, Map<String, dynamic> data) {
    return Attendance(
      id: id,
      employeeId: data['employeeId'] as String? ?? '',
      factoryId: data['factoryId'] as String? ?? '',
      type: AttendanceTypeX.fromString(data['type'] as String? ?? 'in'),
      timestamp: (data['timestamp'] as DateTime?) ?? DateTime.now(),
      lat: (data['lat'] as num?)?.toDouble() ?? 0,
      lng: (data['lng'] as num?)?.toDouble() ?? 0,
      distanceMeters: (data['distanceMeters'] as num?)?.toDouble() ?? 0,
      selfieUrl: data['selfieUrl'] as String? ?? '',
      faceConfidence: (data['faceConfidence'] as num?)?.toDouble() ?? 0,
      status: (data['status'] as String?) == 'manual_review'
          ? AttendanceStatus.manualReview
          : AttendanceStatus.verified,
    );
  }

  Map<String, dynamic> toMap() => {
        'employeeId': employeeId,
        'factoryId': factoryId,
        'type': type.value,
        'timestamp': timestamp,
        'lat': lat,
        'lng': lng,
        'distanceMeters': distanceMeters,
        'selfieUrl': selfieUrl,
        'faceConfidence': faceConfidence,
        'status': status == AttendanceStatus.verified ? 'verified' : 'manual_review',
      };
}
