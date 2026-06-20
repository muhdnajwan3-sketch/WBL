class Booking {
  final String id;
  final String userId;
  final String userName;
  final DateTime bookingDate;
  final String startTime; // e.g. "08:00"
  final String endTime; // e.g. "09:00"
  final int pax;
  final String status; // pending, approved, completed, cancelled
  final String? purpose;
  final String? adminNote;
  final String? approvedBy;
  final String? approvedAt;
  final DateTime createdAt;
  final String? updatedAt;

  Booking({
    required this.id,
    required this.userId,
    required this.userName,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.pax,
    this.status = 'pending',
    this.purpose,
    this.adminNote,
    this.approvedBy,
    this.approvedAt,
    required this.createdAt,
    this.updatedAt,
  });

  factory Booking.fromMap(Map<String, dynamic> map) {
    // Helper to safely parse int pax
    int parsePax(dynamic v) {
      if (v == null) return 1;
      if (v is int) return v;
      return int.tryParse(v.toString()) ?? 1;
    }

    final bookingDateStr = map['booking_date']?.toString() ?? '';
    DateTime parsedBookingDate = DateTime.now();
    if (bookingDateStr.isNotEmpty) {
      parsedBookingDate =
          DateTime.tryParse(bookingDateStr) ?? parsedBookingDate;
    }

    final createdAtStr = map['created_at']?.toString() ?? '';
    DateTime parsedCreatedAt = DateTime.now();
    if (createdAtStr.isNotEmpty) {
      parsedCreatedAt = DateTime.tryParse(createdAtStr) ?? parsedCreatedAt;
    }

    return Booking(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      userName: map['user_name']?.toString() ?? '',
      bookingDate: parsedBookingDate,
      startTime: map['start_time']?.toString() ?? '',
      endTime: map['end_time']?.toString() ?? '',
      pax: parsePax(map['pax']),
      status: map['status']?.toString() ?? 'pending',
      purpose: map['purpose']?.toString(),
      adminNote: map['admin_note']?.toString(),
      approvedBy: map['approved_by']?.toString(),
      approvedAt: map['approved_at']?.toString(),
      createdAt: parsedCreatedAt,
      updatedAt: map['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'booking_date': bookingDate.toIso8601String(),
      'start_time': startTime,
      'end_time': endTime,
      'pax': pax,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };

    if (purpose != null) json['purpose'] = purpose;
    // admin fields are managed by admin; do not include them on create
    if (updatedAt != null) json['updated_at'] = updatedAt;

    return json;
  }

  Booking copyWith({
    String? id,
    String? userId,
    String? userName,
    DateTime? bookingDate,
    String? startTime,
    String? endTime,
    int? pax,
    String? status,
    String? purpose,
    String? adminNote,
    String? approvedBy,
    String? approvedAt,
    DateTime? createdAt,
    String? updatedAt,
  }) => Booking(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    userName: userName ?? this.userName,
    bookingDate: bookingDate ?? this.bookingDate,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    pax: pax ?? this.pax,
    status: status ?? this.status,
    purpose: purpose ?? this.purpose,
    adminNote: adminNote ?? this.adminNote,
    approvedBy: approvedBy ?? this.approvedBy,
    approvedAt: approvedAt ?? this.approvedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  bool get canCheckout => status == 'approved';
}
