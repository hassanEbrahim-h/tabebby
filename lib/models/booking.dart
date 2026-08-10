class Booking {
  final String id;
  final String userId;
  final String doctorId;
  final String doctorName;
  final String patientName;
  final String patientPhone;
  final String specialty;
  final String day;
  final String time;
  final int price;
  final String status;
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.userId,
    required this.doctorId,
    required this.doctorName,
    required this.patientName,
    required this.patientPhone,
    required this.specialty,
    required this.day,
    required this.time,
    required this.price,
    required this.status,
    required this.createdAt,
  });

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'] ?? '',
      userId: map['user_id'] ?? '',
      doctorId: map['doctor_id'] ?? '',
      doctorName: map['doctor_name'] ?? '',
      patientName: map['patient_name'] ?? '',
      patientPhone: map['patient_phone'] ?? '',
      specialty: map['specialty'] ?? '',
      day: map['day'] ?? '',
      time: map['time'] ?? '',
      price: map['price'] ?? 0,
      status: map['status'] ?? 'pending',
      createdAt: DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}