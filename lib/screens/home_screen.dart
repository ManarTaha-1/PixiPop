import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import '../config/app_colors.dart';
import 'editor_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);
    
    if (image != null && context.mounted) {
      Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (context) => EditorScreen(imageFile: File(image.path)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.gold,
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: CupertinoColors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: CupertinoColors.black.withOpacity(0.1),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Column(
                  children: [
                    Icon(
                      CupertinoIcons.circle_grid_hex,
                      size: 100,
                      color: CupertinoColors.white,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'PixiPop',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: CupertinoColors.white,
                        letterSpacing: 2,
                        shadows: [
                          Shadow(
                            offset: Offset(3, 3),
                            color: AppColors.coral,
                            blurRadius: 0,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Create Amazing Photos',
                style: TextStyle(
                  fontSize: 18,
                  color: CupertinoColors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 60),
              
              _buildHomeButton(
                context: context,
                icon: CupertinoIcons.cloud_upload,
                label: 'Upload Image',
                color: AppColors.lavender,
                onTap: () => _pickImage(context, ImageSource.gallery),
              ),
              const SizedBox(height: 20),
              
              _buildHomeButton(
                context: context,
                icon: CupertinoIcons.camera,
                label: 'Take Photo',
                color: AppColors.coral,
                onTap: () => _pickImage(context, ImageSource.camera),
              ),
              
              const SizedBox(height: 40),
              
              Text(
                'Tap any button to start editing',
                style: TextStyle(
                  fontSize: 14,
                  color: CupertinoColors.white.withOpacity(0.8),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHomeButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 280,
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: CupertinoColors.black.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: CupertinoColors.white, size: 28),
            const SizedBox(width: 15),
            Text(
              label,
              style: const TextStyle(
                color: CupertinoColors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}