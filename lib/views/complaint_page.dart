import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

import '../controllers/complaint_controller.dart';
import '../widgets/primary_button.dart';

class ComplaintPage extends StatefulWidget {
  final ComplaintController complaintController;
  final String? bookingId;

  const ComplaintPage({
    super.key,
    required this.complaintController,
    this.bookingId,
  });

  @override
  State<ComplaintPage> createState() => _ComplaintPageState();
}

class _ComplaintPageState extends State<ComplaintPage> {
  late TextEditingController _complaintController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _complaintController = TextEditingController();
  }

  @override
  void dispose() {
    _complaintController.dispose();
    super.dispose();
  }

  Future<void> _submitComplaint() async {
    final text = _complaintController.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sila lengkapkan butiran aduan.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await widget.complaintController.submitComplaint(
        text,
        bookingId: widget.bookingId,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Aduan berjaya dihantar.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghantar aduan: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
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
        title: const Text('Hantar aduan'),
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
              Text(
                'Butiran Aduan',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _complaintController,
                maxLines: 8,
                decoration: InputDecoration(
                  hintText:
                      'Contoh: Dapur kotor, peralatan rosak, atau masalah tempahan.',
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
                label: _isSubmitting ? 'Sedang menghantar...' : 'Hantar aduan',
                onPressed: _isSubmitting ? null : _submitComplaint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
