import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/complaint_model.dart';
import '../services/supabase_service.dart';

class ComplaintController extends ChangeNotifier {
  List<Complaint> complaints = [];
  bool loading = false;

  Future<void> submitComplaint(
    String complaintText, {
    String? bookingId,
  }) async {
    loading = true;
    notifyListeners();

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('Pengguna tidak sah');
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

  Future<void> fetchMyComplaints() async {
    loading = true;
    notifyListeners();

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('Pengguna tidak sah');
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
