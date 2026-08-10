class Patient {
  final String id;
  final String email;
  final String? name;
  final String? phone;

  Patient({
    required this.id,
    required this.email,
    this.name,
    this.phone,
  });

  factory Patient.fromMap(Map<String, dynamic> map) {
    return Patient(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      name: map['name'],
      phone: map['phone'],
    );
  }
}