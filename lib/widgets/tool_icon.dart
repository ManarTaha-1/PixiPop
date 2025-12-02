import 'package:flutter/cupertino.dart';

class ToolIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const ToolIcon(
    this.icon,
    this.label,
    this.onTap, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon, 
              color: CupertinoColors.systemGrey, // اللون متوافق مع iOS
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12, 
                color: CupertinoColors.systemGrey, // نفس اللون
              ),
            ),
          ],
        ),
      ),
    );
  }
}
