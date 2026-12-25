import 'package:flutter/material.dart';
import 'package:localfixers/app/navigation/buyer_shell.dart';
import 'package:localfixers/app/navigation/seller_shell.dart';
import 'package:localfixers/core/widgets/loading_widget.dart';
import 'package:localfixers/features/auth/domain/enums/user_role.dart';
import 'package:localfixers/features/auth/presentation/controllers/auth_controller.dart';
import 'package:localfixers/features/auth/presentation/pages/auth_page.dart';
import 'package:localfixers/features/marketplace/presentation/pages/seller_services_page.dart';
import 'package:provider/provider.dart';

class AppRouter {
  AppRouter._();

  static const String auth = '/auth';
  static const String buyerShell = '/buyer';
  static const String sellerShell = '/seller';
  static const String home = '/home';

  static Map<String, WidgetBuilder> get routes => {
        auth: (_) => const AuthPage(),
        buyerShell: (_) => const BuyerShell(),
        sellerShell: (_) => const SellerShell(),
        home: (_) => const SellerServicesPage(),
      };
}

class AuthGateView extends StatefulWidget {
  const AuthGateView({super.key});

  @override
  State<AuthGateView> createState() => _AuthGateViewState();
}

class _AuthGateViewState extends State<AuthGateView>
    with WidgetsBindingObserver {
  bool _isChecking = true;
  Widget _targetScreen = const SellerServicesPage();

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
    final expired = await context.read<AuthController>().handleAppResumed();
    if (expired == null || !mounted) return;
    setState(() {
      _targetScreen = AuthPage(sessionExpired: expired);
    });
  }

  Future<void> _restoreSession() async {
    final result = await context.read<AuthController>().restoreSession();
    if (!mounted) return;

    Widget nextScreen;
    if (result.role == UserRole.buyer) {
      nextScreen = const BuyerShell();
    } else if (result.role == UserRole.seller) {
      nextScreen = const SellerShell();
    } else if (result.expiredByInactivity) {
      nextScreen = const AuthPage(sessionExpired: true);
    } else {
      nextScreen = const SellerServicesPage();
    }

    setState(() {
      _targetScreen = nextScreen;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(body: LoadingWidget());
    }
    return _targetScreen;
  }
}
