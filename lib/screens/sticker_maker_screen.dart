import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart';
import '../config/app_colors.dart';

class StickerMakerScreen extends StatefulWidget {
  final File? image;
  
  const StickerMakerScreen({super.key, this.image});

  @override
  State<StickerMakerScreen> createState() => _StickerMakerScreenState();
}

class _StickerMakerScreenState extends State<StickerMakerScreen> {
  String _currentTool = "None";
  double _eraserSize = 20.0;
  bool _showOutline = false;
  final GlobalKey _stickerKey = GlobalKey();

  Future<void> _saveSticker() async {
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
          _stickerKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      var byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      var pngBytes = byteData!.buffer.asUint8List();

      final result = await ImageGallerySaver.saveImage(
        pngBytes,
        quality: 100,
        name: "sticker_${DateTime.now().millisecondsSinceEpoch}",
      );

      if (!mounted) return;

      if (result['isSuccess']) {
        showCupertinoDialog(
          context: context,
          builder: (_) => CupertinoAlertDialog(
            title: const Text("Saved"),
            content: const Text("✓ Sticker saved successfully!"),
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
          "Create Sticker",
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
          onPressed: _saveSticker,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Container(
              color: CupertinoColors.systemGrey6,
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    RepaintBoundary(
                      key: _stickerKey,
                      child: Container(
                        decoration: BoxDecoration(
                          color: CupertinoColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _showOutline ? AppColors.coral : CupertinoColors.transparent,
                            width: 3,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: widget.image != null
                              ? Image.file(
                                  widget.image!,
                                  width: 300,
                                  height: 400,
                                  fit: BoxFit.cover,
                                )
                              : Image.network(
                                  'https://picsum.photos/400/500',
                                  width: 300,
                                  height: 400,
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                    ),
                    if (_currentTool != "None")
                      Positioned(
                        bottom: 20,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.lavender,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getToolIcon(_currentTool),
                                color: CupertinoColors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Using: $_currentTool",
                                style: const TextStyle(
                                  color: CupertinoColors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: CupertinoColors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_currentTool == "Eraser") ...[
                  Row(
                    children: [
                      const Icon(CupertinoIcons.pencil, color: AppColors.lavender),
                      const SizedBox(width: 8),
                      const Text(
                        "Eraser Size:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Text(
                        _eraserSize.toInt().toString(),
                        style: const TextStyle(
                          color: AppColors.coral,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  CupertinoSlider(
                    value: _eraserSize,
                    min: 5,
                    max: 50,
                    onChanged: (v) => setState(() => _eraserSize = v),
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildToolButton(
                      CupertinoIcons.clear_circled_solid,
                      "Eraser",
                      AppColors.coral,
                      () {
                        setState(() => _currentTool = "Eraser");
                        showCupertinoDialog(
                          context: context,
                          builder: (_) => const CupertinoAlertDialog(
                            title: Text("Eraser Tool"),
                            content: Text("✏️ Eraser activated - swipe to remove background"),
                          ),
                        );
                      },
                    ),
                    _buildToolButton(
                      CupertinoIcons.scissors,
                      "Auto Remove",
                      AppColors.lavender,
                      () {
                        setState(() => _currentTool = "Auto Remove");
                        showCupertinoDialog(
                          context: context,
                          builder: (_) => const CupertinoAlertDialog(
                            title: Text("AI Tool"),
                            content: Text("🤖 AI background removal activated"),
                          ),
                        );
                      },
                    ),
                    _buildToolButton(
                      CupertinoIcons.circle,
                      "Outline",
                      AppColors.gold,
                      () {
                        setState(() {
                          _currentTool = "Outline";
                          _showOutline = !_showOutline;
                        });
                      },
                    ),
                    _buildToolButton(
                      CupertinoIcons.refresh_thick,
                      "Reset",
                      CupertinoColors.systemGrey,
                      () {
                        setState(() {
                          _currentTool = "None";
                          _showOutline = false;
                          _eraserSize = 20.0;
                        });
                        showCupertinoDialog(
                          context: context,
                          builder: (_) => const CupertinoAlertDialog(
                            content: Text("↻ All changes reset"),
                          ),
                        );
                      },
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

  IconData _getToolIcon(String tool) {
    switch (tool) {
      case "Eraser":
        return CupertinoIcons.clear_circled_solid;
      case "Auto Remove":
        return CupertinoIcons.scissors;
      case "Outline":
        return CupertinoIcons.circle;
      default:
        return CupertinoIcons.circle;
    }
  }

  Widget _buildToolButton(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    bool isActive = _currentTool == label.replaceAll('\n', ' ');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? color : CupertinoColors.systemGrey6,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isActive ? color : CupertinoColors.systemGrey4,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isActive ? CupertinoColors.white : CupertinoColors.black, size: 32),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: isActive ? CupertinoColors.white : CupertinoColors.black,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}