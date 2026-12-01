import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/booking.dart';

/// Detail Screen – shows one booking and lets the user cancel it.
///
/// Open it from the List Screen like this:
///
///   final cancelled = await Navigator.push<bool>(
///     context,
///     MaterialPageRoute(builder: (_) => DetailScreen(booking: booking)),
///   );
///   if (cancelled == true) {
///     setState(() => _bookings.removeWhere((b) => b.id == booking.id));
///   }
///
/// The screen pops with `true` when the booking was cancelled,
/// and with nothing (null) when the user just goes back.
class DetailScreen extends StatelessWidget {
  final Booking booking;

  /// Optional: called when the user taps "Edit". The leader can pass a
  /// function that opens the Add/Edit form. If it is null, the Edit button
  /// is hidden, so this screen works on its own before the merge.
  final VoidCallback? onEdit;

  const DetailScreen({super.key, required this.booking, this.onEdit});

  static const Color _primary = Color(0xFF27675D);
  static const Color _background = Color(0xFFF5F7F6);
  static const Color _border = Color(0xFFE0E7E5);
  static const Color _tint = Color(0xFFE0EDE8);

  // ---------- Actions ----------

  String get _detailsText =>
      'Booking ${booking.id}\n'
      'Room: ${booking.room}\n'
      'Date: ${booking.date}\n'
      'Time: ${booking.timeSlot}\n'
      'Student: ${booking.studentName} (${booking.matricNo})';

  // E6: copy item details to clipboard
  Future<void> _copyDetails(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _detailsText));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Booking details copied')));
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.warning_amber_rounded,
          color: Colors.red,
          size: 36,
        ),
        title: const Text('Cancel this booking?'),
        content: Text(
          '${booking.room}\n${booking.date}, ${booking.timeSlot}\n\n'
          'This cannot be undone.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep booking'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Yes, cancel'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Booking ${booking.id} cancelled')));
    Navigator.pop(context, true);
  }

  // ---------- UI pieces ----------

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _tint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: _primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Booking Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Copy details',
            icon: const Icon(Icons.copy_outlined),
            onPressed: () => _copyDetails(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Room header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.meeting_room_outlined,
                      color: Colors.white,
                      size: 28,
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        booking.id,
                        style: const TextStyle(
                          color: _primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  booking.room,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Booking time
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Schedule',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                _infoRow(Icons.calendar_today_outlined, 'Date', booking.date),
                const Divider(height: 1, color: _border),
                _infoRow(Icons.access_time, 'Time slot', booking.timeSlot),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Booked by
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Booked by',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                _infoRow(
                  Icons.person_outline,
                  'Student name',
                  booking.studentName,
                ),
                const Divider(height: 1, color: _border),
                _infoRow(Icons.badge_outlined, 'Matric no.', booking.matricNo),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              if (onEdit != null) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _confirmCancel(context),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Cancel Booking'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
