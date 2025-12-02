import 'package:flutter/cupertino.dart';
import 'config/app_colors.dart';
import './screens/home_screen.dart';

void main() {
  runApp(const PixiPopApp());
}

class PixiPopApp extends StatelessWidget {
  const PixiPopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      title: 'PixiPop',
      debugShowCheckedModeBanner: false,
      theme: const CupertinoThemeData(
        primaryColor: AppColors.lavender,
        scaffoldBackgroundColor: AppColors.creamBg,
        barBackgroundColor: AppColors.creamBg,
        textTheme: CupertinoTextThemeData(
          textStyle: TextStyle(color: CupertinoColors.black),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
