import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

class SupabaseService {
  static bool get isConfigured =>
      SupabaseConfig.url.isNotEmpty && SupabaseConfig.anonKey.isNotEmpty;

  static Future<void> init() async {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.anonKey,
      );
      debugPrint('✓ Supabase initialized successfully');
    } catch (e) {
      debugPrint('✗ Supabase init error: $e');
    }
  }

  static SupabaseClient get client => Supabase.instance.client;

  static Future<bool> testConnection() async {
    try {
      await client.from('profiles').select().limit(1);
      debugPrint('✓ Database connection successful');
      return true;
    } catch (e) {
      debugPrint('✗ Database connection failed: $e');
      return false;
    }
  }

  static Future<AuthResponse> signIn(String email, String password) async {
    try {
      final response = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      debugPrint('✓ Sign in successful: ${response.user?.email}');
      return response;
    } catch (e) {
      debugPrint('✗ Sign in error: $e');
      rethrow;
    }
  }

  static Future<AuthResponse> signUp(
    String email,
    String password, {
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await client.auth.signUp(
        email: email,
        password: password,
        data: metadata ?? {},
      );
      debugPrint('✓ Sign up successful: ${response.user?.email}');
      return response;
    } catch (e) {
      debugPrint('✗ Sign up error: $e');
      rethrow;
    }
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  static Future<List<Map<String, dynamic>>> fetchProfile(String email) async {
    final response = await client
        .from('profiles')
        .select('full_name, email')
        .eq('email', email)
        .limit(1);

    return List<Map<String, dynamic>>.from(response as List);
  }

  static Future<bool> isSlotAvailable(
    DateTime bookingDate,
    String startTime,
    String endTime,
  ) async {
    final dateString = bookingDate.toIso8601String().split('T').first;
    final response = await client.rpc(
      'is_slot_available',
      params: {
        'p_booking_date': dateString,
        'p_start_time': startTime,
        'p_end_time': endTime,
      },
    );

    return _parseRpcBool(response);
  }

  static Future<bool> canUserBookToday(DateTime bookingDate) async {
    final dateString = bookingDate.toIso8601String().split('T').first;
    final response = await client.rpc(
      'can_user_book_today',
      params: {'p_booking_date': dateString},
    );

    return _parseRpcBool(response);
  }

  static Future<bool> isBookingTimeValid(
    String bookingDate,
    String startTime,
  ) async {
    try {
      final response = await client.rpc(
        'is_booking_time_valid',
        params: {'p_booking_date': bookingDate, 'p_start_time': startTime},
      );
      return _parseRpcBool(response);
    } catch (e) {
      debugPrint('✗ Booking time validation error: $e');
      return false;
    }
  }

  static bool _parseRpcBool(dynamic response) {
    if (response is bool) return response;
    if (response is String) return response.toLowerCase() == 'true';
    if (response is num) return response != 0;
    if (response is List && response.isNotEmpty) {
      return _parseRpcBool(response.first);
    }
    if (response is Map && response.isNotEmpty) {
      return _parseRpcBool(response.values.first);
    }
    return false;
  }

  static Future<void> createBooking(dynamic booking) async {
    try {
      final data = {
        'user_id': booking.userId,
        'booking_date': booking.bookingDate.toIso8601String().split('T').first,
        'start_time': booking.startTime,
        'end_time': booking.endTime,
        'purpose': booking.purpose ?? '',
        'pax': booking.pax,
        'status': booking.status,
      };
      await client.from('bookings').insert(data);
      debugPrint('✓ Booking created successfully');
    } catch (e) {
      debugPrint('✗ Create booking error: $e');
      rethrow;
    }
  }

  static Future<List<dynamic>> fetchAllBookings() async {
    try {
      final response = await client
          .from('bookings')
          .select()
          .neq('status', 'cancelled')
          .order('booking_date', ascending: true);
      debugPrint('✓ Fetched all bookings: ${response.length} records');
      return response as List;
    } catch (e) {
      debugPrint('✗ Fetch bookings error: $e');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchBookedSlotsByDate(
    String bookingDate,
  ) async {
    try {
      final response = await client
          .from('bookings')
          .select('start_time, end_time, status')
          .eq('booking_date', bookingDate)
          .eq('status', ['pending', 'approved']);
      debugPrint('✓ Fetched booked slots for $bookingDate');
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      debugPrint('✗ Fetch booked slots error: $e');
      rethrow;
    }
  }

  static Future<List<dynamic>> fetchUserBookings(String userId) async {
    try {
      final response = await client
          .from('bookings')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      debugPrint('✓ Fetched user bookings: ${response.length} records');
      return response as List;
    } catch (e) {
      debugPrint('✗ Fetch user bookings error: $e');
      rethrow;
    }
  }

  static Future<void> completeBookingAfterCheckout(String bookingId) async {
    try {
      final response = await client.rpc(
        'complete_booking_after_checkout',
        params: {'p_booking_id': bookingId},
      );
      debugPrint('✓ RPC complete_booking_after_checkout response: $response');
    } catch (e) {
      debugPrint('COMPLETE BOOKING ERROR: $e');
      rethrow;
    }
  }

  static Future<void> updateBookingStatus(
    String bookingId,
    String status,
  ) async {
    try {
      await client
          .from('bookings')
          .update({
            'status': status,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', bookingId);
      debugPrint('✓ Booking status updated to: $status');
    } catch (e) {
      debugPrint('✗ Update booking status error: $e');
      rethrow;
    }
  }

  static Future<void> cancelBookingByUser(String bookingId) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak disahkan');
    }

    final updated = await client
        .from('bookings')
        .update({
          'status': 'cancelled',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', bookingId)
        .eq('user_id', userId)
        .inFilter('status', ['pending', 'approved'])
        .select('id')
        .maybeSingle();

    if (updated == null) {
      throw Exception(
        'Tempahan ini tidak boleh dibatalkan atau statusnya telah berubah.',
      );
    }
  }

  static Future<bool> cancelExpiredApprovedBooking(String bookingId) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return false;

    final updated = await client
        .from('bookings')
        .update({
          'status': 'cancelled',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', bookingId)
        .eq('user_id', userId)
        .eq('status', 'approved')
        .select('id')
        .maybeSingle();

    return updated != null;
  }

  static Future<void> upsertProfile(
    String name,
    String email, {
    String? userId,
  }) async {
    try {
      final existing = await client
          .from('profiles')
          .select()
          .eq('email', email)
          .limit(1);

      final rows = List<Map<String, dynamic>>.from(existing as List);

      if (rows.isEmpty) {
        final data = {'full_name': name, 'email': email, 'role': 'user'};
        if (userId != null) {
          data['id'] = userId;
        }
        await client.from('profiles').insert(data);
      } else {
        await client
            .from('profiles')
            .update({'full_name': name})
            .eq('email', email);
      }
    } catch (e) {
      debugPrint('✗ Error upserting profile: $e');
      rethrow;
    }
  }

  static Future<void> resetPasswordForEmail(
    String email, {
    String? redirectTo,
  }) async {
    try {
      await client.auth.resetPasswordForEmail(email, redirectTo: redirectTo);
      debugPrint('✓ Password reset email sent to $email');
    } catch (e) {
      debugPrint('✗ Password reset error: $e');
      rethrow;
    }
  }

  static Future<void> sendPasswordResetEmail(String email) async {
    return resetPasswordForEmail(email);
  }

  static Future<void> updateUserPassword(String newPassword) async {
    try {
      await client.auth.updateUser(UserAttributes(password: newPassword));
      debugPrint('✓ Password updated successfully');
    } catch (e) {
      debugPrint('✗ Update password error: $e');
      rethrow;
    }
  }

  static Future<void> exchangeCodeForSession(String code) async {
    try {
      await client.auth.exchangeCodeForSession(code);
      debugPrint('✓ Code exchanged for session successfully');
    } catch (e) {
      debugPrint('✗ Exchange code for session error: $e');
      rethrow;
    }
  }

  // Complaint methods
  static Future<void> submitComplaint({
    required String userId,
    required String complaintText,
    String? bookingId,
  }) async {
    try {
      await client.from('complaints').insert({
        'user_id': userId,
        'booking_id': bookingId,
        'complaint_text': complaintText,
        'status': 'open',
      });
      debugPrint('✓ Complaint submitted successfully');
    } catch (e) {
      debugPrint('✗ Submit complaint error: $e');
      rethrow;
    }
  }

  static Future<List<dynamic>> fetchUserComplaints(String userId) async {
    try {
      final response = await client
          .from('complaints')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      debugPrint('✓ Fetched user complaints: ${response.length} records');
      return response as List;
    } catch (e) {
      debugPrint('✗ Fetch complaints error: $e');
      rethrow;
    }
  }

  // Checkout methods
  static Future<String> uploadCheckoutPhoto(
    Uint8List fileBytes,
    String bookingId,
  ) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = '${bookingId}_$timestamp.jpg';

      await client.storage
          .from('checkout_photos')
          .uploadBinary(
            path,
            fileBytes,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      final publicUrl = client.storage
          .from('checkout_photos')
          .getPublicUrl(path);
      debugPrint('✓ Photo uploaded successfully: $publicUrl');
      return publicUrl;
    } catch (e) {
      debugPrint('✗ Upload photo error: $e');
      rethrow;
    }
  }

  static Future<void> submitCheckout({
    required String bookingId,
    required String photoUrl,
    String? note,
  }) async {
    try {
      await client.from('checkouts').insert({
        'booking_id': bookingId,
        'photo_url': photoUrl,
        'note': note,
      });
      debugPrint('✓ Checkout submitted successfully');
    } catch (e) {
      debugPrint('✗ Submit checkout error: $e');
      rethrow;
    }
  }

  static Future<List<dynamic>> fetchCheckoutsByBooking(String bookingId) async {
    try {
      final response = await client
          .from('checkouts')
          .select()
          .eq('booking_id', bookingId)
          .order('created_at', ascending: false);
      debugPrint('✓ Fetched checkouts for booking: ${response.length} records');
      return response as List;
    } catch (e) {
      debugPrint('✗ Fetch checkouts error: $e');
      rethrow;
    }
  }
}
