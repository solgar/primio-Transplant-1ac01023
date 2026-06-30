import 'package:flutter/material.dart';
import '../../theme/theme.dart';

class XiloLogo extends StatelessWidget {
  final double size;
  const XiloLogo({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final appColors = Theme.of(context).extension<AppColorsExtension>()!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.25),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [appColors.gradient1, appColors.gradient2],
            ),
          ),
          child: Icon(
            Icons.music_note_rounded,
            color: colors.onPrimary,
            size: size * 0.6,
          ),
        ),
        SizedBox(width: AppTheme.spacingSm),
        Text(
          'XILO',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
        ),
      ],
    );
  }
}
