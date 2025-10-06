import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/brew.dart';
import '../models/work_log.dart';

class DatabaseService {
  final _db = FirebaseFirestore.instance;

  // --- ROLES ---
  DocumentReference<Map<String, dynamic>> _roleDoc(String uid) =>
      _db.collection('roles').doc(uid);

  /// true jeśli roles/{uid}.role == "admin"
  Stream<bool> watchIsAdmin(String uid) => _roleDoc(uid).snapshots().map(
        (s) => (s.data()?['role'] ?? '') == 'admin',
      );

  // --- PROFILES ---
  CollectionReference<Map<String, dynamic>> get _profiles =>
      _db.collection('profiles');

  /// Lista wszystkich profili (UI odfiltruje nie-adminom)
  Stream<List<Brew>> watchProfilesAll() => _profiles
      .orderBy('email')
      .snapshots()
      .map((s) => s.docs.map((d) {
            final m = d.data();
            return Brew(
              id: d.id,
              name: (m['displayName'] ?? '(bez nazwy)') as String,
              email: (m['email'] ?? '') as String,
            );
          }).toList());

  /// Dane profilu (np. status aktywnej pracy)
  Stream<Map<String, dynamic>?> watchProfileData(String uid) =>
      _profiles.doc(uid).snapshots().map((d) => d.data());

  // --- START/STOP pracy + logi ---
  CollectionReference<Map<String, dynamic>> _logsCol(String uid) =>
      _profiles.doc(uid).collection('workLogs');

  Future<void> startWork({
    required String uid,
    required String workType,
    String? note,
  }) async {
    await _profiles.doc(uid).set({
      'active': true,
      'activeStart': Timestamp.fromDate(DateTime.now()),
      'activeWorkType': workType,
      'activeNote': note,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> stopWork({required String uid}) async {
    final doc = await _profiles.doc(uid).get();
    final data = doc.data();
    if (data == null || data['active'] != true || data['activeStart'] == null) {
      throw Exception('Brak aktywnej sesji pracy.');
    }

    final start = (data['activeStart'] as Timestamp).toDate();
    final end = DateTime.now();
    final minutes = end.difference(start).inMinutes;
    final workType = (data['activeWorkType'] ?? 'general') as String?;
    final note = data['activeNote'] as String?;

    await _logsCol(uid).add({
      'start': Timestamp.fromDate(start),
      'end': Timestamp.fromDate(end),
      'minutes': minutes,
      'workType': workType,
      'note': note,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _profiles.doc(uid).update({
      'active': false,
      'activeStart': FieldValue.delete(),
      'activeWorkType': FieldValue.delete(),
      'activeNote': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<WorkLog>> watchUserLogs(String uid) => _logsCol(uid)
      .orderBy('start', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => WorkLog.fromMap(d.id, d.data())).toList());
}
