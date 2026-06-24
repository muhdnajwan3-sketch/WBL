import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/booking_model.dart';
import '../services/supabase_service.dart';

class BookingController extends ChangeNotifier {
  List<Booking> myBookings = [];
  List<Booking> allBookings = [];
  List<String> bookedSlotKeys = [];
  bool loading = false;
  RealtimeChannel? _realtimeChannel;
  Timer? _realtimeDebounce;
  String? _watchedBookingDate;
  bool _reconcilingExpiredBookings = false;

  void startRealtime() {
    if (_realtimeChannel != null) return;
    _realtimeChannel = Supabase.instance.client
        .channel('student-bookings-live')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'bookings',
          callback: (_) => _scheduleRealtimeRefresh(),
        )
        .subscribe();
  }

  void _scheduleRealtimeRefresh() {
    _realtimeDebounce?.cancel();
    _realtimeDebounce = Timer(const Duration(milliseconds: 250), () async {
      await fetchMyBookings();
      final watchedDate = _watchedBookingDate;
      if (watchedDate != null) {
        try {
          await getBookedSlotsByDate(watchedDate);
        } catch (_) {
          // The periodic refresh in the booking page remains the fallback.
        }
      }
    });
  }

  Future<void> stopRealtime() async {
    _realtimeDebounce?.cancel();
    final channel = _realtimeChannel;
    _realtimeChannel = null;
    if (channel != null) {
      await Supabase.instance.client.removeChannel(channel);
    }
  }

  Future<void> createBooking({
    required String userName,
    required DateTime bookingDate,
    required String startTime,
    required String endTime,
    required int pax,
    required String purpose,
  }) async {
    loading = true;
    notifyListeners();

    try {
      // Validate slot duration: must be exactly 1 hour
      DateTime parseTime(String t) {
        final parts = t.split(':');
        final h = int.parse(parts[0]);
        final m = int.parse(parts[1]);
        return DateTime(0, 1, 1, h, m);
      }

      final startDt = parseTime(startTime);
      final endDt = parseTime(endTime);
      final expectedEnd = startDt.add(const Duration(hours: 1));
      if (!(endDt.hour == expectedEnd.hour &&
          endDt.minute == expectedEnd.minute)) {
        throw Exception('Tempoh slot mesti tepat satu jam.');
      }

      // Get current supabase user and their id
      final supaUser = Supabase.instance.client.auth.currentUser;
      if (supaUser == null) {
        throw Exception('Pengguna tidak disahkan.');
      }
      final currentUserId = supaUser.id;

      final slotAvailable = await SupabaseService.isSlotAvailable(
        bookingDate,
        startTime,
        endTime,
      );
      if (!slotAvailable) {
        throw Exception('Slot ini telah ditempah.');
      }

      final canBookToday = await SupabaseService.canUserBookToday(bookingDate);
      if (!canBookToday) {
        throw Exception('Anda hanya boleh membuat satu tempahan setiap hari.');
      }

      // Validate that the booking time is still valid (not in the past)
      final bookingDateString =
          '${bookingDate.year.toString().padLeft(4, '0')}-${bookingDate.month.toString().padLeft(2, '0')}-${bookingDate.day.toString().padLeft(2, '0')}';
      final isTimeValid = await SupabaseService.isBookingTimeValid(
        bookingDateString,
        startTime,
      );
      if (!isTimeValid) {
        throw Exception('Slot masa ini telah tamat. Sila pilih waktu lain.');
      }

      final booking = Booking(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: currentUserId,
        userName: userName,
        bookingDate: bookingDate,
        startTime: startTime,
        endTime: endTime,
        pax: pax,
        status: 'pending',
        purpose: purpose,
        createdAt: DateTime.now(),
      );

      await SupabaseService.createBooking(booking);
      await fetchMyBookings(currentUserId);

      loading = false;
      notifyListeners();
    } catch (e) {
      loading = false;
      notifyListeners();

      final errorText = e.toString().toLowerCase();
      if (errorText.contains('unique_active_booking_slot')) {
        throw Exception('Slot ini telah ditempah.');
      }
      if (errorText.contains('unique_user_one_booking_per_day')) {
        throw Exception('Anda hanya boleh membuat satu tempahan setiap hari.');
      }

      throw Exception(
        errorText.contains('this slot is already booked') ||
                errorText.contains('you can only make one booking per day')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Gagal membuat tempahan: $e',
      );
    }
  }

  Future<void> fetchMyBookings([String? userId]) async {
    try {
      String uid =
          userId ?? Supabase.instance.client.auth.currentUser?.id ?? '';
      if (uid.isEmpty) {
        debugPrint('No authenticated user for fetching bookings');
        myBookings = [];
        notifyListeners();
        return;
      }
      final response = await SupabaseService.fetchUserBookings(uid);
      final bookings = response
          .map((json) => Booking.fromMap(json as Map<String, dynamic>))
          .toList();
      myBookings = await _cancelApprovedBookingsWithoutCheckout(bookings);
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching bookings: $e');
    }
  }

  bool _hasBookingEnded(Booking booking) {
    final parts = booking.endTime.split(':');
    if (parts.length < 2) return false;
    final endAt = DateTime(
      booking.bookingDate.year,
      booking.bookingDate.month,
      booking.bookingDate.day,
      int.tryParse(parts[0]) ?? 0,
      int.tryParse(parts[1]) ?? 0,
    );
    return !endAt.isAfter(DateTime.now());
  }

  Future<List<Booking>> _cancelApprovedBookingsWithoutCheckout(
    List<Booking> bookings,
  ) async {
    if (_reconcilingExpiredBookings) return bookings;
    _reconcilingExpiredBookings = true;
    final reconciled = [...bookings];

    try {
      for (var index = 0; index < reconciled.length; index++) {
        final booking = reconciled[index];
        if (booking.status != 'approved' || !_hasBookingEnded(booking)) {
          continue;
        }

        try {
          final checkouts = await SupabaseService.fetchCheckoutsByBooking(
            booking.id,
          );
          if (checkouts.isNotEmpty) continue;

          final cancelled = await SupabaseService.cancelExpiredApprovedBooking(
            booking.id,
          );
          if (cancelled) {
            reconciled[index] = booking.copyWith(status: 'cancelled');
          }
        } catch (e) {
          debugPrint('Auto-cancel check failed for ${booking.id}: $e');
        }
      }
    } finally {
      _reconcilingExpiredBookings = false;
    }

    return reconciled;
  }

  Future<void> fetchAllBookings() async {
    try {
      final response = await SupabaseService.fetchAllBookings();
      final bookings = response
          .map((json) => Booking.fromMap(json as Map<String, dynamic>))
          .toList();
      allBookings = bookings;
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching all bookings: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getBookedSlotsByDate(
    String bookingDate,
  ) async {
    _watchedBookingDate = bookingDate;
    try {
      final data = await Supabase.instance.client.rpc(
        'get_booked_slots_by_date',
        params: {'p_booking_date': bookingDate},
      );
      final response = List<Map<String, dynamic>>.from(data as List);
      bookedSlotKeys = response
          .map(
            (slot) =>
                '${slot['start_time']?.toString() ?? ''}-${slot['end_time']?.toString() ?? ''}',
          )
          .toList();
      notifyListeners();
      return response;
    } catch (e) {
      debugPrint('Error fetching booked slots: $e');
      bookedSlotKeys = [];
      notifyListeners();
      rethrow;
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    loading = true;
    notifyListeners();

    try {
      await SupabaseService.cancelBookingByUser(bookingId);
      await fetchMyBookings();
      loading = false;
      notifyListeners();
    } catch (e) {
      loading = false;
      notifyListeners();
      throw Exception('Gagal membatalkan tempahan: $e');
    }
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    try {
      await SupabaseService.updateBookingStatus(bookingId, status);
      await fetchAllBookings();
    } catch (e) {
      debugPrint('Error updating booking status: $e');
      throw Exception('Gagal mengemas kini status tempahan: $e');
    }
  }

  Future<void> completeBookingAfterCheckout(String bookingId) async {
    try {
      await SupabaseService.completeBookingAfterCheckout(bookingId);
      debugPrint('Booking marked as completed');
      await fetchMyBookings();
    } catch (e) {
      debugPrint('COMPLETE BOOKING ERROR: $e');
      throw Exception('Gagal mengemas kini status tempahan: $e');
    }
  }
}
