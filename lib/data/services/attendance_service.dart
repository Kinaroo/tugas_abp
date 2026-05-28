import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/failures.dart';
import '../../core/result.dart';
import '../../core/utils/date_format.dart';
import '../models/attendance.dart';
import '../models/factory_site.dart';

class AttendanceService {
  AttendanceService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('attendance');

  Attendance _fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final raw = Map<String, dynamic>.from(d.data() ?? {});
    final ts = raw['timestamp'];
    return Attendance.fromMap(d.id, {
      ...raw,
      'timestamp': ts is Timestamp ? ts.toDate() : DateTime.now(),
    });
  }

  Stream<List<Attendance>> todayStream(String employeeId) {
    final now = DateTime.now();
    return _col
        .where('employeeId', isEqualTo: employeeId)
        .where('timestamp', isGreaterThanOrEqualTo: startOfDay(now))
        .where('timestamp', isLessThanOrEqualTo: endOfDay(now))
        .orderBy('timestamp')
        .snapshots()
        .map((s) => s.docs.map(_fromDoc).toList());
  }

  Stream<List<Attendance>> historyStream(
    String employeeId, {
    DateTime? from,
    DateTime? to,
    AttendanceType? type,
    int limit = 50,
  }) {
    Query<Map<String, dynamic>> q =
        _col.where('employeeId', isEqualTo: employeeId);
    if (from != null) {
      q = q.where('timestamp', isGreaterThanOrEqualTo: from);
    }
    if (to != null) {
      q = q.where('timestamp', isLessThanOrEqualTo: to);
    }
    if (type != null) {
      q = q.where('type', isEqualTo: type.value);
    }
    return q
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((s) => s.docs.map(_fromDoc).toList());
  }

  Future<Result<String>> createAttendance(Attendance a) async {
    try {
      final doc = await _col.add(a.toMap());
      return Ok(doc.id);
    } catch (e) {
      return Err(NetworkFailure(e.toString()));
    }
  }

  Future<Result<FactorySite>> getFactory(String factoryId) async {
    try {
      final snap = await _firestore.collection('factories').doc(factoryId).get();
      if (!snap.exists) {
        return const Err(NetworkFailure('Factory not found.'));
      }
      return Ok(FactorySite.fromMap(snap.id, snap.data()!));
    } catch (e) {
      return Err(NetworkFailure(e.toString()));
    }
  }
}
