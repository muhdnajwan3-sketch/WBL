import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../controllers/auth_controller.dart';
import '../controllers/booking_controller.dart';
import '../controllers/checkout_controller.dart';
import '../controllers/complaint_controller.dart';
import '../core/theme/app_theme.dart';
import '../models/booking_model.dart';
import '../models/user_model.dart';
import '../widgets/portal_shell.dart';
import 'bookings_page.dart';
import 'my_bookings_page.dart';

class HomePage extends StatefulWidget {
  final AppUser user;
  final AuthController authController;
  final BookingController bookingController;
  final ComplaintController complaintController;
  final CheckoutController checkoutController;
  final VoidCallback onLogout;
  const HomePage({
    super.key,
    required this.user,
    required this.authController,
    required this.bookingController,
    required this.complaintController,
    required this.checkoutController,
    required this.onLogout,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int page = 0;
  final complaintText = TextEditingController();
  bool sendingComplaint = false;

  @override
  void initState() {
    super.initState();
    widget.bookingController.fetchMyBookings();
    widget.complaintController.fetchMyComplaints().catchError((_) {});
  }

  @override
  void dispose() {
    complaintText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _dashboard(),
      BookingsPage(
        user: widget.user,
        bookingController: widget.bookingController,
      ),
      MyBookingsPage(
        user: widget.user,
        bookingController: widget.bookingController,
        complaintController: widget.complaintController,
        checkoutController: widget.checkoutController,
        embedded: true,
      ),
      _complaints(),
      _profile(),
    ];

    assert(pages.length == PortalSection.values.length);

    return PortalShell(
      user: widget.user,
      selectedIndex: page,
      onSelect: _selectPage,
      child: IndexedStack(index: page, children: pages),
    );
  }

  void _selectPage(int value) {
    if (value < 0 || value >= PortalSection.values.length || value == page) {
      return;
    }
    setState(() => page = value);
  }

  Widget _dashboard() => AnimatedBuilder(
    animation: widget.bookingController,
    builder: (_, _) {
      final bookings = [...widget.bookingController.myBookings]
        ..sort((a, b) => a.bookingDate.compareTo(b.bookingDate));
      final active = bookings
          .where(
            (b) =>
                (b.status == 'pending' || b.status == 'approved') &&
                !b.bookingDate.isBefore(
                  DateTime.now().subtract(const Duration(days: 1)),
                ),
          )
          .toList();
      final pending = bookings.where((b) => b.status == 'pending').length;
      final approved = bookings.where((b) => b.status == 'approved').length;
      final firstName = widget.user.fullName.trim().split(' ').first;
      return _scroll(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppTheme.darkRed.withValues(alpha: .92),
                borderRadius: BorderRadius.circular(28),
                image: const DecorationImage(
                  image: AssetImage('assets/images/kuo-background.png'),
                  fit: BoxFit.cover,
                  opacity: .16,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SELAMAT DATANG',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Hi, $firstName 👋',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Tempah Dapur Siswa Madani KUO dengan mudah.',
                          style: TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () =>
                              _selectPage(PortalSection.createBooking.index),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.primaryRed,
                            minimumSize: const Size(170, 48),
                          ),
                          child: const Text('Buat tempahan   →'),
                        ),
                      ],
                    ),
                  ),
                  if (MediaQuery.sizeOf(context).width > 720)
                    Transform.rotate(
                      angle: .04,
                      child: Container(
                        width: 235,
                        height: 145,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Image.asset('assets/images/kuo-logo.png'),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (_, c) => GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: c.maxWidth > 800 ? 3 : 1,
                childAspectRatio: c.maxWidth > 800 ? 4.7 : 4.5,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: const [
                  _Stat(
                    icon: Icons.schedule,
                    label: 'WAKTU OPERASI',
                    value: '8 AM – 10 PM',
                    color: AppTheme.primaryRed,
                  ),
                  _Stat(
                    icon: Icons.hourglass_bottom,
                    label: 'MAKSIMUM TEMPAHAN',
                    value: '1 Jam',
                    color: AppTheme.accentRed,
                  ),
                  _Stat(
                    icon: Icons.check,
                    label: 'STATUS SISTEM',
                    value: 'Online',
                    color: Color(0xFF2F7D68),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (_, c) {
                final schedule = PortalCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TEMPAHAN AKAN DATANG',
                                style: TextStyle(
                                  color: AppTheme.accentRed,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Jadual terdekat',
                                style: TextStyle(
                                  fontSize: 21,
                                  color: AppTheme.textDark,
                                ),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: _openMyBookings,
                            child: const Text('Lihat semua →'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (active.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 25),
                          child: Text('Tiada tempahan akan datang.'),
                        )
                      else
                        _bookingRow(active.first),
                    ],
                  ),
                );
                final summary = PortalCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'RINGKASAN',
                        style: TextStyle(
                          color: AppTheme.accentRed,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Aktiviti anda',
                        style: TextStyle(fontSize: 21),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(child: _count('$pending', 'Menunggu')),
                          const SizedBox(width: 12),
                          Expanded(child: _count('$approved', 'Diluluskan')),
                        ],
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: () =>
                            _selectPage(PortalSection.complaints.index),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppTheme.border),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.diamond_outlined,
                                color: Colors.orange,
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Aduan & Maklum Balas',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                              Icon(Icons.arrow_forward, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
                if (c.maxWidth < 850) {
                  return Column(
                    children: [schedule, const SizedBox(height: 16), summary],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: schedule),
                    const SizedBox(width: 22),
                    Expanded(child: summary),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF6EEE2),
                border: Border.all(color: const Color(0xFFE4CDA9)),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info, color: AppTheme.accentRed),
                  SizedBox(width: 18),
                  Expanded(
                    child: Text(
                      'Peringatan dapur\nPastikan dapur dibersihkan selepas digunakan. Muat naik gambar bukti semasa checkout.',
                      style: TextStyle(height: 1.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _complaints() => AnimatedBuilder(
    animation: widget.complaintController,
    builder: (_, _) => _scroll(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BANTUAN',
            style: TextStyle(
              color: AppTheme.accentRed,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Aduan & maklum balas',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: 34,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Kongsikan masalah berkaitan dapur atau tempahan.',
            style: TextStyle(color: AppTheme.textMuted),
          ),
          const SizedBox(height: 32),
          LayoutBuilder(
            builder: (_, c) {
              final form = PortalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hantar aduan baharu',
                      style: TextStyle(fontSize: 21),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Admin akan membaca dan memberi maklum balas melalui portal ini.',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Aduan anda',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: complaintText,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        hintText: 'Terangkan masalah dengan jelas...',
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: sendingComplaint ? null : _sendComplaint,
                        child: Text(
                          sendingComplaint
                              ? 'Sedang menghantar...'
                              : 'Hantar aduan   →',
                        ),
                      ),
                    ),
                  ],
                ),
              );
              final history = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SEJARAH',
                    style: TextStyle(
                      color: AppTheme.accentRed,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Aduan anda', style: TextStyle(fontSize: 21)),
                  const SizedBox(height: 20),
                  if (widget.complaintController.loading)
                    const Center(child: CircularProgressIndicator())
                  else if (widget.complaintController.complaints.isEmpty)
                    const PortalCard(child: Text('Belum ada aduan.'))
                  else
                    ...widget.complaintController.complaints.map(
                      (x) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PortalCard(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      x.status == 'resolved'
                                          ? '● Selesai'
                                          : '● Terbuka',
                                      style: TextStyle(
                                        color: x.status == 'resolved'
                                            ? Colors.green
                                            : Colors.orange,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text('“${x.complaintText}”'),
                                    if (x.adminReply?.isNotEmpty == true) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        'Admin: ${x.adminReply}',
                                        style: const TextStyle(
                                          color: AppTheme.textMuted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Text(
                                DateFormat('dd MMM yyyy').format(x.createdAt),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
              if (c.maxWidth < 850) {
                return Column(
                  children: [form, const SizedBox(height: 24), history],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 580, child: form),
                  const SizedBox(width: 24),
                  Expanded(child: history),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );

  Widget _profile() => _scroll(
    Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 790),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(38),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.darkRed, AppTheme.primaryRed],
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white30),
                    ),
                    child: Text(
                      widget.user.fullName.isEmpty
                          ? 'U'
                          : widget.user.fullName[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    widget.user.fullName.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 25),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.user.email,
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 14),
                  const Chip(label: Text('Pelajar KUO')),
                ],
              ),
            ),
            const SizedBox(height: 18),
            PortalCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Maklumat akaun', style: TextStyle(fontSize: 19)),
                  const Divider(height: 28),
                  _detail('Nama penuh', widget.user.fullName.toUpperCase()),
                  const Divider(),
                  _detail('Alamat emel', widget.user.email),
                  const Divider(),
                  _detail('Peranan', 'Pelajar'),
                ],
              ),
            ),
            const SizedBox(height: 18),
            PortalCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Akses pantas', style: TextStyle(fontSize: 19)),
                  const Divider(height: 28),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.diamond_outlined),
                    title: const Text('Aduan & Maklum Balas'),
                    trailing: const Icon(Icons.arrow_forward, size: 16),
                    onTap: () => _selectPage(PortalSection.complaints.index),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: widget.onLogout,
                child: const Text('Log keluar'),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _scroll(Widget child) => SingleChildScrollView(
    padding: EdgeInsets.symmetric(
      horizontal: MediaQuery.sizeOf(context).width > 700 ? 32 : 16,
      vertical: 34,
    ),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1476),
        child: child,
      ),
    ),
  );
  Widget _count(String value, String label) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFFF7F4ED),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
        ),
        Text(
          label,
          style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
        ),
      ],
    ),
  );
  Widget _detail(String key, String value) => Row(
    children: [
      Text(key, style: const TextStyle(color: AppTheme.textMuted)),
      const Spacer(),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
  Widget _bookingRow(Booking b) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: const Color(0xFFFCFAF6),
      border: Border.all(color: AppTheme.border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.lightRed,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            '${b.bookingDate.day}\n${DateFormat('MMM').format(b.bookingDate).toUpperCase()}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.primaryRed,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                b.purpose ?? 'Tempahan dapur',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              Text(
                '${b.startTime.substring(0, 5)} – ${b.endTime.substring(0, 5)} · ${b.pax} orang',
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
              ),
            ],
          ),
        ),
        Text(
          b.status == 'approved' ? '● Diluluskan' : '● Menunggu',
          style: TextStyle(
            color: b.status == 'approved' ? Colors.green : Colors.orange,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
  void _openMyBookings() => _selectPage(PortalSection.myBookings.index);
  Future<void> _sendComplaint() async {
    if (complaintText.text.trim().isEmpty) {
      return;
    }
    setState(() => sendingComplaint = true);
    try {
      await widget.complaintController.submitComplaint(
        complaintText.text.trim(),
      );
      complaintText.clear();
      await widget.complaintController.fetchMyComplaints();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Aduan berjaya dihantar.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => sendingComplaint = false);
      }
    }
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _Stat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  @override
  Widget build(BuildContext context) => PortalCard(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
    child: Row(
      children: [
        Container(
          width: 50,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textMuted,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ],
    ),
  );
}
