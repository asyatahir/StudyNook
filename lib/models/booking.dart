class Booking {
  final String id;
  final String room;
  final String date;
  final String timeSlot;
  final String studentName;
  final String matricNo;

  const Booking({
    required this.id,
    required this.room,
    required this.date,
    required this.timeSlot,
    required this.studentName,
    required this.matricNo,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room': room,
      'date': date,
      'timeSlot': timeSlot,
      'studentName': studentName,
      'matricNo': matricNo,
    };
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      room: json['room'] as String,
      date: json['date'] as String,
      timeSlot: json['timeSlot'] as String,
      studentName: json['studentName'] as String,
      matricNo: json['matricNo'] as String,
    );
  }
}
