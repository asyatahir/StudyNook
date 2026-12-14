import 'package:flutter_test/flutter_test.dart';
import 'package:room_booking/main.dart';
import 'package:room_booking/screens/list_screen.dart';

void main() {
  testWidgets('StudyNook displays the booking screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RoomBookingApp());

    expect(find.byType(ListScreen), findsOneWidget);
    expect(find.text('Room Booking'), findsOneWidget);
    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
  });
}
