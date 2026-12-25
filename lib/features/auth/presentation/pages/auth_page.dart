import 'package:flutter/material.dart';
import 'package:localfixers/app/navigation/buyer_shell.dart';
import 'package:localfixers/app/navigation/seller_shell.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/features/auth/domain/enums/user_role.dart';
import 'package:localfixers/features/auth/presentation/controllers/auth_controller.dart';
import 'package:localfixers/features/auth/presentation/widgets/auth_form.dart';
import 'package:provider/provider.dart';

class AuthPage extends StatefulWidget {
  final bool sessionExpired;

  const AuthPage({
    super.key,
    this.sessionExpired = false,
  });

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLogin = true;
  bool _keepSignedIn = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  UserRole? _selectedRole;

  @override
  void initState() {
    super.initState();
    if (widget.sessionExpired) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'You were signed out after 7 days of inactivity. Please sign in again.',
              ),
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _navigateToShell(UserRole role) {
    final destination = role == UserRole.buyer
        ? const BuyerShell()
        : const SellerShell();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  Future<void> _onFormSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    if (!_isLogin && _selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a role')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authController = context.read<AuthController>();
      if (_isLogin) {
        final user = await authController.signIn(
          email: email,
          password: password,
          keepSignedIn: _keepSignedIn,
        );
        if (mounted && user != null) {
          _navigateToShell(user.role);
        }
      } else {
        final role = _selectedRole!;
        await authController.signUp(
          email: email,
          fullName: name,
          phoneNumber: phone,
          password: password,
          role: role,
        );
        if (mounted) {
          _navigateToShell(role);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception:', '').trim()),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Fixers'),
        actions: [
          TextButton(
            onPressed: () {},
            child: Text(
              _isLogin ? '' : 'Help',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _isLogin ? 'Welcome Back' : 'Create Your Account',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _isLogin
                            ? 'Please enter your credential to access your horizon'
                            : 'Start your journey with Local Fixers',
                        style: const TextStyle(fontSize: 17),
                      ),
                      const SizedBox(height: 20),
                      AuthForm(
                        formKey: _formKey,
                        isLogin: _isLogin,
                        isLoading: _isLoading,
                        obscurePassword: _obscurePassword,
                        keepSignedIn: _keepSignedIn,
                        selectedRole: _selectedRole,
                        nameController: _nameController,
                        emailController: _emailController,
                        phoneController: _phoneController,
                        passwordController: _passwordController,
                        onRoleSelected: (role) =>
                            setState(() => _selectedRole = role),
                        onTogglePasswordVisibility: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                        onKeepSignedInChanged: (val) =>
                            setState(() => _keepSignedIn = val),
                        onSubmit: _onFormSubmit,
                      ),
                      const SizedBox(height: 30),
                      const _SocialAuthSection(),
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _isLogin
                                ? 'New to Local Fixer?'
                                : 'Already have an account?',
                            style: const TextStyle(fontSize: 17),
                          ),
                          TextButton(
                            onPressed: () =>
                                setState(() => _isLogin = !_isLogin),
                            child: Text(
                              _isLogin ? 'Sign Up' : 'Sign In',
                              style: const TextStyle(
                                fontSize: 17,
                                color: AppColors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        _isLogin
                            ? ''
                            : 'BY JOINING YOU AGREE TO OUR TERMS OF SERVICE & PRIVACY POLICY',
                        style: const TextStyle(
                          wordSpacing: 3,
                          fontWeight: FontWeight.w300,
                        ),
                        textAlign: TextAlign.center,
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

class _SocialAuthSection extends StatelessWidget {
  const _SocialAuthSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Row(
          children: [
            Expanded(child: Divider()),
            SizedBox(width: 9),
            Text('Or continue with', style: TextStyle(fontSize: 17)),
            SizedBox(width: 9),
            Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 30),
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.blueGrey[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextButton(
                  onPressed: () {},
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.g_mobiledata, color: AppColors.navy, size: 40),
                      Text(
                        'Google',
                        style: TextStyle(
                          fontSize: 20,
                          color: AppColors.navy,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.blueGrey[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextButton(
                  onPressed: () {},
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.apple, color: AppColors.navy, size: 35),
                      Text(
                        'Apple',
                        style: TextStyle(
                          fontSize: 20,
                          color: AppColors.navy,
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
      ],
    );
  }
}
