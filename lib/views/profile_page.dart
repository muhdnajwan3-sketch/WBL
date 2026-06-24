(import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';
import '../controllers/auth_controller.dart';
import '../controllers/booking_controller.dart';
import '../controllers/complaint_controller.dart';
import '../controllers/checkout_controller.dart';
import '../services/supabase_service.dart';
import '../widgets/app_card.dart';
import '../widgets/danger_button.dart';
import '../widgets/section_title.dart';
import 'my_bookings_page.dart';
import 'complaint_page.dart';
import 'my_complaints_page.dart';

class ProfilePage extends StatefulWidget {
  final AppUser user;
  final AuthController authController;
  final BookingController? bookingController;
  final ComplaintController complaintController;
  final CheckoutController checkoutController;
  final VoidCallback onLogout;

  const ProfilePage({
    super.key,
    required this.user,
    required this.authController,
    this.bookingController,
    required this.complaintController,
    required this.checkoutController,
    required this.onLogout,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final bookingController = widget.bookingController;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil saya'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppTheme.darkRed,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with gradient
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.secondary,
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white,
                        child: Text(
                          user.fullName.isNotEmpty
                              ? user.fullName[0].toUpperCase()
                              : 'U',
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.fullName.isNotEmpty
                          ? user.fullName
                          : 'Nama tidak tersedia',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),

            // Profile Details
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle(title: 'Maklumat akaun'),
                  const SizedBox(height: 16),
                  _buildProfileCard(
                    icon: Icons.person,
                    title: 'Nama penuh',
                    value: user.fullName.isNotEmpty
                        ? user.fullName
                        : 'Nama tidak tersedia',
                    context: context,
                  ),
                  const SizedBox(height: 12),
                  _buildProfileCard(
                    icon: Icons.email,
                    title: 'E-mel',
                    value: user.email,
                    context: context,
                  ),
                  const SizedBox(height: 12),
                  _buildProfileCard(
                    icon: Icons.check_circle,
                    title: 'Status',
                    value: 'Aktif',
                    context: context,
                    valueColor: Colors.green,
                  ),

                  const SizedBox(height: 28),

                  const SectionTitle(title: 'Akses pantas'),
                  const SizedBox(height: 16),
                  _buildActionTile(
                    icon: Icons.history,
                    title: 'Tempahan terdahulu',
                    subtitle: 'Lihat semua tempahan anda',
                    onTap: () {
                      // Navigate to My Bookings and load current user's bookings
                      if (bookingController != null) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MyBookingsPage(
                              user: user,
                              bookingController: bookingController,
                              complaintController: widget.complaintController,
                              checkoutController: widget.checkoutController,
                            ),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Perkhidmatan tempahan tidak tersedia.',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildActionTile(
                    icon: Icons.report_problem_outlined,
                    title: 'Hantar aduan',
                    subtitle: 'Laporkan masalah atau kemukakan aduan',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ComplaintPage(
                            complaintController: widget.complaintController,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildActionTile(
                    icon: Icons.feedback_outlined,
                    title: 'Aduan saya',
                    subtitle: 'Lihat sejarah aduan anda',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MyComplaintsPage(
                            complaintController: widget.complaintController,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildActionTile(
                    icon: Icons.lock,
                    title: 'Ubah kata laluan',
                    subtitle: 'Pastikan akaun anda selamat',
                    onTap: () async {
                      final user = Supabase.instance.client.auth.currentUser;
                      final email = user?.email;
                      if (email == null) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Tiada pengguna yang sah'),
                          ),
                        );
                        return;
                      }

                      final messenger = ScaffoldMessenger.of(context);
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Tetapkan semula kata laluan'),
                          content: const Text(
                            'Hantar e-mel tetapan semula kata laluan ke akaun anda?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Tidak'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Ya'),
                            ),
                          ],
                        ),
                      );

                      if (confirmed != true) return;

                      try {
                        await SupabaseService.sendPasswordResetEmail(email);
                        if (!mounted) return;
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text(
                              'E-mel tetapan semula telah dihantar.',
                            ),
                          ),
                        );
                      } catch (e) {
                        if (!mounted) return;
                        messenger.showSnackBar(
                          SnackBar(content: Text(e.toString())),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 32),

                  // Logout Button
                  DangerButton(
                    label: 'Log keluar',
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Log keluar daripada akaun?'),
                          content: const Text(
                            'Adakah anda pasti mahu log keluar daripada akaun anda?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Tidak'),
                            ),
                            TextButton(
                              onPressed: () async {
                                final messenger = ScaffoldMessenger.of(context);
                                Navigator.pop(context);
                                try {
                                  await widget.authController.logout();
                                  if (!mounted) return;
                                  messenger.showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Anda telah berjaya log keluar.',
                                      ),
                                    ),
                                  );
                                  widget.onLogout();
                                } catch (e) {
                                  if (!mounted) return;
                                  messenger.showSnackBar(
                                    SnackBar(content: Text(e.toString())),
                                  );
                                }
                              },
                              child: const Text(
                                'Ya',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // Footer
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'Dapur Siswa KUO v1.0',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '© 2026 Semua hak terpelihara',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard({
    required IconData icon,
    required String title,
    required String value,
    required BuildContext context,
    Color? valueColor,
  }) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color:
                        valueColor ??
                        Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
