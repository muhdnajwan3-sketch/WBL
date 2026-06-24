import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/complaint_model.dart';
import '../services/supabase_service.dart';

class ComplaintController extends ChangeNotifier {
  List<Complaint> complaints = [];
  bool loading = false;
  RealtimeChannel? _realtimeChannel;
  Timer? _realtimeDebounce;

  void startRealtime() {
    if (_realtimeChannel != null) return;
    _realtimeChannel = Supabase.instance.client
        .channel('student-complaints-live')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'complaints',
          callback: (_) {
            _realtimeDebounce?.cancel();
            _realtimeDebounce = Timer(
              const Duration(milliseconds: 250),
              () => fetchMyComplaints(showLoading: false),
            );
          },
        )
        .subscribe();
  }

  Future<void> stopRealtime() async {
    _realtimeDebounce?.cancel();
    final channel = _realtimeChannel;
    _realtimeChannel = null;
    if (channel != null) {
      await Supabase.instance.client.removeChannel(channel);
    }
  }

  Future<void> submitComplaint(
    String complaintText, {
    String? bookingId,
  }) async {
    loading = true;
    notifyListeners();

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('Pengguna tidak disahkan.');
      }

      await SupabaseService.submitComplaint(
        userId: userId,
        bookingId: bookingId,
        complaintText: complaintText,
      );

      loading = false;
      notifyListeners();
    } catch (e) {
      loading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> fetchMyComplaints({bool showLoading = true}) async {
    if (showLoading) {
      loading = true;
      notifyListeners();
    }

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('Pengguna tidak disahkan.');
      }

      final fetchedData = await SupabaseService.fetchUserComplaints(userId);
      complaints = fetchedData
          .map((item) => Complaint.fromMap(item as Map<String, dynamic>))
          .toList();
      loading = false;
      notifyListeners();
    } catch (e) {
      loading = false;
      notifyListeners();
      rethrow;
    }
  }
}
