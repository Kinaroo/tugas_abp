import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

import '../../core/failures.dart';
import '../../core/result.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<Result<String>> uploadSelfie({
    required String employeeId,
    required File file,
  }) async {
    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final ref = _storage.ref().child('selfies/$employeeId/$ts.jpg');
      final task = await ref.putFile(file);
      final url = await task.ref.getDownloadURL();
      return Ok(url);
    } catch (e) {
      return Err(NetworkFailure(e.toString()));
    }
  }

  Future<Result<String>> uploadProfilePhoto({
    required String employeeId,
    required File file,
  }) async {
    try {
      final ref = _storage.ref().child('profiles/$employeeId.jpg');
      final task = await ref.putFile(file);
      return Ok(await task.ref.getDownloadURL());
    } catch (e) {
      return Err(NetworkFailure(e.toString()));
    }
  }
}
