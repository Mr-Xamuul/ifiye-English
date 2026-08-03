import 'package:flutter/material.dart';
import '../../app/theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: AppTheme.background,
    body: SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.surface,
                border: Border.fromBorderSide(
                  BorderSide(color: AppTheme.secondary, width: 2),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Icon(
                  Icons.school_rounded,
                  color: AppTheme.primary,
                  size: 45,
                ),
              ),
            ),
            SizedBox(height: 22),
            Text(
              'ifiye English',
              style: TextStyle(
                color: AppTheme.primary,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'English ku baro Af-Soomaali',
              style: TextStyle(color: Color(0xFFAAB5CC), fontSize: 16),
            ),
            SizedBox(height: 36),
            CircularProgressIndicator(color: AppTheme.secondary),
          ],
        ),
      ),
    ),
  );
}
