import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  Color _statusColor() {
    switch (status) {
      case 'pending':
        return const Color(0xFFFB8C00);
      case 'approved':
        return const Color(0xFF43A047);
      case 'rejected':
        return const Color(0xFFE53935);
      case 'cancelled':
        return Colors.grey;
      case 'completed':
        return AppTheme.primaryRed;
      case 'open':
        return const Color(0xFFFB8C00);
      case 'resolved':
        return const Color(0xFF43A047);
      default:
        return const Color(0xFF6B7280);
    }
  }

  String _statusLabel() {
    switch (status) {
      case 'pending':
        return 'Menunggu';
      case 'approved':
        return 'Diluluskan';
      case 'rejected':
        return 'Ditolak';
      case 'cancelled':
        return 'Dibatalkan';
      case 'completed':
        return 'Selesai';
      case 'open':
        return 'Terbuka';
      case 'resolved':
        return 'Selesai';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
