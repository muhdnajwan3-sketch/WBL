import 'package:flutter/material.dart';
import '../controllers/booking_controller.dart';
import '../models/user_model.dart';
import '../widgets/primary_button.dart';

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

class _BookingsPageState extends State<BookingsPage> {
  late DateTime selectedDate = DateTime.now();
  late int pax = 1;
  late TextEditingController purposeController = TextEditingController();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    widget.bookingController.getBookedSlotsByDate(_formatDate(selectedDate));
  }

  final List<String> startTimes = [
    '08:00:00',
    '09:00:00',
    '10:00:00',
    '11:00:00',
    '12:00:00',
    '13:00:00',
    '14:00:00',
    '15:00:00',
    '16:00:00',
    '17:00:00',
    '18:00:00',
    '19:00:00',
    '20:00:00',
    '21:00:00',
  ];
  late String selectedStartTime = startTimes[0];

  @override
  void dispose() {
    purposeController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  bool _isPastSlot(DateTime selectedDate, String startTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDateOnly = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );

    // If selected date is in the past, all slots are past
    if (selectedDateOnly.isBefore(today)) {
      return true;
    }

    // If selected date is today, check if start time has passed
    if (selectedDateOnly.isAtSameMomentAs(today)) {
      final parts = startTime.split(':');
      final slotHour = int.parse(parts[0]);
      final slotMinute = int.parse(parts[1]);
      final slotTime = DateTime(
        now.year,
        now.month,
        now.day,
        slotHour,
        slotMinute,
      );

      // Slot is past if its end time (+ 1 hour) is <= now
      return slotTime.add(const Duration(hours: 1)).isBefore(now) ||
          slotTime.add(const Duration(hours: 1)).isAtSameMomentAs(now);
    }

    // If selected date is in the future, no slots are past
    return false;
  }

  void _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      widget.bookingController.getBookedSlotsByDate(_formatDate(picked));
    }
  }

  void _submitBooking() async {
    if (pax < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sila masukkan bilangan orang')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // compute end time as 1 hour after start
      String computeEnd(String start) {
        final parts = start.split(':');
        final h = int.parse(parts[0]);
        final m = int.parse(parts.length > 1 ? parts[1] : '0');
        final dt = DateTime(0, 1, 1, h, m).add(const Duration(hours: 1));
        final hh = dt.hour.toString().padLeft(2, '0');
        final mm = dt.minute.toString().padLeft(2, '0');
        return '$hh:$mm:00';
      }

      final endTime = computeEnd(selectedStartTime);

      final purpose = purposeController.text.trim();
      if (purpose.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sila isi tujuan penggunaan dapur.')),
        );
        return;
      }

      await widget.bookingController.createBooking(
        userName: widget.user.fullName,
        bookingDate: selectedDate,
        startTime: selectedStartTime,
        endTime: endTime,
        pax: pax,
        purpose: purpose,
      );
      await widget.bookingController.getBookedSlotsByDate(
        _formatDate(selectedDate),
      );

      if (mounted) {
        await widget.bookingController.fetchMyBookings();
        if (!mounted) return;
        purposeController.clear();
        setState(() {
          selectedDate = DateTime.now();
          pax = 1;
          selectedStartTime = startTimes[0];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tempahan berjaya dibuat. Lihat di Tempahan Saya.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        var message = e.toString();
        if (message.startsWith('Exception: ')) {
          message = message.replaceFirst('Exception: ', '');
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Tempahan'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue.shade700,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.blue.shade700, Colors.blue.shade500],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Maklumat Tempahan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Isi maklumat untuk tempahan anda',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date Selection
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: Icon(
                        Icons.calendar_today,
                        color: Colors.blue.shade700,
                      ),
                      title: const Text('Tarikh'),
                      subtitle: Text(
                        '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: _selectDate,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Time Slot Selection
                  Text(
                    'Pilih Waktu',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth < 420 ? 1 : 2;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: startTimes.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          mainAxisExtent: 50,
                        ),
                        itemBuilder: (context, index) {
                          final start = startTimes[index];
                          final startHour = int.parse(start.split(':')[0]);
                          final endHour = (startHour + 1).toString().padLeft(
                            2,
                            '0',
                          );
                          final endTime = '$endHour:00:00';
                          final displayLabel =
                              '${start.substring(0, 5)} - ${endTime.substring(0, 5)}';
                          final slotKey = '$start-$endTime';
                          final isSelected = start == selectedStartTime;
                          final isBooked = widget
                              .bookingController
                              .bookedSlotKeys
                              .contains(slotKey);
                          final isPastSlot = _isPastSlot(selectedDate, start);

                          final slotLabel = isBooked
                              ? '$displayLabel • Ditempah'
                              : isPastSlot
                              ? '$displayLabel • Tamat'
                              : displayLabel;

                          final isDisabled = isBooked || isPastSlot;
                          final buttonBackground = isSelected
                              ? Colors.blue.shade700
                              : isDisabled
                              ? Colors.grey.shade300
                              : Colors.white;
                          final buttonForeground = isSelected
                              ? Colors.white
                              : isDisabled
                              ? Colors.grey.shade700
                              : Colors.black87;
                          final buttonBorder = BorderSide(
                            color: Colors.blue.shade700,
                            width: 1.5,
                          );

                          return SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton(
                              style: ButtonStyle(
                                backgroundColor:
                                    WidgetStateProperty.resolveWith<Color>(
                                      (states) => buttonBackground,
                                    ),
                                foregroundColor:
                                    WidgetStateProperty.resolveWith<Color>(
                                      (states) => buttonForeground,
                                    ),
                                overlayColor:
                                    WidgetStateProperty.resolveWith<Color?>((
                                      states,
                                    ) {
                                      if (states.contains(
                                            WidgetState.pressed,
                                          ) &&
                                          !isDisabled) {
                                        return Colors.blue.shade100;
                                      }
                                      return null;
                                    }),
                                side: WidgetStateProperty.all(buttonBorder),
                                shape: WidgetStateProperty.all(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                padding: WidgetStateProperty.all(
                                  const EdgeInsets.symmetric(horizontal: 12),
                                ),
                              ),
                              onPressed: isDisabled
                                  ? null
                                  : () {
                                      setState(() {
                                        selectedStartTime = start;
                                      });
                                    },
                              child: Text(
                                slotLabel,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Number of People
                  Text(
                    'Bilangan Orang',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              setState(() {
                                if (pax > 1) pax--;
                              });
                            },
                          ),
                          Text(
                            '$pax',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              setState(() {
                                pax++;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Purpose
                  Text(
                    'Tujuan Penggunaan',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: purposeController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Nyatakan tujuan penggunaan dapur...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      label: isLoading
                          ? 'Sedang Memproses...'
                          : 'Buat Tempahan',
                      onPressed: isLoading ? null : _submitBooking,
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
}
