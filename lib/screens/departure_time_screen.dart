import 'package:flutter/material.dart';
import '../controllers/user_controller.dart';
import '../controllers/booking_controller.dart';
import '../models/booking_model.dart';

class DepartureTimeScreen extends StatelessWidget {
  final String route;
  final int passengerCount;

  const DepartureTimeScreen({
    super.key,
    required this.route,
    required this.passengerCount,
  });

  Future<void> _selectDepartureTime(BuildContext context, String timeOption) async {
    String fullDateTime;
    String timeForTelegram;
    
    if (timeOption == 'Ertaga') {
      // Ertaga sanasini olish
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      
      // Soatni tanlash - iOS stilida bottom sheet
      if (!context.mounted) return;
      
      TimeOfDay? selectedTime;
      
      await showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (BuildContext context) {
          TimeOfDay tempTime = TimeOfDay.now();
          return Container(
            height: 350,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Bekor qilish'),
                    ),
                    const Text(
                      'Soatni tanlang',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        selectedTime = tempTime;
                        Navigator.of(context).pop();
                      },
                      child: const Text('OK'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Soat
                      Expanded(
                        child: ListWheelScrollView.useDelegate(
                          itemExtent: 50,
                          diameterRatio: 1.5,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (index) {
                            tempTime = TimeOfDay(hour: index, minute: tempTime.minute);
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            builder: (context, index) {
                              if (index < 0 || index > 23) return null;
                              return Center(
                                child: Text(
                                  index.toString().padLeft(2, '0'),
                                  style: const TextStyle(fontSize: 24),
                                ),
                              );
                            },
                            childCount: 24,
                          ),
                        ),
                      ),
                      const Text(':', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      // Daqiqa
                      Expanded(
                        child: ListWheelScrollView.useDelegate(
                          itemExtent: 50,
                          diameterRatio: 1.5,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (index) {
                            tempTime = TimeOfDay(hour: tempTime.hour, minute: index);
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            builder: (context, index) {
                              if (index < 0 || index > 59) return null;
                              return Center(
                                child: Text(
                                  index.toString().padLeft(2, '0'),
                                  style: const TextStyle(fontSize: 24),
                                ),
                              );
                            },
                            childCount: 60,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );

      if (selectedTime == null) return;

      // Tanlangan sana va vaqtni formatlash
      final dateTime = DateTime(
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
        selectedTime!.hour,
        selectedTime!.minute,
      );

      final formattedDate = '${dateTime.day}.${dateTime.month}.${dateTime.year}';
      final formattedTime = '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      fullDateTime = '$formattedDate, $formattedTime';
      timeForTelegram = 'Ertaga, soat: $formattedTime';

      if (!context.mounted) return;
      _showConfirmationDialog(context, fullDateTime, timeForTelegram);
    } else {
      // Hozir
      fullDateTime = timeOption;
      timeForTelegram = timeOption;
      _showConfirmationDialog(context, fullDateTime, timeForTelegram);
    }
  }

  Future<void> _showConfirmationDialog(BuildContext context, String timeOption, String timeForTelegram) async {
    // User ma'lumotlarini olish
    final userController = UserController();
    final user = userController.currentUser;
    
    if (!context.mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buyurtma ma\'lumotlari'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (user != null) ...[
              Text('Ism: ${user.firstName} ${user.lastName}', 
                style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text('Telefon: ${user.phoneNumber}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
            ],
            Text('Yo\'nalish: $route'),
            const SizedBox(height: 8),
            Text('Yo\'lovchilar: $passengerCount kishi'),
            const SizedBox(height: 8),
            Text('Ketish vaqti: $timeOption'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton.icon(
            onPressed: () => _sendToTelegram(context, timeForTelegram),
            icon: const Icon(Icons.send),
            label: const Text('Telegram guruhga yuborish'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black87,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendToTelegram(BuildContext context, timeOption) async {
    // Loading dialog ko'rsatish
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    final userController = UserController();
    final user = userController.currentUser;

    if (user == null) {
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User ma\'lumotlari topilmadi'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Booking model yaratish
    final booking = BookingModel(
      route: route,
      passengerCount: passengerCount,
      departureTime: timeOption,
      userFirstName: user.firstName,
      userLastName: user.lastName,
      userPhone: user.phoneNumber,
    );

    // Booking controller orqali yuborish
    final bookingController = BookingController();
    final success = await bookingController.submitBooking(booking);
    
    if (!context.mounted) return;
    
    // Loading dialog yopish
    Navigator.of(context).pop();
    
    // Confirmation dialog yopish
    Navigator.of(context).pop();
    
    // Bosh sahifaga qaytish
    Navigator.of(context).popUntil((route) => route.isFirst);
    
    // Xabar ko'rsatish
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success 
            ? '✓ Xabar Telegram guruhga yuborildi!' 
            : '✗ Xatolik yuz berdi. Qaytadan urinib ko\'ring.',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Qachon ketmoqchisiz?'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.access_time,
              size: 100,
              color: Colors.black87,
            ),
            const SizedBox(height: 32),
            Card(
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      route,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.people, color: Colors.black87),
                        const SizedBox(width: 8),
                        Text(
                          '$passengerCount kishi',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            Text(
              'Qachon ketmoqchisiz?',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 0,
              child: InkWell(
                onTap: () => _selectDepartureTime(context, 'Hozir'),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.play_arrow, size: 32, color: Colors.black87),
                      const SizedBox(width: 12),
                      Text(
                        'Hozir',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              child: InkWell(
                onTap: () => _selectDepartureTime(context, 'Ertaga'),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.today, size: 32, color: Colors.black87),
                      const SizedBox(width: 12),
                      Text(
                        'Ertaga',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
