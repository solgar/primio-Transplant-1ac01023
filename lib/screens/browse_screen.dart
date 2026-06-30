import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../services/music_service.dart';
import '../providers/player_provider.dart';
import '../providers/library_provider.dart';
import '../theme/theme.dart';
import '../widgets/common/genre_chip.dart';
import '../widgets/common/album_card.dart';
import '../widgets/common/track_tile.dart';
import '../widgets/common/section_header.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  String? _selectedGenre;
  String? _selectedMood;

  @override
  Widget build(BuildContext context) {
    final musicService = context.read<MusicService>();
    final player = context.read<PlayerProvider>();
    final library = context.watch<LibraryProvider>();
    final genres = musicService.getGenres();
    final moods = musicService.getMoods();
    final albums = musicService.getAllAlbums();

    final filteredTracks = _selectedGenre != null
        ? musicService.getTracksByGenre(_selectedGenre!)
        : _selectedMood != null
            ? musicService.getTracksByMood(_selectedMood!)
            : musicService.getAllTracks();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: Text('Browse', style: Theme.of(context).textTheme.titleLarge),
        ),
        const SliverToBoxAdapter(
          child: SectionHeader(title: 'Genres'),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
              scrollDirection: Axis.horizontal,
              itemCount: genres.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppTheme.spacingSm),
              itemBuilder: (_, i) => GenreChip(
                label: genres[i],
                isSelected: _selectedGenre == genres[i],
                onTap: () => setState(() {
                  _selectedMood = null;
                  _selectedGenre = _selectedGenre == genres[i] ? null : genres[i];
                }),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppTheme.spacingMd)),
        const SliverToBoxAdapter(
          child: SectionHeader(title: 'Moods'),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
              scrollDirection: Axis.horizontal,
              itemCount: moods.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppTheme.spacingSm),
              itemBuilder: (_, i) => GenreChip(
                label: moods[i],
                isSelected: _selectedMood == moods[i],
                onTap: () => setState(() {
                  _selectedGenre = null;
                  _selectedMood = _selectedMood == moods[i] ? null : moods[i];
                }),
              ),
            ),
          ),
        ),
        if (_selectedGenre == null && _selectedMood == null) ...[
          const SliverToBoxAdapter(child: SizedBox(height: AppTheme.spacingMd)),
          SliverToBoxAdapter(
            child: SectionHeader(title: 'Albums & EPs', onSeeAll: () {}),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 210,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
                scrollDirection: Axis.horizontal,
                itemCount: albums.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppTheme.spacingMd),
                itemBuilder: (_, i) => AlbumCard(
                  album: albums[i],
                  onTap: () => context.push('/album/${albums[i].id}'),
                ),
              ),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: AppTheme.spacingSm)),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: _selectedGenre ?? _selectedMood ?? 'All Tracks',
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) {
              final track = filteredTracks[i];
              return TrackTile(
                track: track,
                index: i + 1,
                isPlaying: player.currentTrack?.id == track.id,
                isFavorite: library.isFavorite(track.id),
                onTap: () => player.playTrack(track, queue: filteredTracks),
                onFavorite: () => library.toggleFavorite(track.id),
              );
            },
            childCount: filteredTracks.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}
