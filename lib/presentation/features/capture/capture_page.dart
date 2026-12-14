import 'package:flutter/material.dart';

import 'package:snapshots/presentation/features/capture/capture_session.dart';

class CapturePage extends StatelessWidget {
  const CapturePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      bottom: false,
      child: Column(
        children: [
          Expanded(child: CaptureSession()),
        ],
      ),
    );
  }
}