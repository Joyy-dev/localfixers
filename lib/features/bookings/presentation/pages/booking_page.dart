import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/core/utils/currency_formatter.dart';
import 'package:localfixers/features/bookings/domain/entities/booking.dart';
import 'package:localfixers/features/bookings/domain/enums/booking_status.dart';
import 'package:localfixers/features/bookings/presentation/controllers/booking_controller.dart';
import 'package:localfixers/features/marketplace/domain/entities/service.dart';
import 'package:provider/provider.dart';

class BookingPage extends StatefulWidget {
  final Service? service;

  const BookingPage({super.key, this.service});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const Map<String, List<String>> _slotGroups = {
    'MORNING': [
      '08:30 AM - 10:30 AM',
      '09:00 AM - 11:00 AM',
      '10:30 AM - 12:30 PM',
    ],
    'AFTERNOON': [
      '01:00 PM - 03:00 PM',
      '02:30 PM - 04:30 PM',
      '04:00 PM - 06:00 PM',
    ],
    'EVENING': [
      '06:00 PM - 08:00 PM',
      '07:30 PM - 09:30 PM',
    ],
  };

  late DateTime _selectedDate;
  String _selectedTimeSlot = '09:00 AM - 11:00 AM';
  String _addressTitle = 'The Grand Residence';
  String _addressLine = '42nd Penthouse, Skyline Blvd, Metropolis';
  String _selectedPaymentMethod = 'Visa •••• 4242';
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String get _serviceTitle =>
      widget.service?.title ?? 'Elite Home Sanctuary Package';
  String get _serviceCategory => widget.service?.serviceCategory ?? 'Cleaning';
  String get _providerName => widget.service?.sellerName ?? 'Julian Vance';
  double get _providerRating => widget.service?.rating ?? 4.9;
  double get _price => widget.service?.price ?? 245.00;
  String get _duration => '2.0 Hours';

  String _formatDateLabel(DateTime date) {
    final weekday = _weekdays[date.weekday - 1];
    final month = _months[date.month - 1];
    return '$weekday, $month ${date.day}';
  }

  Future<void> _openAddressSheet() async {
    final presets = [
      (
        'The Grand Residence',
        '42nd Penthouse, Skyline Blvd, Metropolis',
      ),
      (
        'Harbor View Lofts',
        '18 Harbor View Lofts, Suite 9B, Metropolis',
      ),
      (
        'Parkside Apartment',
        '710 Parkside Avenue, Apt 14A, Metropolis',
      ),
    ];

    final titleCtrl = TextEditingController(text: _addressTitle);
    final lineCtrl = TextEditingController(text: _addressLine);
    final formKey = GlobalKey<FormState>();

    final picked = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Service Address',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...presets.map(
                    (preset) => Card(
                      elevation: 0,
                        color: preset.$2 == _addressLine
                            ? AppColors.scaffoldBackground
                            : Colors.grey[50],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: preset.$2 == _addressLine
                              ? AppColors.navy
                              : const Color(0xFFD6DCF5),
                        ),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.navy,
                        ),
                        title: Text(
                          preset.$1,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.navy,
                          ),
                        ),
                        subtitle: Text(preset.$2),
                        onTap: () => Navigator.pop(ctx, preset),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Or enter a custom address',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: 'Location Label (e.g. Home, Office)',
                      filled: true,
                      fillColor: AppColors.scaffoldBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter a label'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: lineCtrl,
                    decoration: InputDecoration(
                      labelText: 'Street Address & Unit',
                      filled: true,
                      fillColor: AppColors.scaffoldBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().length < 6)
                        ? 'Enter a complete street address'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        if (!formKey.currentState!.validate()) return;
                        Navigator.pop(
                          ctx,
                          (titleCtrl.text.trim(), lineCtrl.text.trim()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Use This Address'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    titleCtrl.dispose();
    lineCtrl.dispose();

    if (picked != null && mounted) {
      setState(() {
        _addressTitle = picked.$1;
        _addressLine = picked.$2;
      });
    }
  }

  Future<void> _openPaymentConfirmationSheet() async {
    final paymentMethods = [
      'Visa •••• 4242',
      'Apple Pay',
      'Pay on Arrival',
    ];
    String chosenMethod = _selectedPaymentMethod;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Confirm & Pay',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SummaryLine(label: 'Service', value: _serviceTitle),
                  _SummaryLine(label: 'Provider', value: _providerName),
                  _SummaryLine(
                    label: 'Schedule',
                    value:
                        '${_formatDateLabel(_selectedDate)} • $_selectedTimeSlot',
                  ),
                  _SummaryLine(label: 'Address', value: _addressLine),
                  if (_notesController.text.trim().isNotEmpty)
                    _SummaryLine(
                      label: 'Notes',
                      value: _notesController.text.trim(),
                    ),
                  const Divider(height: 24),
                  const Text(
                    'Payment Method',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...paymentMethods.map((method) {
                    final isSelected = method == chosenMethod;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setSheetState(() => chosenMethod = method),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.scaffoldBackground
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.navy
                                  : AppColors.cardBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                                color: isSelected
                                    ? AppColors.navy
                                    : Colors.grey,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                method,
                                style: TextStyle(
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: AppColors.navy,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Due',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(_price),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        _selectedPaymentMethod = chosenMethod;
                        Navigator.pop(ctx, true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Confirm Booking',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final newId =
        'LF-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}';
    final booking = Booking(
      id: newId,
      serviceTitle: _serviceTitle,
      category: _serviceCategory,
      counterpartyName: _providerName,
      counterpartySubtitle:
          '$_serviceCategory Specialist • ${_providerRating.toStringAsFixed(1)} ★',
      dateLabel: _formatDateLabel(_selectedDate),
      timeSlot: _selectedTimeSlot,
      address: _addressLine,
      duration: _duration,
      price: _price,
      status: BookingStatus.pending,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    context.read<BookingController>().createBooking(booking);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.green, size: 28),
            SizedBox(width: 10),
            Text('Booking Requested'),
          ],
        ),
        content: Text(
          'Your booking ($newId) for $_serviceTitle on ${_formatDateLabel(_selectedDate)} ($_selectedTimeSlot) has been submitted.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.navy,
              foregroundColor: Colors.white,
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    );

    if (mounted) {
      Navigator.pop(context, booking);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm schedule'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: CircleAvatar(
              backgroundColor: AppColors.scaffoldBackground,
              child: Icon(Icons.event_available, color: AppColors.navy),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        elevation: 8,
        child: ElevatedButton(
          onPressed: _openPaymentConfirmationSheet,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.navy,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Continue to payment • ${CurrencyFormatter.format(_price)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward, size: 18),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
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
                style: TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: const Color(0xFFD6DCF5)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.scaffoldBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.home_repair_service_outlined,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _serviceTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$_providerName • $_serviceCategory • ${_providerRating.toStringAsFixed(1)} ★',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Service Location'.toUpperCase(),
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: _openAddressSheet,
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
              InkWell(
                onTap: _openAddressSheet,
                borderRadius: BorderRadius.circular(15),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: const Color(0xFFD6DCF5)),
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.scaffoldBackground,
                      child: Icon(Icons.location_pin, color: AppColors.navy),
                    ),
                    title: Text(
                      _addressTitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      _addressLine,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.navy,
                      ),
                    ),
                    trailing: const Icon(Icons.edit_outlined, size: 18),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: const Color(0xFFD6DCF5)),
                ),
                child: CalendarDatePicker(
                  initialDate: _selectedDate,
                  firstDate: today,
                  lastDate: DateTime(today.year + 2),
                  onDateChanged: (pickedDate) {
                    setState(() => _selectedDate = pickedDate);
                  },
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Choose a Time slot',
                style: TextStyle(
                  fontSize: 19,
                  color: AppColors.navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ..._slotGroups.entries.map(
                (entry) => _TimeSlotSection(
                  period: entry.key,
                  slots: entry.value,
                  selectedSlot: _selectedTimeSlot,
                  onSelected: (slot) {
                    setState(() => _selectedTimeSlot = slot);
                  },
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Access or Service Notes (Optional)',
                  hintText: 'Gate code, parking instructions, or preferences...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFD6DCF5)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFD6DCF5)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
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
                            fontSize: 12,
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
                            _formatDateLabel(_selectedDate).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CurrencyFormatter.format(_price),
                      style: const TextStyle(
                        fontSize: 30,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _selectedTimeSlot,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const Icon(Icons.timer, color: Colors.white, size: 18),
                        const SizedBox(width: 5),
                        Text(
                          _duration,
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(width: 15),
                        Icon(Icons.circle, color: Colors.blue[100], size: 5),
                        const SizedBox(width: 15),
                        const Icon(
                          Icons.security,
                          color: Colors.white,
                          size: 18,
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
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeSlotSection extends StatelessWidget {
  final String period;
  final List<String> slots;
  final String selectedSlot;
  final ValueChanged<String> onSelected;

  const _TimeSlotSection({
    required this.period,
    required this.slots,
    required this.selectedSlot,
    required this.onSelected,
  });

  IconData get _periodIcon {
    switch (period) {
      case 'MORNING':
        return Icons.wb_sunny_outlined;
      case 'AFTERNOON':
        return Icons.light_mode_outlined;
      default:
        return Icons.nights_stay_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_periodIcon, size: 17, color: AppColors.navy),
              const SizedBox(width: 6),
              Text(
                period,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: slots
                .map(
                  (slot) => _TimeChip(
                    label: slot,
                    isSelected: slot == selectedSlot,
                    onTap: () => onSelected(slot),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TimeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.navy : const Color(0xFFD6DCF5),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: isSelected ? Colors.white : AppColors.navy,
          ),
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
