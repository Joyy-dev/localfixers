import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:localfixers/screens/auth_screen.dart';
import 'package:localfixers/screens/home_screens.dart';
import 'package:localfixers/screens/widget/buyer_bottom_bar.dart';
import 'package:localfixers/screens/widget/seller_bottom_bar.dart';
import 'package:localfixers/services/auth.dart';
import 'package:localfixers/services/session_manager.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> with WidgetsBindingObserver {
  final Auth _auth = Auth();
  final SessionManager _sessionManager = SessionManager();

  bool _isChecking = true;
  Widget _targetScreen = const HomeScreens();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restoreSession();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _handleAppResumed();
    }
  }

  Future<void> _handleAppResumed() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final isValid = await _sessionManager.isSessionValid();
    if (isValid) {
      await _sessionManager.recordActivity();
      return;
    }

    final expired = await _sessionManager.didExpireDueToInactivity();
    await _auth.signOut();
    if (mounted) {
      setState(() {
        _targetScreen = AuthScreen(sessionExpired: expired);
      });
    }
  }

  Future<void> _restoreSession() async {
    final result = await _auth.restoreActiveSession();
    if (!mounted) return;

    Widget nextScreen;
    if (result.role == Auth.roleBuyer) {
      nextScreen = const BuyerBottomBar();
    } else if (result.role == Auth.roleSeller) {
      nextScreen = const SellerBottomBar();
    } else if (result.expiredByInactivity) {
      nextScreen = const AuthScreen(sessionExpired: true);
    } else {
      nextScreen = const HomeScreens();
    }

    setState(() {
      _targetScreen = nextScreen;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    return _targetScreen;
  }
}
