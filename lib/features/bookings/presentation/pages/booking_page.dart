import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm schedule'),
        actions: const [CircleAvatar()],
      ),
      bottomNavigationBar: BottomAppBar(
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.navy,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Continue to payment'),
              Icon(Icons.arrow_forward),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Schedule your service',
                  style: TextStyle(
                    fontSize: 25,
                    color: AppColors.navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Choose a preferred date and time for your concierge appointment.',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Service Location'.toUpperCase(),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[400],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text(
                        'Change Address',
                        style: TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  margin: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const ListTile(
                    leading: CircleAvatar(child: Icon(Icons.location_pin)),
                    title: Text(
                      'The Grand Residence',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '42nd Penthouse, skyline Blvd, Metropolis',
                      style: TextStyle(fontSize: 16, color: AppColors.navy),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                CalendarDatePicker(
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2060),
                  onDateChanged: (pickedDate) {
                    setState(() => _selectedDate = pickedDate);
                  },
                ),
                const Text(
                  'Choose a Time slot',
                  style: TextStyle(
                    fontSize: 19,
                    color: AppColors.navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const _TimeSlotSection(period: 'MORNING'),
                const _TimeSlotSection(period: 'AFTERNOON'),
                const _TimeSlotSection(period: 'EVENING'),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: AppColors.navy,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Estimated Total'.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white60,
                              letterSpacing: 1,
                              fontSize: 13,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(99, 67, 92, 159),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Premium Service'.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        '\$245.00',
                        style: TextStyle(
                          fontSize: 30,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 40),
                      Row(
                        children: [
                          const Icon(Icons.timer, color: Colors.white, size: 19),
                          const SizedBox(width: 5),
                          const Text(
                            '2.5 Hours',
                            style: TextStyle(color: Colors.white),
                          ),
                          const SizedBox(width: 15),
                          Icon(Icons.circle, color: Colors.blue[100], size: 5),
                          const SizedBox(width: 15),
                          const Icon(
                            Icons.security,
                            color: Colors.white,
                            size: 19,
                          ),
                          const SizedBox(width: 5),
                          const Text(
                            'Insured',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeSlotSection extends StatelessWidget {
  final String period;

  const _TimeSlotSection({required this.period});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Row(
        children: [
          const Icon(Icons.sunny, size: 17),
          Text(
            period,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      subtitle: Row(
        children: const [
          _TimeChip(label: '09:00AM'),
          SizedBox(width: 10),
          _TimeChip(label: '10:30AM'),
        ],
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  final String label;

  const _TimeChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.symmetric(vertical: 11.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}
