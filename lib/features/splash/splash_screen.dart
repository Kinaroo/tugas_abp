import 'package:flutter/material.dart';

import '../../core/constants.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.deepNavy,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.factory_outlined, size: 80, color: AppColors.safetyOrange),
            SizedBox(height: 24),
            Text(
              'Factory Attendance',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(color: AppColors.safetyOrange),
          ],
        ),
      ),
    );
  }
}
