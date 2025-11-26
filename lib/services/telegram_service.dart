import 'dart:convert';
import 'package:http/http.dart' as http;

class TelegramService {
  static const String _botToken = '8371286015:AAH2r9FqwpmHi5bYDQ6EL9U-3SkVQSsapGs';
  static const String _chatId = '-1002998599411';
  
  static Future<bool> sendMessage(String message) async {
    try {
      final url = Uri.parse(
        'https://api.telegram.org/bot$_botToken/sendMessage',
      );
      
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'chat_id': _chatId,
          'text': message,
          'parse_mode': 'HTML',
        }),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Telegram xabar yuborishda xatolik: $e');
      return false;
    }
  }
}
