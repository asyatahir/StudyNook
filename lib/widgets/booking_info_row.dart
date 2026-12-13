import 'package:flutter/material.dart';

/// Reusable row that shows one piece of booking information:
/// an icon, a small grey label and the value underneath.
///
/// Used in:
///   1. DetailScreen – the Schedule and Booked by cards
///   2. DetailScreen – the "Cancel this booking?" confirm dialog (compact)
///
/// Example:
///   BookingInfoRow(
///     icon: Icons.calendar_today_outlined,
///     label: 'Date',
///     value: booking.date,
///   )
class BookingInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  /// Smaller version with less spacing, for dialogs and tight spaces.
  final bool compact;

  const BookingInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.compact = false,
  });

  static const Color _primary = Color(0xFF27675D);
  static const Color _tint = Color(0xFFE0EDE8);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 6 : 12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(compact ? 6 : 8),
            decoration: BoxDecoration(
              color: _tint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: compact ? 16 : 20, color: _primary),
          ),
          SizedBox(width: compact ? 10 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: compact ? 11 : 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: compact ? 14 : 16,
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
}
