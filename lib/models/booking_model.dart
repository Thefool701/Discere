class BookingModel {
  final String bookingId;
  final String tutorId;
  final String tutorName;
  final String studentName;
  final String subject;
  final String date;
  final String time;
  final double price;
  final String status; // pending / confirmed / completed

  BookingModel({
    required this.bookingId,
    required this.tutorId,
    required this.tutorName,
    required this.studentName,
    required this.subject,
    required this.date,
    required this.time,
    required this.price,
    this.status = "pending",
  });

  factory BookingModel.fromMap(Map<String, dynamic> m) {
    return BookingModel(
      bookingId: m['bookingId'] ?? '',
      tutorId: m['tutorId'] ?? '',
      tutorName: m['tutorName'] ?? '',
      studentName: m['studentName'] ?? '',
      subject: m['subject'] ?? '',
      date: m['date'] ?? '',
      time: m['time'] ?? '',
      price: (m['price'] is num) ? (m['price'] as num).toDouble() : double.tryParse(m['price'].toString()) ?? 0.0,
      status: m['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() => {
    'bookingId': bookingId,
    'tutorId': tutorId,
    'tutorName': tutorName,
    'studentName': studentName,
    'subject': subject,
    'date': date,
    'time': time,
    'price': price,
    'status': status,
  };
}
