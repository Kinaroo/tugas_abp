sealed class Failure {
  const Failure(this.message);
  final String message;
  @override
  String toString() => '$runtimeType($message)';
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

class GeofenceFailure extends Failure {
  const GeofenceFailure(super.message, {required this.distanceMeters});
  final double distanceMeters;
}

class FaceDetectionFailure extends Failure {
  const FaceDetectionFailure(super.message, {required this.reason});
  final FaceFailureReason reason;
}

enum FaceFailureReason { noFace, multipleFaces, eyesClosed, tooBlurry, tooDark }

class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}
