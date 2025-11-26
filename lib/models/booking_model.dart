class BookingModel {
  final String route;
  final int passengerCount;
  final String departureTime;
  final String userFirstName;
  final String userLastName;
  final String userPhone;

  BookingModel({
    required this.route,
    required this.passengerCount,
    required this.departureTime,
    required this.userFirstName,
    required this.userLastName,
    required this.userPhone,
  });

  String toTelegramMessage() {
    return '''
🚌 <b>Yangi buyurtma</b>

👤 Ism: $userFirstName $userLastName
📞 Telefon: $userPhone

📍 Yo'nalish: $route
👥 Yo'lovchilar: $passengerCount kishi
⏰ Ketish vaqti: $departureTime
''';
  }

  Map<String, dynamic> toJson() {
    return {
      'route': route,
      'passengerCount': passengerCount,
      'departureTime': departureTime,
      'userFirstName': userFirstName,
      'userLastName': userLastName,
      'userPhone': userPhone,
    };
  }
}
