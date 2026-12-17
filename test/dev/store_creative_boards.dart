import 'dart:typed_data';

import 'package:flutter/material.dart';

/// App Store search-results creative (3:2, 3840×2560 logical in tests).
class StoreSearchResultsCreative extends StatelessWidget {
  const StoreSearchResultsCreative({required this.phoneScreenshot, super.key});

  final Uint8List phoneScreenshot;

  static const size = Size(3840, 2560);

  @override
  Widget build(BuildContext context) {
    const canvas = Color(0xFFF4F7F6);
    const ink = Color(0xFF162E2B);
    const action = Color(0xFF087F70);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: canvas,
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: Stack(
            alignment: Alignment.center,
          children: [
            Positioned(
              left: 220,
              top: 720,
              width: 1280,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '随手拍',
                    style: TextStyle(
                      fontFamily: 'Noto Sans SC',
                      fontSize: 120,
                      fontWeight: FontWeight.w700,
                      color: ink,
                      height: 1.1,
                    ),
                  ),
                  SizedBox(height: 32),
                  Text(
                    '随手拍摄，OCR 整理资料',
                    style: TextStyle(
                      fontFamily: 'Noto Sans SC',
                      fontSize: 64,
                      fontWeight: FontWeight.w700,
                      color: action,
                      height: 1.25,
                    ),
                  ),
                  SizedBox(height: 28),
                  Text(
                    '证件 · 车牌 · 本机识别',
                    style: TextStyle(
                      fontFamily: 'Noto Sans SC',
                      fontSize: 48,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF627772),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 180,
              top: 500,
              width: 390,
              height: 844,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33162E2B),
                      blurRadius: 48,
                      offset: Offset(0, 24),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: Image.memory(
                    phoneScreenshot,
                    fit: BoxFit.cover,
                    width: 390,
                    height: 844,
                  ),
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

/// Product page header (21:9, 3840×1646).
class StoreProductHeaderCreative extends StatelessWidget {
  const StoreProductHeaderCreative({required this.phoneScreenshot, super.key});

  final Uint8List phoneScreenshot;

  static const size = Size(3840, 1646);

  @override
  Widget build(BuildContext context) {
    const canvas = Color(0xFFF4F7F6);
    const action = Color(0xFF087F70);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: canvas,
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: Stack(
            alignment: Alignment.center,
          children: [
            const Positioned(
              left: 1097,
              top: 420,
              width: 1646,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '随手拍摄，OCR 整理资料',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Noto Sans SC',
                      fontSize: 88,
                      fontWeight: FontWeight.w700,
                      color: action,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    '本机拍摄证件和车牌，识别结果不上传',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Noto Sans SC',
                      fontSize: 44,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF627772),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 120,
              bottom: -60,
              width: 300,
              height: 649,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Image.memory(
                  phoneScreenshot,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}