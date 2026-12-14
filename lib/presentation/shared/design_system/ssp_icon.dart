import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:snapshots/theme/app_colors.dart';

class SspIcon extends StatelessWidget {
  const SspIcon(this.name, {super.key, this.size = 20, required this.tone});

  final String name;
  final double size;
  final IconTone tone;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(tone.of(context.palette), BlendMode.srcIn),
    );
  }
}
