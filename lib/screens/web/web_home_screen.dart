import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/music_service.dart';
import '../../theme/theme.dart';
import '../../widgets/common/xilo_logo.dart';
import '../../widgets/common/album_card.dart';
import '../../widgets/common/artist_card.dart';

class WebHomeScreen extends StatelessWidget {
  const WebHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final musicService = context.read<MusicService>();
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final appColors = Theme.of(context).extension<AppColorsExtension>()!;
    final albums = musicService.getAllAlbums();
    final artists = musicService.getAllArtists();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: colors.surface,
            title: const XiloLogo(size: 32),
            actions: [
              TextButton(child: Text('Browse', style: text.labelLarge), onPressed: () {}),
              TextButton(child: Text('Store', style: text.labelLarge), onPressed: () {}),
              TextButton(child: Text('Licensing', style: text.labelLarge), onPressed: () {}),
              const SizedBox(width: AppTheme.spacingMd),
              OutlinedButton(onPressed: () {}, child: const Text('Creator Login')),
              const SizedBox(width: AppTheme.spacingSm),
              ElevatedButton(onPressed: () {}, child: const Text('Sign Up Free')),
              const SizedBox(width: AppTheme.spacingLg),
            ],
          ),
          SliverToBoxAdapter(child: _WebHero()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXl, vertical: AppTheme.spacingLg),
              child: Text('Featured Albums & EPs', style: text.headlineSmall),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXl),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: AppTheme.spacingLg,
                crossAxisSpacing: AppTheme.spacingLg,
                childAspectRatio: 0.75,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, i) => AlbumCard(album: albums[i], width: 200, onTap: () {}),
                childCount: albums.length,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXl, vertical: AppTheme.spacingLg),
              child: Text('Artists', style: text.headlineSmall),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 180,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXl),
                scrollDirection: Axis.horizontal,
                itemCount: artists.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppTheme.spacingLg),
                itemBuilder: (_, i) => ArtistCard(artist: artists[i], size: 130, onTap: () {}),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _WebCreatorCTA()),
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(AppTheme.spacingXl),
              color: colors.surfaceContainerHigh,
              child: Center(
                child: Text(
                  '© 2026 XILO Music. All rights reserved.',
                  style: text.bodySmall?.copyWith(color: appColors.subtleText),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WebHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final appColors = Theme.of(context).extension<AppColorsExtension>()!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXl, vertical: AppTheme.spacingXxl * 1.5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            appColors.gradient1.withOpacity(0.4),
            colors.surface,
            appColors.gradient2.withOpacity(0.2),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            children: [
              Text(
                'The Future of\nIndependent Music',
                style: text.headlineLarge?.copyWith(fontSize: 48, height: 1.1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingMd),
              Text(
                'Buy, license, and support music from independent artists and AI creators. Upload your work. Reach listeners worldwide.',
                style: text.bodyLarge?.copyWith(color: appColors.subtleText),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingXl),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(minimumSize: const Size(180, 52)),
                    child: const Text('Browse Music'),
                  ),
                  const SizedBox(width: AppTheme.spacingMd),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(minimumSize: const Size(180, 52)),
                    child: const Text('Start Selling'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebCreatorCTA extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final appColors = Theme.of(context).extension<AppColorsExtension>()!;

    return Container(
      margin: const EdgeInsets.all(AppTheme.spacingXl),
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        gradient: LinearGradient(
          colors: [appColors.gradient1.withOpacity(0.2), appColors.gradient2.withOpacity(0.2)],
        ),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        children: [
          Icon(Icons.auto_awesome, size: AppTheme.iconXl, color: colors.secondary),
          const SizedBox(height: AppTheme.spacingMd),
          Text('Are You a Creator?', style: text.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: AppTheme.spacingSm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Text(
              'Whether you\'re a traditional musician or an AI music creator, XILO Music welcomes you. Upload your music, set your prices, and reach listeners across all platforms.',
              style: text.bodyMedium?.copyWith(color: appColors.subtleText),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),
          ElevatedButton(
            onPressed: () {},
            child: const Text('Create Free Account'),
          ),
        ],
      ),
    );
  }
}
