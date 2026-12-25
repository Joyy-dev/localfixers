import 'package:flutter/material.dart';
import 'package:localfixers/models/booking_item.dart';

class BookingColors {
  static const navy = Color(0xFF00174A);
  static const green = Color(0xFF005234);
  static const softBg = Color(0xFFEDF0FF);
}

class BookingFilterTab {
  final String label;
  final int count;

  const BookingFilterTab({required this.label, required this.count});
}

class BookingFilterBar extends StatelessWidget {
  final List<BookingFilterTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const BookingFilterBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final tab = tabs[index];
          final isSelected = index == selectedIndex;
          return ChoiceChip(
            selected: isSelected,
            onSelected: (_) => onSelected(index),
            selectedColor: BookingColors.navy,
            backgroundColor: Colors.white,
            showCheckmark: false,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(
                color: isSelected
                    ? BookingColors.navy
                    : const Color(0xFFD6DCF5),
              ),
            ),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tab.label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : BookingColors.navy,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                if (tab.count > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.2)
                          : BookingColors.softBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${tab.count}',
                      style: TextStyle(
                        color: isSelected ? Colors.white : BookingColors.navy,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class BookingStatusPill extends StatelessWidget {
  final BookingStatus status;

  const BookingStatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label.toUpperCase(),
        style: TextStyle(
          color: status.color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class BookingInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? iconColor;

  const BookingInfoRow({
    super.key,
    required this.icon,
    required this.text,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: iconColor ?? BookingColors.green),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF334155),
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

class BookingEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const BookingEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: BookingColors.softBg,
            child: Icon(icon, size: 28, color: BookingColors.navy),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: BookingColors.navy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
