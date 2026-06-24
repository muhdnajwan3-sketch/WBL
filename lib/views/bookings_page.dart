import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../controllers/booking_controller.dart';
import '../core/theme/app_theme.dart';
import '../models/user_model.dart';
import '../widgets/portal_shell.dart';

class BookingsPage extends StatefulWidget {
  final AppUser user;
  final BookingController bookingController;
  const BookingsPage({
    super.key,
    required this.user,
    required this.bookingController,
  });

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage>
    with WidgetsBindingObserver {
  DateTime selectedDate = DateTime.now();
  int pax = 1;
  String? selectedTime;
  String? purpose;
  bool submitting = false;
  Timer? _availabilityTimer;
  final times = List.generate(
    14,
    (i) => '${(8 + i).toString().padLeft(2, '0')}:00:00',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshAvailability();
    _availabilityTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _refreshAvailability(),
    );
  }

  @override
  void dispose() {
    _availabilityTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshAvailability();
    }
  }

  String get dateKey => DateFormat('yyyy-MM-dd').format(selectedDate);
  Future<void> _loadSlots() async {
    try {
      await widget.bookingController.getBookedSlotsByDate(dateKey);
    } catch (_) {}
  }

  bool _isPastSlot(String startTime) {
    final now = DateTime.now();
    final selectedDay = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    final today = DateTime(now.year, now.month, now.day);
    if (selectedDay.isBefore(today)) return true;
    if (selectedDay.isAfter(today)) return false;

    final parts = startTime.split(':');
    final slotStart = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
    return !slotStart.isAfter(now);
  }

  Future<void> _refreshAvailability() async {
    await _loadSlots();
    if (!mounted) return;
    final current = selectedTime;
    var unavailable = current != null && _isPastSlot(current);
    if (current != null && !unavailable) {
      final hour = int.parse(current.substring(0, 2));
      final end = '${(hour + 1).toString().padLeft(2, '0')}:00:00';
      unavailable = widget.bookingController.bookedSlotKeys.contains(
        '$current-$end',
      );
    }
    setState(() {
      if (unavailable) selectedTime = null;
    });
  }

  String _label(String value) {
    final hour = int.parse(value.substring(0, 2));
    final h = hour > 12 ? hour - 12 : hour;
    final period = hour < 12
        ? 'pagi'
        : hour == 12
        ? 'tengah hari'
        : hour < 19
        ? 'petang'
        : 'malam';
    return '$h:00 $period';
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (date != null) {
      setState(() {
        selectedDate = date;
        selectedTime = null;
      });
      _refreshAvailability();
    }
  }

  Future<void> _submit() async {
    if (selectedTime == null || purpose == null || purpose!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sila pilih waktu dan tujuan penggunaan.'),
        ),
      );
      return;
    }
    if (_isPastSlot(selectedTime!)) {
      setState(() => selectedTime = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Waktu ini telah berlalu. Sila pilih slot lain.'),
        ),
      );
      return;
    }
    setState(() => submitting = true);
    try {
      final hour = int.parse(selectedTime!.substring(0, 2));
      final end = '${(hour + 1).toString().padLeft(2, '0')}:00:00';
      await widget.bookingController.createBooking(
        userName: widget.user.fullName,
        bookingDate: selectedDate,
        startTime: selectedTime!,
        endTime: end,
        pax: pax,
        purpose: purpose!,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tempahan dihantar untuk kelulusan.'),
          backgroundColor: Colors.green,
        ),
      );
      setState(() {
        selectedTime = null;
        purpose = null;
        pax = 1;
      });
      _refreshAvailability();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final form = PortalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _step(1, 'Tarikh tempahan', 'Pilih tarikh dalam 90 hari akan datang'),
          const SizedBox(height: 18),
          InkWell(
            onTap: _pickDate,
            child: InputDecorator(
              decoration: const InputDecoration(
                suffixIcon: Icon(Icons.calendar_today_outlined),
              ),
              child: Text(DateFormat('dd/MM/yyyy').format(selectedDate)),
            ),
          ),
          const SizedBox(height: 26),
          _step(2, 'Waktu mula', 'Dapur dibuka dari 8 pagi hingga 10 malam'),
          const SizedBox(height: 16),
          AnimatedBuilder(
            animation: widget.bookingController,
            builder: (_, _) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: times.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: wide ? 4 : 2,
                childAspectRatio: wide ? 4.0 : 2.8,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (_, i) {
                final time = times[i];
                final hour = int.parse(time.substring(0, 2));
                final end = '${(hour + 1).toString().padLeft(2, '0')}:00:00';
                final booked = widget.bookingController.bookedSlotKeys.contains(
                  '$time-$end',
                );
                final expired = _isPastSlot(time);
                final active = selectedTime == time;
                return OutlinedButton(
                  onPressed: booked || expired
                      ? null
                      : () => setState(() => selectedTime = time),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: active
                        ? AppTheme.primaryRed
                        : expired
                        ? const Color(0xFFF1F3F6)
                        : Colors.white,
                    disabledBackgroundColor: const Color(0xFFF1F3F6),
                    disabledForegroundColor: const Color(0xFF9CA3AF),
                    foregroundColor: active
                        ? Colors.white
                        : AppTheme.textDark,
                    side: BorderSide(
                      color: active
                          ? AppTheme.primaryRed
                          : AppTheme.border,
                    ),
                  ),
                  child: booked
                      ? const Text('Telah ditempah')
                      : expired
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _label(time),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Waktu telah tamat',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        )
                      : Text(_label(time)),
                );
              },
            ),
          ),
          const SizedBox(height: 28),
          _step(
            3,
            'Maklumat penggunaan',
            'Bantu pentadbir memahami tujuan anda',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: pax,
                  decoration: const InputDecoration(
                    labelText: 'Bilangan orang',
                  ),
                  items: List.generate(
                    10,
                    (i) =>
                        DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                  ),
                  onChanged: (v) => pax = v ?? 1,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: purpose,
                  decoration: const InputDecoration(labelText: 'Tujuan'),
                  hint: const Text('Pilih tujuan'),
                  items:
                      const [
                            'Memasak',
                            'Aktiviti kolej',
                            'Program pelajar',
                            'Lain-lain',
                          ]
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                  onChanged: (v) => setState(() => purpose = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: submitting ? null : _submit,
              child: Text(
                submitting
                    ? 'Sedang menghantar...'
                    : 'Hantar untuk kelulusan   →',
              ),
            ),
          ),
        ],
      ),
    );
    const tips = _BookingTips();
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16, vertical: 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1476),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TEMPAHAN BAHARU',
                style: TextStyle(
                  color: AppTheme.accentRed,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Pilih waktu tempahan',
                style: TextStyle(fontSize: 34, color: AppTheme.textDark),
              ),
              const SizedBox(height: 8),
              const Text(
                'Setiap tempahan berlangsung selama satu jam.',
                style: TextStyle(color: AppTheme.textMuted),
              ),
              const SizedBox(height: 32),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: form),
                    const SizedBox(width: 24),
                    const Expanded(flex: 2, child: tips),
                  ],
                )
              else
                Column(children: [form, const SizedBox(height: 20), tips]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _step(int number, String title, String subtitle) => Row(
    children: [
      Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppTheme.lightRed,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '$number',
          style: const TextStyle(
            color: AppTheme.accentRed,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      const SizedBox(width: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
        ],
      ),
    ],
  );
}

class _BookingTips extends StatelessWidget {
  const _BookingTips();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: AppTheme.darkRed,
      borderRadius: BorderRadius.circular(22),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sebelum menempah',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 20),
        Text(
          '•  Hanya satu tempahan aktif dibenarkan sehari.\n\n•  Hadir tepat pada waktu yang dipilih.\n\n•  Bersihkan semua peralatan selepas digunakan.\n\n•  Daftar keluar dengan gambar bukti kebersihan.',
          style: TextStyle(color: Colors.white, height: 1.45),
        ),
      ],
    ),
  );
}
