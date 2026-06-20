class Complaint {
  final String id;
  final String userId;
  final String? bookingId;
  final String complaintText;
  final String status; // open, resolved
  final String? adminReply;
  final String? resolvedBy;
  final String? resolvedAt;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Complaint({
    required this.id,
    required this.userId,
    this.bookingId,
    required this.complaintText,
    this.status = 'open',
    this.adminReply,
    this.resolvedBy,
    this.resolvedAt,
    required this.createdAt,
    this.updatedAt,
  });

  factory Complaint.fromMap(Map<String, dynamic> map) {
    final createdAtStr = map['created_at']?.toString() ?? '';
    DateTime parsedCreatedAt = DateTime.now();
    if (createdAtStr.isNotEmpty) {
      parsedCreatedAt = DateTime.tryParse(createdAtStr) ?? parsedCreatedAt;
    }

    final updatedAtStr = map['updated_at']?.toString();
    DateTime? parsedUpdatedAt;
    if (updatedAtStr != null && updatedAtStr.isNotEmpty) {
      parsedUpdatedAt = DateTime.tryParse(updatedAtStr);
    }

    return Complaint(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      bookingId: map['booking_id']?.toString(),
      complaintText: map['complaint_text']?.toString() ?? '',
      status: map['status']?.toString() ?? 'open',
      adminReply: map['admin_reply']?.toString(),
      resolvedBy: map['resolved_by']?.toString(),
      resolvedAt: map['resolved_at']?.toString(),
      createdAt: parsedCreatedAt,
      updatedAt: parsedUpdatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'booking_id': bookingId,
      'complaint_text': complaintText,
      'status': status,
    };
  }
}
