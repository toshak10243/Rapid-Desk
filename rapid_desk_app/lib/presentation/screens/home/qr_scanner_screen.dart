import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen>
    with SingleTickerProviderStateMixin {
  bool isScanned = false;
  final MobileScannerController cameraController = MobileScannerController();
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    cameraController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromGallery() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final BarcodeCapture? capture =
          await cameraController.analyzeImage(image.path);
      if (capture != null && capture.barcodes.isNotEmpty) {
        final String? code = capture.barcodes.first.rawValue;
        if (code != null && !isScanned) {
          isScanned = true;
          if (!mounted) return;
          Navigator.pop(context, code);
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No valid QR code found in image")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Scanner Camera
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              if (isScanned) return;
              if (capture.barcodes.isNotEmpty &&
                  capture.barcodes.first.rawValue != null) {
                isScanned = true;
                Navigator.pop(context, capture.barcodes.first.rawValue);
              }
            },
          ),

          // 2. Translucent Overlay (Hole effect)
          ColorFiltered(
            colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.7), BlendMode.srcOut),
            child: Stack(
              children: [
                Container(
                    decoration: const BoxDecoration(
                        color: Colors.black,
                        backgroundBlendMode: BlendMode.dstOut)),
                Align(
                  alignment: Alignment.center,
                  child: Container(
                      height: 260,
                      width: 260,
                      decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(30))),
                ),
              ],
            ),
          ),

          // 3. Gold Corners & Animated Line
          Center(
            child: SizedBox(
              width: 260,
              height: 260,
              child: Stack(
                children: [
                  _buildCorners(),
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Positioned(
                        top: _animationController.value * 240 + 10,
                        left: 20,
                        right: 20,
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                  color:
                                      const Color(0xFFD4AF37).withOpacity(0.6),
                                  blurRadius: 10,
                                  spreadRadius: 2)
                            ],
                            gradient: const LinearGradient(colors: [
                              Colors.transparent,
                              Color(0xFFD4AF37),
                              Colors.transparent
                            ]),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // 4. Top Controls (Updated Torch Logic)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded,
                        color: Colors.white, size: 30),
                  ),
                  Row(
                    children: [
                      // ✅ Correct ValueListenableBuilder for Version 7.2.0
                      ValueListenableBuilder<MobileScannerState>(
                        valueListenable: cameraController,
                        builder: (context, state, child) {
                          final isTorchOn = state.torchState == TorchState.on;
                          return IconButton(
                            onPressed: () => cameraController.toggleTorch(),
                            icon: Icon(
                              isTorchOn
                                  ? Icons.flash_on_rounded
                                  : Icons.flash_off_rounded,
                              color: isTorchOn
                                  ? const Color(0xFFD4AF37)
                                  : Colors.white,
                              size: 26,
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: _pickImageFromGallery,
                        icon: const Icon(Icons.image_search_rounded,
                            color: Colors.white, size: 26),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 5. Bottom Text
          Positioned(
            bottom: 120,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text("SCAN QR CODE",
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5)),
                const SizedBox(height: 8),
                Text("Align machine QR within the frame",
                    style: GoogleFonts.poppins(
                        color: Colors.white60,
                        fontSize: 12,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorners() {
    return Stack(
      children: [
        _cornerBorder(top: 0, left: 0),
        _cornerBorder(top: 0, right: 0),
        _cornerBorder(bottom: 0, left: 0),
        _cornerBorder(bottom: 0, right: 0),
      ],
    );
  }

  Widget _cornerBorder(
      {double? top, double? bottom, double? left, double? right}) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          border: Border(
            top: top != null
                ? const BorderSide(color: Color(0xFFD4AF37), width: 5)
                : BorderSide.none,
            bottom: bottom != null
                ? const BorderSide(color: Color(0xFFD4AF37), width: 5)
                : BorderSide.none,
            left: left != null
                ? const BorderSide(color: Color(0xFFD4AF37), width: 5)
                : BorderSide.none,
            right: right != null
                ? const BorderSide(color: Color(0xFFD4AF37), width: 5)
                : BorderSide.none,
          ),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(top != null && left != null ? 25 : 0),
            topRight: Radius.circular(top != null && right != null ? 25 : 0),
            bottomLeft:
                Radius.circular(bottom != null && left != null ? 25 : 0),
            bottomRight:
                Radius.circular(bottom != null && right != null ? 25 : 0),
          ),
        ),
      ),
    );
  }
}
