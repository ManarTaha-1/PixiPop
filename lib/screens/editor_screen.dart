import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart';
import '../config/app_colors.dart';
import './profile_maker-screen.dart';
import './sticker_maker_screen.dart';

class EditorScreen extends StatefulWidget {
  final File? imageFile;
  
  const EditorScreen({super.key, this.imageFile});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  double _brightness = 0.0;
  double _contrast = 1.0;
  double _saturation = 1.0;
  double _rotationAngle = 0.0;
  bool _flipHorizontal = false;
  String _activeTool = "Tools";
  String _activeFilter = "None";
  
  File? _image;
  final GlobalKey _imageKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _image = widget.imageFile;
  }

  Future<void> _saveImage() async {
    try {
      // طلب الإذن للحفظ
      var status = await Permission.storage.request();
      if (status.isDenied) {
        if (!mounted) return;
        showCupertinoDialog(
          context: context,
          builder: (_) => CupertinoAlertDialog(
            title: const Text("Permission Required"),
            content: const Text("Please grant storage permission to save images"),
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

      // التقاط الصورة من الشاشة
      RenderRepaintBoundary boundary = 
          _imageKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      var byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      var pngBytes = byteData!.buffer.asUint8List();

      // حفظ الصورة
      final result = await ImageGallerySaver.saveImage(
        pngBytes,
        quality: 100,
        name: "pixipop_${DateTime.now().millisecondsSinceEpoch}",
      );

      if (!mounted) return;
      
      if (result['isSuccess']) {
        showCupertinoDialog(
          context: context,
          builder: (_) => CupertinoAlertDialog(
            title: const Text("Success"),
            content: const Text("✓ Image Saved Successfully!"),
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
          content: Text("Failed to save image: $e"),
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
      backgroundColor: AppColors.creamBg,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: CupertinoColors.white,
        middle: const Text(
          'Edit Photo',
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
          child: const Icon(CupertinoIcons.cloud_download, color: AppColors.coral),
          onPressed: _saveImage,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: InteractiveViewer(
                child: RepaintBoundary(
                  key: _imageKey,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..rotateZ(_rotationAngle * 3.14159 / 180)
                      ..scale(_flipHorizontal ? -1.0 : 1.0, 1.0),
                    child: ColorFiltered(
                      colorFilter: _getColorFilter(),
                      child: Container(
                        margin: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.white, width: 10),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: _image != null
                              ? Image.file(_image!, fit: BoxFit.cover)
                              : Image.network(
                                  'https://picsum.photos/400/500',
                                  fit: BoxFit.cover,
                                  loadingBuilder: (ctx, child, progress) {
                                    if (progress == null) return child;
                                    return const SizedBox(
                                      width: 300,
                                      height: 400,
                                      child: Center(
                                        child: CupertinoActivityIndicator(),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Icon(CupertinoIcons.refresh_thick, color: AppColors.lavender),
                      onPressed: () {
                        setState(() {
                          _brightness = 0.0;
                          _contrast = 1.0;
                          _saturation = 1.0;
                          _rotationAngle = 0.0;
                          _flipHorizontal = false;
                          _activeFilter = "None";
                        });
                        showCupertinoDialog(
                          context: context,
                          builder: (_) => CupertinoAlertDialog(
                            title: const Text("Reset"),
                            content: const Text("↶ Reset all changes"),
                            actions: [
                              CupertinoDialogAction(
                                child: const Text("OK"),
                                onPressed: () => Navigator.pop(context),
                              )
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Icon(CupertinoIcons.refresh, color: AppColors.coral),
                      onPressed: () {
                        setState(() {
                          _rotationAngle = 0.0;
                          _flipHorizontal = false;
                        });
                      },
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.lavender.withOpacity(0.1),
                    border: Border.all(color: AppColors.lavender, width: 2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(CupertinoIcons.info, color: AppColors.lavender, size: 16),
                      SizedBox(width: 6),
                      Text(
                        "Pinch to zoom",
                        style: TextStyle(
                          color: AppColors.lavender,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_activeTool == "Tools") _buildBasicTools(),
                if (_activeTool == "Filters") _buildFilterTools(),
                const SizedBox(height: 15),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCategoryButton("Tools", CupertinoIcons.settings, _activeTool == "Tools", () {
                        setState(() => _activeTool = "Tools");
                      }),
                      _buildCategoryButton(
                          "Filters", CupertinoIcons.color_filter, _activeTool == "Filters", () {
                        setState(() => _activeTool = "Filters");
                      }),
                      _buildCategoryButton("Profile", CupertinoIcons.person_crop_circle, false, () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (ctx) => ProfileMakerScreen(image: _image),
                          ),
                        );
                      }),
                      _buildCategoryButton("Sticker", CupertinoIcons.pencil_circle, false, () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (ctx) => StickerMakerScreen(image: _image),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ColorFilter _getColorFilter() {
    List<double> matrix;
    switch (_activeFilter) {
      case "Warm":
        matrix = [
          1.2, 0, 0, 0, 20,
          0, 0.9, 0, 0, 0,
          0, 0, 0.7, 0, 0,
          0, 0, 0, 1, 0,
        ];
        break;
      case "Cool":
        matrix = [
          0.7, 0, 0, 0, 0,
          0, 0.9, 0, 0, 0,
          0, 0, 1.2, 0, 20,
          0, 0, 0, 1, 0,
        ];
        break;
      case "B&W":
        matrix = [
          0.33, 0.33, 0.33, 0, 0,
          0.33, 0.33, 0.33, 0, 0,
          0.33, 0.33, 0.33, 0, 0,
          0, 0, 0, 1, 0,
        ];
        break;
      case "Vivid":
        matrix = [
          1.5, 0, 0, 0, 0,
          0, 1.5, 0, 0, 0,
          0, 0, 1.5, 0, 0,
          0, 0, 0, 1, 0,
        ];
        break;
      case "Soft":
        matrix = [
          0.8, 0, 0, 0, 30,
          0, 0.8, 0, 0, 30,
          0, 0, 0.8, 0, 30,
          0, 0, 0, 1, 0,
        ];
        break;
      default:
        double sat = _saturation;
        double invSat = 1 - sat;
        double R = 0.213 * invSat;
        double G = 0.715 * invSat;
        double B = 0.072 * invSat;
        
        matrix = [
          R + sat, G, B, 0, _brightness * 255 * _contrast,
          R, G + sat, B, 0, _brightness * 255 * _contrast,
          R, G, B + sat, 0, _brightness * 255 * _contrast,
          0, 0, 0, 1, 0,
        ];
    }
    return ColorFilter.matrix(matrix);
  }

  Widget _buildCategoryButton(String label, IconData icon, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.lavender : CupertinoColors.systemGrey6,
          borderRadius: BorderRadius.circular(25),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.lavender.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: isSelected ? Colors.white : CupertinoColors.black),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : CupertinoColors.black,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicTools() {
    return SizedBox(
      height: 80,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildToolIcon(CupertinoIcons.crop, "Crop", _cropImage),
          _buildToolIcon(CupertinoIcons.refresh_thick, "Rotate", () {
            setState(() {
              _rotationAngle = (_rotationAngle + 90) % 360;
            });
          }),
          _buildToolIcon(CupertinoIcons.arrow_right_arrow_left, "Flip", () {
            setState(() {
              _flipHorizontal = !_flipHorizontal;
            });
          }),
          _buildToolIcon(CupertinoIcons.sun_max, "Bright", () {
            setState(() {
              _brightness = _brightness >= 0.4 ? 0.0 : _brightness + 0.1;
            });
          }),
          _buildToolIcon(CupertinoIcons.circle, "Contrast", () {
            setState(() {
              _contrast = _contrast >= 1.6 ? 1.0 : _contrast + 0.2;
            });
          }),
          _buildToolIcon(CupertinoIcons.paintbrush, "Saturate", () {
            setState(() {
              _saturation = _saturation >= 2.0 ? 1.0 : _saturation + 0.3;
            });
          }),
        ],
      ),
    );
  }

  Widget _buildToolIcon(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: CupertinoColors.systemGrey6,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.lavender, size: 32),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: CupertinoColors.black, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTools() {
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterPreview(Colors.orange, "Warm", "Warm"),
          _buildFilterPreview(Colors.blue, "Cool", "Cool"),
          _buildFilterPreview(Colors.grey, "B&W", "B&W"),
          _buildFilterPreview(Colors.purple, "Vivid", "Vivid"),
          _buildFilterPreview(Colors.pink.shade200, "Soft", "Soft"),
          _buildFilterPreview(Colors.white, "None", "None"),
        ],
      ),
    );
  }

  Widget _buildFilterPreview(Color color, String name, String filterKey) {
    bool isSelected = _activeFilter == filterKey;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeFilter = filterKey;
          if (filterKey == "None") {
            _brightness = 0.0;
            _contrast = 1.0;
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Container(
              width: 65,
              height: 65,
              decoration: BoxDecoration(
                color: color.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isSelected ? AppColors.coral : Colors.grey[300]!, width: isSelected ? 3 : 2),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.coral.withOpacity(0.4),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : [],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  children: [
                    if (_image != null)
                      Image.file(
                        _image!,
                        fit: BoxFit.cover,
                        color: color.withOpacity(0.4),
                        colorBlendMode: BlendMode.color,
                      )
                    else
                      Image.network(
                        'https://picsum.photos/100/100',
                        fit: BoxFit.cover,
                        color: color.withOpacity(0.4),
                        colorBlendMode: BlendMode.color,
                      ),
                    if (isSelected)
                      const Center(
                        child: Icon(CupertinoIcons.check_mark_circled_solid, color: AppColors.coral, size: 28),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.coral : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _cropImage() async {
    if (_image == null) {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null) return;
      _image = File(pickedFile.path);
    }

    final CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: _image!.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Image',
          toolbarColor: Colors.deepPurple,
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false,
        ),
        IOSUiSettings(title: 'Crop Image'),
      ],
    );

    if (croppedFile != null) {
      setState(() {
        _image = File(croppedFile.path);
      });
    }
  }
}