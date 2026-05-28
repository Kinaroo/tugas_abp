class Employee {
  const Employee({
    required this.id,
    required this.nik,
    required this.name,
    required this.email,
    required this.role,
    required this.factoryId,
    this.photoUrl,
    this.createdAt,
  });

  final String id;
  final String nik;
  final String name;
  final String email;
  final String role;
  final String factoryId;
  final String? photoUrl;
  final DateTime? createdAt;

  bool get isAdmin => role == 'admin';

  factory Employee.fromMap(String id, Map<String, dynamic> data) {
    return Employee(
      id: id,
      nik: data['nik'] as String? ?? '',
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? 'worker',
      factoryId: data['factoryId'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      createdAt: (data['createdAt'] as DateTime?),
    );
  }

  Map<String, dynamic> toMap() => {
        'nik': nik,
        'name': name,
        'email': email,
        'role': role,
        'factoryId': factoryId,
        if (photoUrl != null) 'photoUrl': photoUrl,
      };

  Employee copyWith({String? name, String? photoUrl}) => Employee(
        id: id,
        nik: nik,
        name: name ?? this.name,
        email: email,
        role: role,
        factoryId: factoryId,
        photoUrl: photoUrl ?? this.photoUrl,
        createdAt: createdAt,
      );
}
