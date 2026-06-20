class Checkout {
  final String id;
  final String bookingId;
  final String photoUrl;
  final String? note;
  final DateTime createdAt;

  Checkout({
    required this.id,
    required this.bookingId,
    required this.photoUrl,
    this.note,
    required this.createdAt,
  });

  factory Checkout.fromMap(Map<String, dynamic> map) {
    final createdAtStr = map['created_at']?.toString() ?? '';
    DateTime parsedCreatedAt = DateTime.now();
    if (createdAtStr.isNotEmpty) {
      parsedCreatedAt = DateTime.tryParse(createdAtStr) ?? parsedCreatedAt;
    }

    return Checkout(
      id: map['id']?.toString() ?? '',
      bookingId: map['booking_id']?.toString() ?? '',
      photoUrl: map['photo_url']?.toString() ?? '',
      note: map['note']?.toString(),
      createdAt: parsedCreatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {'booking_id': bookingId, 'photo_url': photoUrl, 'note': note};
  }
}
