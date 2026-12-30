import 'package:flutter/material.dart';
import 'package:localfixers/features/auth/domain/enums/user_role.dart';

class RoleSelector extends StatelessWidget {
  final UserRole? selectedRole;
  final ValueChanged<UserRole> onSelected;

  const RoleSelector({
    super.key,
    required this.selectedRole,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.blueGrey[50],
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _RoleTab(
            title: 'Purchase a Service',
            isSelected: selectedRole == UserRole.buyer,
            onTap: () => onSelected(UserRole.buyer),
          ),
          const SizedBox(width: 10),
          _RoleTab(
            title: 'Sell a service',
            isSelected: selectedRole == UserRole.seller,
            onTap: () => onSelected(UserRole.seller),
          ),
        ],
      ),
    );
  }
}

class _RoleTab extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleTab({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          // padding: const EdgeInsets.all(15),
          backgroundColor: isSelected ? Colors.white : null,
          shape: BeveledRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.black : Colors.grey,
          ),
        ),
      ),
    );
  }
}
