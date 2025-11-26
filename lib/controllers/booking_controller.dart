import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../services/telegram_service.dart';

class BookingController {
  // Singleton pattern
  static final BookingController _instance = BookingController._internal();
  factory BookingController() => _instance;
  BookingController._internal();

  // Buyurtmani Telegram guruhga yuborish
  Future<bool> submitBooking(BookingModel booking) async {
    try {
      final message = booking.toTelegramMessage();
      return await TelegramService.sendMessage(message);
    } catch (e) {
      print('Buyurtma yuborishda xatolik: $e');
      return false;
    }
  }

  // Sana va vaqtni formatlash
  String formatDateTime(DateTime date, TimeOfDay time) {
    final formattedDate = '${date.day}.${date.month}.${date.year}';
    final formattedTime = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    return '$formattedDate, $formattedTime';
  }
}
