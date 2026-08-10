class Doctor {
  final String id;
  final String name;
  final String specialty;
  final String location;
  final int price;
  final double rating;
  final bool available;
  final String? phone;
  final String? bio;
  final String? gender;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.location,
    required this.price,
    required this.rating,
    required this.available,
    this.phone,
    this.bio,
    this.gender,
  });

  factory Doctor.fromMap(Map<String, dynamic> map) {
    return Doctor(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      specialty: map['specialty'] ?? '',
      location: map['location'] ?? '',
      price: map['price'] ?? 0,
      rating: (map['rating'] ?? 0).toDouble(),
      available: map['available'] ?? false,
      phone: map['phone'],
      bio: map['bio'],
      gender: map['gender'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name, 'specialty': specialty, 'location': location,
      'price': price, 'rating': rating, 'available': available,
      'phone': phone, 'bio': bio, 'gender': gender,
    };
  }
}