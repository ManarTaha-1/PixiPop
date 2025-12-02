import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart';
import '../config/app_colors.dart';

class ProfileMakerScreen extends StatefulWidget {
  const ProfileMakerScreen({super.key, this.image});
  final File? image;

  @override
  State<ProfileMakerScreen> createState() => _ProfileMakerScreenState();
}

class _ProfileMakerScreenState extends State<ProfileMakerScreen> {
  double _borderThickness = 8.0;
  Color _borderColor = AppColors.lavender;
  bool _glowEnabled = true;
  String _selectedShape = "circle";
  final GlobalKey _profileKey = GlobalKey();

  Future<void> _saveProfilePicture() async {
    try {
      var status = await Permission.storage.request();
      if (status.isDenied) {
        if (!mounted) return;
        showCupertinoDialog(
          context: context,
          builder: (_) => CupertinoAlertDialog(
            title: const Text("Permission Required"),
            content: const Text("Please grant storage permission"),
            actions: [
              CupertinoDialogAction(
                child: const Text("OK"),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
        return;
      }

      RenderRepaintBoundary boundary =
          _profileKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      var byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      var pngBytes = byteData!.buffer.asUint8List();

      final result = await ImageGallerySaver.saveImage(
        pngBytes,
        quality: 100,
        name: "profile_${DateTime.now().millisecondsSinceEpoch}",
      );

      if (!mounted) return;

      if (result['isSuccess']) {
        showCupertinoDialog(
          context: context,
          builder: (_) => CupertinoAlertDialog(
            title: const Text("Saved"),
            content: const Text("✓ Profile picture saved!"),
            actions: [
              CupertinoDialogAction(
                child: const Text("OK"),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      showCupertinoDialog(
        context: context,
        builder: (_) => CupertinoAlertDialog(
          title: const Text("Error"),
          content: Text("Failed to save: $e"),
          actions: [
            CupertinoDialogAction(
              child: const Text("OK"),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        backgroundColor: CupertinoColors.white,
        middle: const Text(
          "Profile Maker",
          style: TextStyle(
            color: AppColors.lavender,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.back, color: AppColors.lavender),
          onPressed: () => Navigator.pop(context),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.cloud_upload, color: AppColors.coral, size: 28),
          onPressed: _saveProfilePicture,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: RepaintBoundary(
                key: _profileKey,
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: _selectedShape == "circle" ? BoxShape.circle : BoxShape.rectangle,
                    borderRadius: _selectedShape == "rounded" ? BorderRadius.circular(40) : null,
                    border: Border.all(
                      color: _borderColor,
                      width: _borderThickness,
                    ),
                    boxShadow: _glowEnabled
                        ? [
                            BoxShadow(
                              color: _borderColor.withOpacity(0.6),
                              blurRadius: 25,
                              spreadRadius: 8,
                            ),
                            BoxShadow(
                              color: _borderColor.withOpacity(0.3),
                              blurRadius: 50,
                              spreadRadius: 15,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: CupertinoColors.systemGrey.withOpacity(0.5),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                  ),
                  child: ClipRRect(
                    borderRadius: _selectedShape == "circle"
                        ? BorderRadius.circular(280)
                        : _selectedShape == "rounded"
                            ? BorderRadius.circular(35)
                            : BorderRadius.zero,
                    child: widget.image != null
                        ? Image.file(widget.image!, fit: BoxFit.cover)
                        : Image.network(
                            'https://picsum.photos/400/400',
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: CupertinoColors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Shape:",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.lavender,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildShapeOption(CupertinoIcons.circle, "Circle", "circle"),
                    _buildShapeOption(CupertinoIcons.square, "Square", "square"),
                    _buildShapeOption(CupertinoIcons.rectangle, "Rounded", "rounded"),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Icon(CupertinoIcons.line_horizontal_3, color: AppColors.lavender, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      "Border Thickness:",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const Spacer(),
                    Text(
                      _borderThickness.toStringAsFixed(1),
                      style: const TextStyle(
                        color: AppColors.coral,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                CupertinoSlider(
                  value: _borderThickness,
                  min: 0,
                  max: 25,
                  onChanged: (v) => setState(() => _borderThickness = v),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Border Color:",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildColorDot(AppColors.lavender),
                    _buildColorDot(AppColors.coral),
                    _buildColorDot(AppColors.gold),
                    _buildColorDot(CupertinoColors.systemTeal),
                    _buildColorDot(CupertinoColors.systemPink),
                    _buildColorDot(CupertinoColors.systemPurple),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.sparkles,
                          color: _glowEnabled ? AppColors.coral : CupertinoColors.systemGrey,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Glow Effect",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    CupertinoSwitch(
                      activeColor: AppColors.coral,
                      value: _glowEnabled,
                      onChanged: (v) => setState(() => _glowEnabled = v),
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildShapeOption(IconData icon, String label, String shapeKey) {
    bool isSelected = _selectedShape == shapeKey;
    return GestureDetector(
      onTap: () => setState(() => _selectedShape = shapeKey),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.lavender : CupertinoColors.systemGrey6,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? AppColors.lavender : CupertinoColors.systemGrey4,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? CupertinoColors.white : CupertinoColors.black,
              size: 32,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? CupertinoColors.white : CupertinoColors.black,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorDot(Color color) {
    bool isSelected = _borderColor == color;
    return GestureDetector(
      onTap: () => setState(() => _borderColor = color),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? CupertinoColors.black : CupertinoColors.white,
            width: isSelected ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: isSelected ? 12 : 6,
              spreadRadius: isSelected ? 2 : 0,
            ),
          ],
        ),
        child: isSelected
            ? const Icon(CupertinoIcons.check_mark, color: CupertinoColors.white, size: 28)
            : null,
      ),
    );
  }
}