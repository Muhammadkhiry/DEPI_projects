import 'package:flutter/material.dart';
import 'package:smart_health_app/features/doctors/presentation/views/find_doctors_view.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_colors.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: FindDoctorsScreen(),
  ));
}

class SmartHealthApp extends StatelessWidget {
  const SmartHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Smart Health',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.neutralBg,
        primaryColor: AppColors.primary,
        fontFamily: 'Plus Jakarta Sans',
        useMaterial3: true,
      ),
    );
  }
}
