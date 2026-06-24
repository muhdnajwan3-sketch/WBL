import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/checkout_controller.dart';
import '../models/booking_model.dart';
import '../widgets/primary_button.dart';

class CheckoutPage extends StatefulWidget {
  final CheckoutController checkoutController;
  final Booking booking;

  const CheckoutPage({
    super.key,
    required this.checkoutController,
    required this.booking,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;
  late TextEditingController _noteController;
  bool _isSubmitting = false;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _selectedImage = pickedFile;
          _selectedImageBytes = bytes;
        });
      }
    } catch (e) {
      debugPrint('✗ Gagal memilih gambar: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memilih gambar: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _submitCheckout() async {
    if (_selectedImage == null || _selectedImageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sila pilih gambar bukti daftar keluar.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final photoUrl = await widget.checkoutController.uploadCheckoutPhoto(
        _selectedImage!,
        widget.booking.id,
      );

      await widget.checkoutController.submitCheckoutAndComplete(
        bookingId: widget.booking.id,
        photoUrl: photoUrl,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Maklumat daftar keluar berjaya dihantar.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      debugPrint('✗ Checkout error: $e');
      if (mounted) {
        String errorMsg = 'Gagal menghantar maklumat daftar keluar.';
        final message = e.toString().toLowerCase();
        if (message.contains('update_error')) {
          errorMsg = 'Gagal mengemas kini status tempahan.';
        } else if (message.contains('upload_error')) {
          errorMsg = 'Gagal memuat naik gambar.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar keluar'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppTheme.darkRed,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Booking details
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.lightRed,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primaryRed.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Maklumat tempahan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryRed,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      'Tarikh:',
                      '${widget.booking.bookingDate.day}/${widget.booking.bookingDate.month}/${widget.booking.bookingDate.year}',
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      'Waktu:',
                      '${widget.booking.startTime} - ${widget.booking.endTime}',
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      'Tujuan:',
                      widget.booking.purpose ?? 'Tujuan tidak dinyatakan',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Photo section
              Text(
                'Gambar bukti',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (_selectedImageBytes != null)
                Container(
                  width: double.infinity,
                  height: 250,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: MemoryImage(_selectedImageBytes!),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.topRight,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          iconSize: 16,
                          onPressed: () => setState(() {
                            _selectedImage = null;
                            _selectedImageBytes = null;
                          }),
                        ),
                      ),
                    ],
                  ),
                )
              else
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 150,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppTheme.primaryRed,
                        width: 2,
                        style: BorderStyle.solid,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: AppTheme.lightRed,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.camera_alt,
                          size: 48,
                          color: AppTheme.primaryRed,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Tekan untuk ambil gambar',
                          style: TextStyle(
                            color: AppTheme.primaryRed,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),

              // Note section
              Text(
                'Catatan (pilihan)',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _noteController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Masukkan catatan atau maklumat tambahan...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppTheme.primaryRed,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                label: _isSubmitting
                    ? 'Sedang menghantar...'
                    : 'Hantar maklumat daftar keluar',
                onPressed: _isSubmitting ? null : _submitCheckout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
