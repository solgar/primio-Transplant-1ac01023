import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../services/music_service.dart';
import '../providers/player_provider.dart';
import '../providers/library_provider.dart';
import '../theme/theme.dart';
import '../widgets/common/track_tile.dart';
import '../widgets/common/credits_notice.dart';

class AlbumDetailScreen extends StatelessWidget {
  final String albumId;
  const AlbumDetailScreen({super.key, required this.albumId});

  @override
  Widget build(BuildContext context) {
    final musicService = context.read<MusicService>();
    final player = context.read<PlayerProvider>();
    final library = context.watch<LibraryProvider>();
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final appColors = Theme.of(context).extension<AppColorsExtension>()!;

    final album = musicService.getAlbumById(albumId);
    if (album == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Album not found', style: text.bodyLarge)),
      );
    }

    final tracks = musicService.getTracksByAlbum(albumId);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: album.artUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Container(color: colors.surfaceContainerHighest),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          colors.surface.withOpacity(AppTheme.opacityHint),
                          colors.surface,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: AppTheme.spacingMd,
                    left: AppTheme.spacingMd,
                    right: AppTheme.spacingMd,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingSm, vertical: AppTheme.spacingXs),
                          decoration: BoxDecoration(
                            color: colors.primary.withOpacity(AppTheme.opacitySubtle * 2),
                            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                          ),
                          child: Text(album.typeLabel, style: text.labelSmall?.copyWith(color: colors.primary)),
                        ),
                        const SizedBox(height: AppTheme.spacingSm),
                        Text(album.title, style: text.headlineMedium),
                        const SizedBox(height: AppTheme.spacingXs),
                        GestureDetector(
                          onTap: () => context.push('/artist/${album.artistId}'),
                          child: Text(
                            album.artistName,
                            style: text.bodyMedium?.copyWith(color: appColors.subtleText),
                          ),
                        ),
                        Text(
                          '${album.year} · ${album.genre} · ${tracks.length} tracks',
                          style: text.bodySmall?.copyWith(color: appColors.subtleText),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd, vertical: AppTheme.spacingSm),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (tracks.isNotEmpty) {
                          player.playTrack(tracks.first, queue: tracks);
                        }
                      },
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Play All'),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingMd),
                  IconButton(
                    icon: const Icon(Icons.shuffle_rounded),
                    onPressed: () {
                      if (tracks.isNotEmpty) {
                        final shuffled = List.of(tracks)..shuffle();
                        player.playTrack(shuffled.first, queue: shuffled);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) {
                final track = tracks[i];
                return TrackTile(
                  track: track,
                  index: i + 1,
                  isPlaying: player.currentTrack?.id == track.id,
                  isFavorite: library.isFavorite(track.id),
                  onTap: () => player.playTrack(track, queue: tracks),
                  onFavorite: () => library.toggleFavorite(track.id),
                );
              },
              childCount: tracks.length,
            ),
          ),
          SliverToBoxAdapter(
            child: CreditsNotice(credits: album.credits),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}
