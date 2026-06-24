// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../controllers/booking_controller.dart';
import '../controllers/complaint_controller.dart';
import '../controllers/checkout_controller.dart';
import '../models/user_model.dart';
import 'complaint_page.dart';
import 'checkout_page.dart';

class MyBookingsPage extends StatefulWidget {
  final AppUser user;
  final BookingController bookingController;
  final ComplaintController complaintController;
  final CheckoutController checkoutController;
  final bool embedded;

  const MyBookingsPage({
    super.key,
    required this.user,
    required this.bookingController,
    required this.complaintController,
    required this.checkoutController,
    this.embedded = false,
  });

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  void _loadBookings() {
    widget.bookingController.fetchMyBookings();
  }

  void _cancelBooking(String bookingId, {required bool wasApproved}) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Batalkan tempahan?'),
        content: Text(
          wasApproved
              ? 'Tempahan ini telah diluluskan oleh pentadbir. Adakah anda pasti mahu membatalkannya? Slot ini akan dibuka semula kepada pelajar lain.'
              : 'Adakah anda pasti ingin membatalkan tempahan ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await widget.bookingController.cancelBooking(bookingId);
                if (mounted) {
                  Navigator.pop(dialogContext);
                  _loadBookings();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tempahan berjaya dibatalkan.'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              }
            },
            child: const Text('Ya', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.embedded ? Colors.transparent : null,
      appBar: widget.embedded
          ? null
          : AppBar(
              title: const Text('Tempahan saya'),
              centerTitle: true,
              toolbarHeight: 68,
              elevation: 0,
              backgroundColor: AppTheme.darkRed,
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadBookings,
                ),
              ],
            ),
      body: ListenableBuilder(
        listenable: widget.bookingController,
        builder: (context, _) {
          final bookings = widget.bookingController.myBookings;

          if (widget.bookingController.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (bookings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 64,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tiada tempahan',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Anda belum membuat sebarang tempahan',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: bookings.length,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemBuilder: (context, index) {
              final booking = bookings[index];
              return Card(
                elevation: 0,
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFF0E8E7)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Booking info
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${booking.bookingDate.day}/${booking.bookingDate.month}/${booking.bookingDate.year}',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${booking.startTime.substring(0, 5)} – ${booking.endTime.substring(0, 5)}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                booking.status,
                              ).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _getStatusLabel(booking.status),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _getStatusColor(booking.status),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        booking.purpose ?? 'Tujuan tidak dinyatakan',
                        style: TextStyle(color: Colors.grey.shade700),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      // Action buttons
                      Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: const Text('Maklumat tempahan'),
                                    content: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _buildDetailRow(
                                            'ID:',
                                            booking.id.substring(0, 8),
                                          ),
                                          _buildDetailRow(
                                            'Tarikh:',
                                            '${booking.bookingDate.day}/${booking.bookingDate.month}/${booking.bookingDate.year}',
                                          ),
                                          _buildDetailRow(
                                            'Waktu:',
                                            '${booking.startTime} - ${booking.endTime}',
                                          ),
                                          _buildDetailRow(
                                            'Bilangan orang:',
                                            '${booking.pax}',
                                          ),
                                          _buildDetailRow(
                                            'Status:',
                                            _getStatusLabel(booking.status),
                                          ),
                                          if (booking.purpose != null)
                                            _buildDetailRow(
                                              'Tujuan:',
                                              booking.purpose!,
                                            ),
                                        ],
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext),
                                        child: const Text('Tutup'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: const Icon(Icons.info_outline, size: 18),
                              label: const Text('Lihat'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.primaryRed,
                                side: const BorderSide(
                                  color: AppTheme.primaryRed,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 9),
                          if (booking.status == 'pending' ||
                              booking.status == 'approved')
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: OutlinedButton.icon(
                                onPressed: () => _cancelBooking(
                                  booking.id,
                                  wasApproved: booking.status == 'approved',
                                ),
                                icon: const Icon(
                                  Icons.cancel_outlined,
                                  size: 18,
                                ),
                                label: const Text('Batal'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.primaryRed,
                                  side: const BorderSide(color: Colors.red),
                                ),
                              ),
                            ),
                          if (booking.status == 'pending' ||
                              booking.status == 'approved')
                            const SizedBox(height: 9),
                          if (booking.canCheckout)
                            FutureBuilder<bool>(
                              future: widget.checkoutController.hasCheckout(
                                booking.id,
                              ),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return const SizedBox(
                                    width: double.infinity,
                                    height: 46,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  );
                                }

                                if (snapshot.data == true) {
                                  return const SizedBox.shrink();
                                }

                                return SizedBox(
                                  width: double.infinity,
                                  height: 46,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.of(context)
                                          .push<bool>(
                                            MaterialPageRoute(
                                              builder: (_) => CheckoutPage(
                                                checkoutController:
                                                    widget.checkoutController,
                                                booking: booking,
                                              ),
                                            ),
                                          )
                                          .then((checkoutCompleted) {
                                            if (checkoutCompleted == true) {
                                              _loadBookings();
                                            }
                                          });
                                    },
                                    icon: const Icon(
                                      Icons.camera_alt_outlined,
                                      size: 18,
                                    ),
                                    label: const Text('Daftar keluar'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green.shade600,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                );
                              },
                            ),
                          if (booking.canCheckout) const SizedBox(height: 9),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ComplaintPage(
                                      complaintController:
                                          widget.complaintController,
                                      bookingId: booking.id,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.report_problem_outlined,
                                size: 18,
                              ),
                              label: const Text('Aduan'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.orange.shade800,
                                side: BorderSide(color: Colors.orange.shade700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'cancelled':
        return Colors.grey;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      case 'completed':
        return AppTheme.primaryRed;
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'approved':
        return 'Diluluskan';
      case 'cancelled':
        return 'Dibatalkan';
      case 'pending':
        return 'Menunggu';
      case 'rejected':
        return 'Ditolak';
      case 'completed':
        return 'Selesai';
      default:
        return status;
    }
  }
}
