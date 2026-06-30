import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../providers/player_provider.dart';
import '../../theme/theme.dart';

class MiniPlayer extends StatelessWidget {
  final VoidCallback onTap;
  const MiniPlayer({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final track = player.currentTrack;
    if (track == null) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final appColors = Theme.of(context).extension<AppColorsExtension>()!;

    final progress = track.duration.inSeconds > 0
        ? player.position.inSeconds / track.duration.inSeconds
        : 0.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: AppTheme.miniPlayerHeight,
        decoration: BoxDecoration(
          color: appColors.playerBg,
          border: Border(top: BorderSide(color: colors.outlineVariant, width: AppTheme.borderDefault)),
        ),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: progress,
              minHeight: 2,
              backgroundColor: colors.outlineVariant,
              valueColor: AlwaysStoppedAnimation(colors.primary),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.spacingXs),
                      child: CachedNetworkImage(
                        imageUrl: track.artUrl,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          width: 40,
                          height: 40,
                          color: colors.surfaceContainerHighest,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacingMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            track.title,
                            style: text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            track.artistName,
                            style: text.labelSmall?.copyWith(color: appColors.subtleText),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: colors.onSurface,
                      ),
                      onPressed: player.togglePlayPause,
                    ),
                    IconButton(
                      icon: Icon(Icons.skip_next_rounded, color: colors.onSurface),
                      onPressed: player.skipNext,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
