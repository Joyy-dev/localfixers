import 'package:flutter/material.dart';
import 'package:localfixers/app/app_providers.dart';
import 'package:localfixers/app/router/app_router.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/app/theme/app_theme.dart';

class LocalFixersApp extends StatelessWidget {
  const LocalFixersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppProviders.wrap(
      child: MaterialApp(
        home: const AuthGateView(),
        routes: AppRouter.routes,
        color: AppColors.appBarBackground,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
      ),
    );
  }
}
