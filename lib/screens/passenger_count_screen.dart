import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'departure_time_screen.dart';

class PassengerCountScreen extends StatefulWidget {
  final String route;

  const PassengerCountScreen({
    super.key,
    required this.route,
  });

  @override
  State<PassengerCountScreen> createState() => _PassengerCountScreenState();
}

class _PassengerCountScreenState extends State<PassengerCountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passengerCountController = TextEditingController();

  @override
  void dispose() {
    _passengerCountController.dispose();
    super.dispose();
  }

  void _continueToNextStep() {
    if (_formKey.currentState!.validate()) {
      final passengerCount = int.parse(_passengerCountController.text.trim());
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DepartureTimeScreen(
            route: widget.route,
            passengerCount: passengerCount,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Necha kishilik?'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.people,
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
                        widget.route,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      const Divider(),
                      const SizedBox(height: 16),
                      Text(
                        'Necha kishi bormoqchisiz?',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _passengerCountController,
                decoration: const InputDecoration(
                  labelText: 'Yo\'lovchilar soni',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people_alt),
                  hintText: 'Masalan: 2',
                  suffixText: 'kishi',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Iltimos, yo\'lovchilar sonini kiriting';
                  }
                  final count = int.tryParse(value.trim());
                  if (count == null || count < 1) {
                    return 'Kamida 1 kishi bo\'lishi kerak';
                  }
                  if (count > 10) {
                    return 'Maksimal 10 kishi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              Card(
                elevation: 0,
                child: InkWell(
                  onTap: _continueToNextStep,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: const Text(
                      'Davom etish',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
