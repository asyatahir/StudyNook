import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../data/dummy_bookings.dart';

/// Open without a booking to add, or pass booking to edit.
/// Returns a Booking through Navigator.pop; cancellation returns null.
class BookingFormScreen extends StatefulWidget {
  final Booking? booking;
  final List<Booking>? bookings;
  const BookingFormScreen({super.key, this.booking, this.bookings});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  static const teal = Color(0xFF27675D);
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _matric;
  late final TextEditingController _date;
  String? _room;
  String? _slot;
  DateTime? _selectedDate;
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatDate(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  @override
  void initState() {
    super.initState();
    final b = widget.booking;
    _name = TextEditingController(text: b?.studentName ?? '');
    _matric = TextEditingController(text: b?.matricNo ?? '');
    _date = TextEditingController(text: b?.date ?? '');
    _room = b?.room;
    _slot = b?.timeSlot;
    final parts = (b?.date ?? '').split(' ');
    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = _months.indexOf(parts[1]) + 1;
      final year = int.tryParse(parts[2]);
      if (day != null && month > 0 && year != null) {
        _selectedDate = DateTime(year, month, day);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _matric.dispose();
    _date.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateUtils.dateOnly(DateTime.now());
    final existing = _selectedDate;
    final first = existing != null && existing.isBefore(now) ? existing : now;
    final future = DateTime(now.year + 2, now.month, now.day);
    final last = existing != null && existing.isAfter(future)
        ? existing
        : future;
    final picked = await showDatePicker(
      context: context,
      initialDate: existing ?? now,
      firstDate: first,
      lastDate: last,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _selectedDate = picked;
      _date.text = _formatDate(picked);
    });
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: teal),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
  );

  bool get _conflict =>
      _room != null &&
      _slot != null &&
      _date.text.isNotEmpty &&
      (widget.bookings ?? dummyBookings).any(
        (b) =>
            b.id != widget.booking?.id &&
            b.room == _room &&
            b.date.trim() == _date.text.trim() &&
            b.timeSlot == _slot,
      );

  void _save() {
    if (!_formKey.currentState!.validate() || _conflict) return;
    final result = Booking(
      id: widget.booking?.id ?? 'B${DateTime.now().microsecondsSinceEpoch}',
      room: _room!,
      date: _date.text,
      timeSlot: _slot!,
      studentName: _name.text.trim(),
      matricNo: _matric.text.trim(),
    );
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.booking != null;
    final rooms = <String>{
      ...dummyBookings.map((b) => b.room),
      if (widget.booking != null) widget.booking!.room,
    };
    final slots = <String>{
      ...dummyBookings.map((b) => b.timeSlot),
      if (widget.booking != null) widget.booking!.timeSlot,
    };
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        backgroundColor: teal,
        foregroundColor: Colors.white,
        title: Text(
          editing ? 'Edit Booking' : 'Add Booking',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Booking Information',
                      style: TextStyle(
                        color: teal,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      editing
                          ? 'Update your reservation details.'
                          : 'Enter your reservation details below.',
                    ),
                    const SizedBox(height: 24),
                    DropdownButtonFormField<String>(
                      key: const ValueKey('room'),
                      initialValue: _room,
                      isExpanded: true,
                      decoration: _decoration(
                        'Study Room',
                        Icons.meeting_room_outlined,
                      ),
                      items: rooms
                          .map(
                            (r) => DropdownMenuItem(
                              value: r,
                              child: Text(r, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _room = v),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _date,
                      readOnly: true,
                      onTap: _pickDate,
                      validator: _required,
                      decoration: _decoration(
                        'Booking Date',
                        Icons.calendar_today_outlined,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      key: const ValueKey('slot'),
                      initialValue: _slot,
                      isExpanded: true,
                      decoration: _decoration('Time Slot', Icons.access_time),
                      items: slots
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _slot = v),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: _decoration(
                        'Student Name',
                        Icons.person_outline,
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _matric,
                      keyboardType: TextInputType.number,
                      decoration: _decoration(
                        'Matric Number',
                        Icons.badge_outlined,
                      ),
                      validator: (value) {
                        if (_required(value) != null) return _required(value);
                        if (!RegExp(r'^\d{7}$').hasMatch(value!.trim())) {
                          return 'Enter a 7-digit matric number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    if (_conflict)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text(
                          'This slot is already booked.',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _conflict ? null : _save,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: teal,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Save'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
