import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../data/dummy_bookings.dart';

class BookingFormScreen extends StatefulWidget {
  final Booking? booking;
  final List<Booking> bookings;

  const BookingFormScreen({
    super.key,
    this.booking,
    this.bookings = dummyBookings,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _matricController = TextEditingController();
  final _dateController = TextEditingController();

  final List<String> _rooms = [
    'KICT Level 2 Room A',
    'KICT Level 2 Room B',
    'KICT Level 4 Room C',
    'Library Pod 3',
  ];

  final List<String> _timeSlots = [
    '10:00 am–12:00 pm',
    '12:00–2:00 pm',
    '2:00–4:00 pm',
    '4:00–6:00 pm',
  ];

  String? _selectedRoom;
  String? _selectedSlot;

  bool get isEditing => widget.booking != null;

  @override
  void initState() {
    super.initState();

    final booking = widget.booking;

    if (booking != null) {
      _selectedRoom = booking.room;
      _selectedSlot = booking.timeSlot;
      _dateController.text = booking.date;
      _nameController.text = booking.studentName;
      _matricController.text = booking.matricNo;
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2026, 12, 9),
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
    );

    if (picked != null && mounted) {
      const months = [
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

      setState(() {
        _dateController.text =
            '${picked.day} '
            '${months[picked.month - 1]} '
            '${picked.year}';
      });
    }
  }

  void _saveBooking() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final alreadyBooked = widget.bookings.any(
      (b) =>
          b.id != widget.booking?.id &&
          b.room == _selectedRoom &&
          b.date == _dateController.text &&
          b.timeSlot == _selectedSlot,
    );

    if (alreadyBooked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This room and time slot are already booked.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final booking = Booking(
      id:
          widget.booking?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      room: _selectedRoom!,
      date: _dateController.text,
      timeSlot: _selectedSlot!,
      studentName: _nameController.text.trim(),
      matricNo: _matricController.text.trim(),
    );

    Navigator.pop(context, booking);
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _matricController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF27675D),
        foregroundColor: Colors.white,
        title: Text(
          isEditing ? 'Edit Booking' : 'Add Booking',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Booking Information',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF27675D),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Fill in the details to reserve a study room.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),

              DropdownButtonFormField<String>(
                initialValue: _selectedRoom,
                isExpanded: true,
                decoration: _decoration('Room', Icons.meeting_room_outlined),
                items: _rooms.map((room) {
                  return DropdownMenuItem(value: room, child: Text(room));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedRoom = value;
                  });
                },
                validator: (value) =>
                    value == null ? 'Please select a room' : null,
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                decoration: _decoration('Date', Icons.calendar_today_outlined),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please select a date'
                    : null,
              ),

              const SizedBox(height: 18),

              DropdownButtonFormField<String>(
                initialValue: _selectedSlot,
                isExpanded: true,
                decoration: _decoration('Time Slot', Icons.access_time),
                items: _timeSlots.map((slot) {
                  return DropdownMenuItem(value: slot, child: Text(slot));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedSlot = value;
                  });
                },
                validator: (value) =>
                    value == null ? 'Please select a time slot' : null,
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _nameController,
                decoration: _decoration('Student Name', Icons.person_outline),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter student name'
                    : null,
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _matricController,
                keyboardType: TextInputType.number,
                decoration: _decoration('Matric Number', Icons.badge_outlined),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter matric number';
                  }

                  if (!RegExp(r'^\d{7}$').hasMatch(value.trim())) {
                    return 'Enter a valid 7-digit matric number';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0EDE8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Color(0xFF27675D)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'A room cannot be booked twice '
                        'for the same date and time slot.',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _saveBooking,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF27675D),
                        padding: const EdgeInsets.all(16),
                      ),
                      child: const Text('Save Booking'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
