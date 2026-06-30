import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';
import '../providers/library_provider.dart';
import '../theme/theme.dart';
import '../widgets/common/credits_notice.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final library = context.watch<LibraryProvider>();
    final track = player.currentTrack;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final appColors = Theme.of(context).extension<AppColorsExtension>()!;

    if (track == null) {
      return Scaffold(
        appBar: AppBar(leading: const CloseButton()),
        body: Center(child: Text('Nothing playing', style: text.bodyLarge)),
      );
    }

    final progress = track.duration.inSeconds > 0
        ? player.position.inSeconds / track.duration.inSeconds
        : 0.0;
    final isFav = library.isFavorite(track.id);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              appColors.gradient1.withOpacity(0.3),
              colors.surface,
            ],
            stops: const [0.0, 0.5],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _NowPlayingAppBar(track: track),
              const Spacer(),
              _AlbumArt(artUrl: track.artUrl),
              const Spacer(),
              _TrackInfo(track: track, isFav: isFav, onFavorite: () => library.toggleFavorite(track.id)),
              const SizedBox(height: AppTheme.spacingLg),
              _ProgressBar(progress: progress, position: player.position, duration: track.duration, onSeek: player.seek),
              const SizedBox(height: AppTheme.spacingMd),
              _Controls(player: player),
              const SizedBox(height: AppTheme.spacingLg),
              CreditsNotice(credits: track.credits),
            ],
          ),
        ),
      ),
    );
  }
}

class _NowPlayingAppBar extends StatelessWidget {
  final dynamic track;
  const _NowPlayingAppBar({required this.track});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final appColors = Theme.of(context).extension<AppColorsExtension>()!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingSm),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: AppTheme.iconLg),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Column(
              children: [
                Text('NOW PLAYING', style: text.labelSmall?.copyWith(letterSpacing: 1.5)),
                Text(
                  track.albumTitle ?? '',
                  style: text.labelSmall?.copyWith(color: appColors.subtleText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

class _AlbumArt extends StatelessWidget {
  final String artUrl;
  const _AlbumArt({required this.artUrl});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final appColors = Theme.of(context).extension<AppColorsExtension>()!;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: appColors.gradient1.withOpacity(0.3),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        child: CachedNetworkImage(
          imageUrl: artUrl,
          width: AppTheme.albumArtLarge,
          height: AppTheme.albumArtLarge,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) => Container(
            width: AppTheme.albumArtLarge,
            height: AppTheme.albumArtLarge,
            color: colors.surfaceContainerHighest,
            child: Icon(Icons.music_note, color: appColors.subtleText, size: AppTheme.iconXl),
          ),
        ),
      ),
    );
  }
}

class _TrackInfo extends StatelessWidget {
  final dynamic track;
  final bool isFav;
  final VoidCallback onFavorite;
  const _TrackInfo({required this.track, required this.isFav, required this.onFavorite});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final appColors = Theme.of(context).extension<AppColorsExtension>()!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (track.isAiCreated) ...[
                      Icon(Icons.auto_awesome, size: AppTheme.iconSm, color: colors.secondary),
                      const SizedBox(width: AppTheme.spacingXs),
                    ],
                    Expanded(
                      child: Text(
                        track.title,
                        style: text.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingXs),
                Text(
                  track.artistName,
                  style: text.bodyMedium?.copyWith(color: appColors.subtleText),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? colors.primary : appColors.subtleText,
            ),
            onPressed: onFavorite,
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double progress;
  final Duration position;
  final Duration duration;
  final ValueChanged<Duration> onSeek;
  const _ProgressBar({required this.progress, required this.position, required this.duration, required this.onSeek});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final appColors = Theme.of(context).extension<AppColorsExtension>()!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
      child: Column(
        children: [
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor: colors.primary,
              inactiveTrackColor: colors.outlineVariant,
              thumbColor: colors.primary,
            ),
            child: Slider(
              value: progress.clamp(0.0, 1.0),
              onChanged: (v) => onSeek(Duration(seconds: (v * duration.inSeconds).round())),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXs),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatDuration(position), style: text.labelSmall?.copyWith(color: appColors.subtleText)),
                Text(_formatDuration(duration), style: text.labelSmall?.copyWith(color: appColors.subtleText)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}

class _Controls extends StatelessWidget {
  final PlayerProvider player;
  const _Controls({required this.player});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final appColors = Theme.of(context).extension<AppColorsExtension>()!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          icon: Icon(
            Icons.shuffle_rounded,
            color: player.shuffle ? colors.primary : appColors.subtleText,
          ),
          onPressed: player.toggleShuffle,
        ),
        IconButton(
          icon: Icon(Icons.skip_previous_rounded, color: colors.onSurface, size: AppTheme.iconLg),
          onPressed: player.skipPrevious,
        ),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.primary,
          ),
          child: IconButton(
            icon: Icon(
              player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: colors.onPrimary,
              size: AppTheme.iconLg,
            ),
            onPressed: player.togglePlayPause,
          ),
        ),
        IconButton(
          icon: Icon(Icons.skip_next_rounded, color: colors.onSurface, size: AppTheme.iconLg),
          onPressed: player.skipNext,
        ),
        IconButton(
          icon: Icon(
            Icons.repeat_rounded,
            color: player.repeat ? colors.primary : appColors.subtleText,
          ),
          onPressed: player.toggleRepeat,
        ),
      ],
    );
  }
}
