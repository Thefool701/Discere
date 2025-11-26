class BookingModel {
  final String bookingId;
  final String tutorId;
  final String tutorName;
  final String studentName;
  final String subject;
  final String date;
  final String time;
  final double price;
  final int sessionCount;
  final String status;

  BookingModel({
    required this.bookingId,
    required this.tutorId,
    required this.tutorName,
    required this.studentName,
    required this.subject,
    required this.date,
    required this.time,
    required this.price,
    this.sessionCount = 1,
    this.status = 'pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'tutorId': tutorId,
      'tutorName': tutorName,
      'studentName': studentName,
      'subject': subject,
      'date': date,
      'time': time,
      'price': price,
      'sessionCount': sessionCount,
      'status': status,
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      bookingId: map['bookingId'],
      tutorId: map['tutorId'],
      tutorName: map['tutorName'],
      studentName: map['studentName'],
      subject: map['subject'],
      date: map['date'],
      time: map['time'],
      price: (map['price'] as num).toDouble(),
      sessionCount: map['sessionCount'] ?? 1,
      status: map['status'] ?? 'pending',
    );
  }
}
