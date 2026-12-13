import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:room_booking/models/booking.dart';
import 'package:room_booking/screens/about_screen.dart';
import 'package:room_booking/utils/booking_status.dart';
import 'package:room_booking/widgets/status_badge.dart';

Booking _booking(String date, String slot, {String id = 'T1'}) => Booking(
      id: id,
      room: 'Library Pod 3',
      date: date,
      timeSlot: slot,
      studentName: 'Test Student',
      matricNo: '2319226',
    );

void main() {
  group('E8 booking status', () {
    final now = DateTime(2026, 12, 11, 15, 0); // 11 Dec 2026, 3:00 pm

    test('earlier day is Completed', () {
      expect(statusOf(_booking('9 Dec 2026', '2:00–4:00 pm'), now: now),
          BookingStatus.completed);
    });

    test('later day is Upcoming', () {
      expect(statusOf(_booking('20 Dec 2026', '10:00 am–12:00 pm'), now: now),
          BookingStatus.upcoming);
    });

    test('today, slot already ended, is Completed', () {
      expect(statusOf(_booking('11 Dec 2026', '10:00 am–12:00 pm'), now: now),
          BookingStatus.completed);
    });

    test('today, slot still running, is Upcoming', () {
      expect(statusOf(_booking('11 Dec 2026', '2:00–4:00 pm'), now: now),
          BookingStatus.upcoming);
    });

    test('12:00 pm is noon, not midnight', () {
      final end = bookingEnd(_booking('11 Dec 2026', '10:00 am–12:00 pm'));
      expect(end, DateTime(2026, 12, 11, 12, 0));
    });

    test('plain hyphen in slot also works', () {
      final end = bookingEnd(_booking('11 Dec 2026', '4:00-6:00 pm'));
      expect(end, DateTime(2026, 12, 11, 18, 0));
    });

    test('unreadable date is treated as Upcoming', () {
      expect(statusOf(_booking('someday', '2:00–4:00 pm'), now: now),
          BookingStatus.upcoming);
    });

    test('history sorts newest first', () {
      final sorted = sortedByTime([
        _booking('9 Dec 2026', '2:00–4:00 pm', id: 'old'),
        _booking('10 Dec 2026', '2:00–4:00 pm', id: 'new'),
      ], newestFirst: true);
      expect(sorted.map((b) => b.id), ['new', 'old']);
    });
  });

  testWidgets('StatusBadge shows the right label', (tester) async {
    final now = DateTime(2026, 12, 11, 15, 0);
    await tester.pumpWidget(MaterialApp(
      home: Column(children: [
        StatusBadge(booking: _booking('9 Dec 2026', '2:00–4:00 pm'), now: now),
        StatusBadge(booking: _booking('20 Dec 2026', '2:00–4:00 pm'), now: now),
      ]),
    ));
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
  });

  testWidgets('Booking History splits completed and upcoming',
      (tester) async {
    final now = DateTime(2026, 12, 11, 15, 0);
    await tester.pumpWidget(MaterialApp(
      home: BookingHistoryScreen(
        now: now,
        bookings: [
          _booking('9 Dec 2026', '2:00–4:00 pm', id: 'a'),
          _booking('10 Dec 2026', '2:00–4:00 pm', id: 'b'),
          _booking('20 Dec 2026', '2:00–4:00 pm', id: 'c'),
        ],
      ),
    ));
    expect(find.text('Completed (2)'), findsOneWidget);
    expect(find.text('Upcoming (1)'), findsOneWidget);
    expect(find.text('Completed'), findsNWidgets(2)); // badges on first tab

    await tester.tap(find.text('Upcoming (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Upcoming'), findsOneWidget);
  });

  testWidgets('E10: About page lists app info and all four team members',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
    await tester.scrollUntilVisible(find.text('StudyNook'), 200);
    expect(find.text('StudyNook'), findsOneWidget);
    for (final name in [
      '\'Aisyah Syazana Binti Mohd Tahir',
      'Sundus',
      'Aliya Nasuha Binti Shahrom Nizam',
      'Nadia Erdeena Binti Roshaili',
    ]) {
      await tester.scrollUntilVisible(find.text(name), 200);
      expect(find.text(name), findsOneWidget);
    }
  });
}
