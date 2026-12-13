import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../utils/booking_status.dart';

/// E8: a small pill that says "Upcoming" or "Completed".
///
/// Use it anywhere a booking is shown, for example on a list card:
///
///   StatusBadge(booking: booking)
class StatusBadge extends StatelessWidget {
  final Booking booking;

  /// Only for tests: pretend the current time is this.
  final DateTime? now;

  const StatusBadge({super.key, required this.booking, this.now});

  @override
  Widget build(BuildContext context) {
    final status = statusOf(booking, now: now);
    final upcoming = status == BookingStatus.upcoming;

    final background =
        upcoming ? const Color(0xFFE0EDE8) : const Color(0xFFEDEFEF);
    final foreground =
        upcoming ? const Color(0xFF27675D) : const Color(0xFF5F6B69);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            upcoming ? Icons.schedule : Icons.check_circle_outline,
            size: 14,
            color: foreground,
          ),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
