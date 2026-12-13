import '../models/booking.dart';

/// E8: every booking is either still to come or already over.
enum BookingStatus { upcoming, completed }

extension BookingStatusLabel on BookingStatus {
  String get label =>
      this == BookingStatus.upcoming ? 'Upcoming' : 'Completed';
}

const Map<String, int> _months = {
  'jan': 1,
  'feb': 2,
  'mar': 3,
  'apr': 4,
  'may': 5,
  'jun': 6,
  'jul': 7,
  'aug': 8,
  'sep': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
};

/// Turns a date like "9 Dec 2026" (the format the booking form saves)
/// into a DateTime. Returns null if the text is not in that format.
DateTime? parseBookingDate(String text) {
  final parts = text.trim().split(RegExp(r'\s+'));
  if (parts.length != 3 || parts[1].length < 3) return null;

  final day = int.tryParse(parts[0]);
  final month = _months[parts[1].toLowerCase().substring(0, 3)];
  final year = int.tryParse(parts[2]);
  if (day == null || month == null || year == null) return null;

  return DateTime(year, month, day);
}

/// Reads the end time of a slot such as "2:00–4:00 pm" or
/// "10:00 am–12:00 pm" and returns it as (hour, minute) in 24-hour time.
/// Returns null if the slot cannot be read.
({int hour, int minute})? _parseSlotEnd(String slot) {
  final pieces = slot.split(RegExp(r'\s*[–—-]\s*'));
  if (pieces.length != 2) return null;

  final match = RegExp(r'^(\d{1,2})(?::(\d{2}))?\s*(am|pm)?$',
          caseSensitive: false)
      .firstMatch(pieces[1].trim());
  if (match == null) return null;

  var hour = int.parse(match.group(1)!);
  final minute = int.tryParse(match.group(2) ?? '0') ?? 0;
  final period = match.group(3)?.toLowerCase();
  if (hour > 12 && period != null) return null;
  if (hour > 23 || minute > 59) return null;

  if (period == 'pm' && hour != 12) hour += 12;
  if (period == 'am' && hour == 12) hour = 0;

  return (hour: hour, minute: minute);
}

/// When the booking finishes. If the time slot can't be read,
/// the booking counts as running until the end of its day.
DateTime? bookingEnd(Booking booking) {
  final date = parseBookingDate(booking.date);
  if (date == null) return null;

  final end = _parseSlotEnd(booking.timeSlot);
  if (end == null) return DateTime(date.year, date.month, date.day, 23, 59);

  return DateTime(date.year, date.month, date.day, end.hour, end.minute);
}

/// A booking is "Completed" once its time slot has ended,
/// otherwise it is "Upcoming". Bookings with an unreadable date
/// are treated as upcoming so they are never hidden from the user.
BookingStatus statusOf(Booking booking, {DateTime? now}) {
  final end = bookingEnd(booking);
  if (end == null) return BookingStatus.upcoming;

  return end.isAfter(now ?? DateTime.now())
      ? BookingStatus.upcoming
      : BookingStatus.completed;
}

/// Sorts by when the booking ends: soonest first, or newest first
/// when [newestFirst] is true. Unreadable dates go to the end.
List<Booking> sortedByTime(Iterable<Booking> bookings,
    {bool newestFirst = false}) {
  final list = [...bookings];
  list.sort((a, b) {
    final ea = bookingEnd(a);
    final eb = bookingEnd(b);
    if (ea == null && eb == null) return 0;
    if (ea == null) return 1;
    if (eb == null) return -1;
    return newestFirst ? eb.compareTo(ea) : ea.compareTo(eb);
  });
  return list;
}
