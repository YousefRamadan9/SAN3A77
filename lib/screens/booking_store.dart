import 'package:flutter/material.dart';

import '../api/api_client.dart';

class BookingRecord {
  final Object? remoteId;
  final String serviceName;
  final String providerName;
  final String scheduleLabel;
  final String addressLabel;
  final String addressDetails;
  final String paymentLabel;
  final String note;
  final String status;
  final Color statusColor;
  final Color accentColor;
  final DateTime createdAt;

  const BookingRecord({
    this.remoteId,
    required this.serviceName,
    required this.providerName,
    required this.scheduleLabel,
    required this.addressLabel,
    required this.addressDetails,
    required this.paymentLabel,
    required this.note,
    required this.status,
    required this.statusColor,
    required this.accentColor,
    required this.createdAt,
  });
}

class BookingStore extends ChangeNotifier {
  BookingStore()
      : _bookings = [
          BookingRecord(
            serviceName: 'Ø³Ø¨Ø§ÙƒØ©',
            providerName: 'Ø£Ø­Ù…Ø¯ Ø­Ø³Ù†',
            scheduleLabel: 'Ø§Ù„Ø£Ø­Ø¯ 15 ÙŠÙˆÙ†ÙŠÙˆ - 02:00 Ù…',
            addressLabel: 'Ø§Ù„Ù…Ù†Ø²Ù„',
            addressDetails: 'Ø§Ù„Ù‚Ø§Ù‡Ø±Ø©ØŒ Ù…Ø¯ÙŠÙ†Ø© Ù†ØµØ±ØŒ Ø´Ø§Ø±Ø¹ Ø§Ù„Ø·ÙŠØ±Ø§Ù†',
            paymentLabel: 'Ø¨Ø·Ø§Ù‚Ø© Ø¨Ù†ÙƒÙŠØ© **** 4242',
            note: 'ÙØ­Øµ ØªØ³Ø±ÙŠØ¨ Ø¨Ø³ÙŠØ· ÙÙŠ Ø§Ù„Ø­Ù…Ø§Ù… Ø§Ù„Ø±Ø¦ÙŠØ³ÙŠ',
            status: 'Ù‚Ø§Ø¯Ù…',
            statusColor: const Color(0xFF1565C0),
            accentColor: const Color(0xFF1565C0),
            createdAt: DateTime(2026, 6, 14, 9, 0),
          ),
          BookingRecord(
            serviceName: 'Ù†Ø¸Ø§ÙØ©',
            providerName: 'ÙØ±ÙŠÙ‚ ÙƒÙ„ÙŠÙ† Ø¨Ø±Ùˆ',
            scheduleLabel: 'Ø§Ù„Ø§Ø«Ù†ÙŠÙ† 16 ÙŠÙˆÙ†ÙŠÙˆ - 10:00 Øµ',
            addressLabel: 'Ø§Ù„Ø¹Ù…Ù„',
            addressDetails: 'Ø§Ù„Ù‚Ø§Ù‡Ø±Ø©ØŒ Ø§Ù„Ù…Ø¹Ø§Ø¯ÙŠØŒ Ø´Ø§Ø±Ø¹ 9',
            paymentLabel: 'Ø§Ù„Ø¯ÙØ¹ Ø¹Ù†Ø¯ Ø§Ù„Ø§Ø³ØªÙ„Ø§Ù…',
            note: 'ØªÙ†Ø¸ÙŠÙ Ø¹Ù…ÙŠÙ‚ Ù„Ù„Ù…Ø·Ø¨Ø® ÙˆØ§Ù„Ø­Ù…Ø§Ù…ÙŠÙ†',
            status: 'Ù…ÙƒØªÙ…Ù„',
            statusColor: const Color(0xFF2E7D32),
            accentColor: const Color(0xFF2E7D32),
            createdAt: DateTime(2026, 6, 13, 18, 30),
          ),
          BookingRecord(
            serviceName: 'ØªÙƒÙŠÙŠÙ',
            providerName: 'Ù…Ø­Ù…ÙˆØ¯ Ø¹Ù„ÙŠ',
            scheduleLabel: 'Ø§Ù„Ø«Ù„Ø§Ø«Ø§Ø¡ 17 ÙŠÙˆÙ†ÙŠÙˆ - 05:00 Ù…',
            addressLabel: 'Ø§Ù„Ù…Ù†Ø²Ù„',
            addressDetails: 'Ø§Ù„Ù‚Ø§Ù‡Ø±Ø©ØŒ Ù…Ø¯ÙŠÙ†Ø© Ù†ØµØ±ØŒ Ø´Ø§Ø±Ø¹ Ø§Ù„Ø·ÙŠØ±Ø§Ù†',
            paymentLabel: 'Ø¨Ø·Ø§Ù‚Ø© Ø¨Ù†ÙƒÙŠØ© **** 4242',
            note: 'ØµÙŠØ§Ù†Ø© ÙˆØ­Ø¯ØªÙŠ ØªÙƒÙŠÙŠÙ Ù‚Ø¨Ù„ Ø§Ù„ØµÙŠÙ',
            status: 'Ù‚ÙŠØ¯ Ø§Ù„ØªØ£ÙƒÙŠØ¯',
            statusColor: const Color(0xFFE65100),
            accentColor: const Color(0xFF00838F),
            createdAt: DateTime(2026, 6, 14, 11, 15),
          ),
        ];

  List<BookingRecord> _bookings;

  List<BookingRecord> get bookings => List.unmodifiable(_bookings);

  void setBookings(List<BookingRecord> bookings) {
    _bookings = bookings;
    notifyListeners();
  }

  void addBooking(BookingRecord booking) {
    _bookings = [booking, ..._bookings];
    notifyListeners();
  }

  void updateBookingStatus({
    required DateTime createdAt,
    required String status,
    required Color statusColor,
  }) {
    _bookings = [
      for (final booking in _bookings)
        if (booking.createdAt == createdAt)
          BookingRecord(
            remoteId: booking.remoteId,
            serviceName: booking.serviceName,
            providerName: booking.providerName,
            scheduleLabel: booking.scheduleLabel,
            addressLabel: booking.addressLabel,
            addressDetails: booking.addressDetails,
            paymentLabel: booking.paymentLabel,
            note: booking.note,
            status: status,
            statusColor: statusColor,
            accentColor: booking.accentColor,
            createdAt: booking.createdAt,
          )
        else
          booking,
    ];
    notifyListeners();
  }
}

final BookingStore bookingStore = BookingStore();

BookingRecord bookingFromApi(
  dynamic response, {
  String fallbackServiceName = 'Ø®Ø¯Ù…Ø©',
  String fallbackProviderName = 'ØºÙŠØ± Ù…Ø­Ø¯Ø¯',
  String fallbackScheduleLabel = 'Ù„Ù… ÙŠØ­Ø¯Ø¯ Ø§Ù„Ù…ÙˆØ¹Ø¯',
  String fallbackAddress = '',
  String fallbackPaymentLabel = 'Ù„Ù… ÙŠØ­Ø¯Ø¯ Ø§Ù„Ø¯ÙØ¹',
  String fallbackNote = '',
}) {
  final data = unwrapApiData(response);
  final json = data is Map ? data : response is Map ? response : <dynamic, dynamic>{};
  final service = json['service'] is Map ? json['service'] as Map<dynamic, dynamic> : null;
  final tasker = json['tasker'] is Map
      ? json['tasker'] as Map<dynamic, dynamic>
      : json['artisan'] is Map
          ? json['artisan'] as Map<dynamic, dynamic>
          : null;

  final status = readString(json, const ['status', 'requestStatus']) ?? 'PENDING';
  final scheduledAtText = readString(json, const [
    'scheduledAt',
    'scheduledDate',
    'appointmentAt',
  ]);
  final createdAtText = readString(json, const ['createdAt', 'createdDate']);
  final createdAt = DateTime.tryParse(createdAtText ?? '') ?? DateTime.now();

  return BookingRecord(
    remoteId: json['id'] ?? json['requestId'],
    serviceName: readString(json, const ['serviceName', 'title']) ??
        (service == null ? null : readString(service, const ['name', 'title'])) ??
        fallbackServiceName,
    providerName: readString(json, const ['taskerName', 'artisanName', 'providerName']) ??
        (tasker == null ? null : readString(tasker, const ['name', 'fullName'])) ??
        fallbackProviderName,
    scheduleLabel: scheduledAtText ?? fallbackScheduleLabel,
    addressLabel: 'Ø§Ù„Ø¹Ù†ÙˆØ§Ù†',
    addressDetails: readString(json, const ['address', 'location']) ?? fallbackAddress,
    paymentLabel: readString(json, const ['paymentMethod', 'paymentLabel']) ??
        fallbackPaymentLabel,
    note: readString(json, const ['note', 'description']) ?? fallbackNote,
    status: _statusLabel(status),
    statusColor: _statusColor(status),
    accentColor: const Color(0xFF1565C0),
    createdAt: createdAt,
  );
}

String _statusLabel(String status) {
  switch (status.toUpperCase()) {
    case 'ACCEPTED':
      return 'Ù…Ù‚Ø¨ÙˆÙ„';
    case 'IN_PROGRESS':
      return 'Ù‚ÙŠØ¯ Ø§Ù„ØªÙ†ÙÙŠØ°';
    case 'DONE':
      return 'Ù…ÙƒØªÙ…Ù„';
    case 'CANCELED':
    case 'CANCELLED':
      return 'Ù…Ù„ØºÙŠ';
    case 'REJECTED':
      return 'Ù…Ø±ÙÙˆØ¶';
    case 'PENDING':
    default:
      return 'Ù‚ÙŠØ¯ Ø§Ù„ØªØ£ÙƒÙŠØ¯';
  }
}

Color _statusColor(String status) {
  switch (status.toUpperCase()) {
    case 'ACCEPTED':
    case 'DONE':
      return const Color(0xFF2E7D32);
    case 'IN_PROGRESS':
    case 'PENDING':
      return const Color(0xFFE65100);
    case 'CANCELED':
    case 'CANCELLED':
    case 'REJECTED':
      return const Color(0xFFC62828);
    default:
      return const Color(0xFF1565C0);
  }
}
