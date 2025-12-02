import 'package:flutter/cupertino.dart';

class FilterPreview extends StatelessWidget {
  final Color color;
  final String name;
  final VoidCallback onTap;

  const FilterPreview({
    super.key,
    required this.color,
    required this.name,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: CupertinoColors.systemGrey.withOpacity(0.4),
                  width: 2,
                ),
                image: const DecorationImage(
                  image: NetworkImage('https://picsum.photos/400/500'),
                  fit: BoxFit.cover,
                  opacity: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              name,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: CupertinoColors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
