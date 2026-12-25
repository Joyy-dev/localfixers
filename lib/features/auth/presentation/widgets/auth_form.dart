import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/core/utils/validators.dart';
import 'package:localfixers/core/widgets/app_button.dart';
import 'package:localfixers/core/widgets/app_text_field.dart';
import 'package:localfixers/features/auth/domain/enums/user_role.dart';
import 'package:localfixers/features/auth/presentation/widgets/role_selector.dart';

class AuthForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final bool isLogin;
  final bool isLoading;
  final bool obscurePassword;
  final bool keepSignedIn;
  final UserRole? selectedRole;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final ValueChanged<UserRole> onRoleSelected;
  final VoidCallback onTogglePasswordVisibility;
  final ValueChanged<bool> onKeepSignedInChanged;
  final VoidCallback onSubmit;

  const AuthForm({
    super.key,
    required this.formKey,
    required this.isLogin,
    required this.isLoading,
    required this.obscurePassword,
    required this.keepSignedIn,
    required this.selectedRole,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.passwordController,
    required this.onRoleSelected,
    required this.onTogglePasswordVisibility,
    required this.onKeepSignedInChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          if (!isLogin) ...[
            RoleSelector(
              selectedRole: selectedRole,
              onSelected: onRoleSelected,
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: nameController,
              label: 'FULL NAME',
              hintText: 'Alex Morgan',
              validator: (v) =>
                  Validators.requiredField(v, 'Please enter your name'),
            ),
            const SizedBox(height: 20),
          ],
          AppTextField(
            controller: emailController,
            label: 'EMAIL ADDRESS',
            hintText: isLogin ? 'name@company.com' : 'alex@fixora.com',
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          const SizedBox(height: 20),
          if (!isLogin) ...[
            AppTextField(
              controller: phoneController,
              label: 'PHONE NUMBER',
              hintText: '+234 000 238 0000',
              keyboardType: TextInputType.phone,
              validator: (v) =>
                  Validators.requiredField(v, 'Enter Your Phone Number'),
            ),
          ],
          AppTextField(
            controller: passwordController,
            label: 'PASSWORD',
            hintText: '********',
            obscureText: obscurePassword,
            labelTrailing: TextButton(
              onPressed: () {},
              child: Text(
                isLogin ? 'Forgot Password?' : '',
                style: const TextStyle(color: AppColors.green),
              ),
            ),
            suffixIcon: IconButton(
              onPressed: onTogglePasswordVisibility,
              icon: Icon(
                obscurePassword ? Icons.visibility : Icons.visibility_off,
              ),
            ),
            validator: Validators.password,
          ),
          if (isLogin) ...[
            CheckboxListTile(
              value: keepSignedIn,
              title: const Text('Keep me signed in'),
              subtitle: const Text(
                'Stay signed in while active; expires after 7 days of inactivity',
                style: TextStyle(fontSize: 12),
              ),
              onChanged: (value) => onKeepSignedInChanged(value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ],
          const SizedBox(height: 20),
          AppButton(
            label: isLogin ? 'Sign In' : 'Join The Local Fixers',
            onPressed: onSubmit,
            isLoading: isLoading,
            useGradient: true,
          ),
        ],
      ),
    );
  }
}
