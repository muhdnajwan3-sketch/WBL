import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/checkout_model.dart';
import '../services/supabase_service.dart';

class CheckoutController extends ChangeNotifier {
  List<Checkout> checkouts = [];
  bool loading = false;

  Future<String> uploadCheckoutPhoto(XFile photoFile, String bookingId) async {
    try {
      final photoBytes = await photoFile.readAsBytes();
      final photoUrl = await SupabaseService.uploadCheckoutPhoto(
        photoBytes,
        bookingId,
      );
      return photoUrl;
    } catch (e) {
      debugPrint('✗ uploadCheckoutPhoto error: $e');
      rethrow;
    }
  }

  Future<void> completeBooking(String bookingId) async {
    try {
      await SupabaseService.updateBookingStatus(bookingId, 'completed');
    } catch (e) {
      debugPrint('✗ completeBooking error: $e');
      rethrow;
    }
  }

  Future<void> submitCheckout({
    required String bookingId,
    required String photoUrl,
    String? note,
  }) async {
    loading = true;
    notifyListeners();

    try {
      await SupabaseService.submitCheckout(
        bookingId: bookingId,
        photoUrl: photoUrl,
        note: note,
      );

      loading = false;
      notifyListeners();
    } catch (e) {
      loading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> submitCheckoutAndComplete({
    required String bookingId,
    required String photoUrl,
    String? note,
  }) async {
    loading = true;
    notifyListeners();

    try {
      await SupabaseService.submitCheckout(
        bookingId: bookingId,
        photoUrl: photoUrl,
        note: note,
      );

      try {
        await SupabaseService.updateBookingStatus(bookingId, 'completed');
        debugPrint('Booking status updated to completed');
      } catch (e) {
        debugPrint('✗ Booking status update failed: $e');
        throw Exception('update_error: $e');
      }

      loading = false;
      notifyListeners();
    } catch (e) {
      loading = false;
      notifyListeners();
      debugPrint('✗ submitCheckoutAndComplete error: $e');
      rethrow;
    }
  }

  Future<bool> hasCheckout(String bookingId) async {
    try {
      final checkouts = await SupabaseService.fetchCheckoutsByBooking(
        bookingId,
      );
      return checkouts.isNotEmpty;
    } catch (e) {
      debugPrint('✗ hasCheckout error: $e');
      return false;
    }
  }

  Future<void> fetchCheckoutsByBooking(String bookingId) async {
    loading = true;
    notifyListeners();

    try {
      final fetchedData = await SupabaseService.fetchCheckoutsByBooking(
        bookingId,
      );
      checkouts = fetchedData
          .map((item) => Checkout.fromMap(item as Map<String, dynamic>))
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
